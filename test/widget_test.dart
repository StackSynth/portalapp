import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:hotel_manager/data/hotel_models.dart';
import 'package:hotel_manager/main.dart';
import 'package:hotel_manager/screens/login_screen.dart';
import 'package:hotel_manager/screens/profile_screen.dart';
import 'package:hotel_manager/screens/rooms_screen.dart';
import 'package:hotel_manager/theme/hotel_theme.dart';
import 'package:hotel_manager/theme/theme_controller.dart';

HotelModel _hotel(String id, String name) => HotelModel(id: id, name: name);

RoomModel _room({
  String id = 'room-1',
  String name = 'Double Cot',
  int quantity = 3,
  List<RoomImageModel> images = const [],
}) => RoomModel(
  id: id,
  hotelId: 'hotel-1',
  roomName: name,
  category: 'Double',
  quantity: quantity,
  capacity: 2,
  status: 'published',
  priceWithAc: 6200,
  priceWithoutAc: 5400,
  pricePerNight: 6200,
  roomImages: images,
);

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await Supabase.initialize(
      url: 'https://test.supabase.co',
      publishableKey: 'test-publishable-key',
    );
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('login requires a valid email and password', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));

    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    expect(find.text('Enter your email.'), findsOneWidget);
    expect(find.text('Enter your password.'), findsOneWidget);
  });

  testWidgets('admin invite form validates the manager email', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ProfileScreen(
          onNotifications: () {},
          themeMode: ThemeMode.system,
          onThemeModeChanged: (_) async {},
          canInviteManagers: true,
        ),
      ),
    );

    expect(find.text('Grant Super Admin Access'), findsOneWidget);
    await tester.tap(find.text('Invite manager'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Send invitation'));
    await tester.pumpAndSettle();

    expect(find.text('Enter a valid email address.'), findsOneWidget);
  });

  testWidgets('grant action is hidden for a non-super-admin profile', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ProfileScreen(
          onNotifications: () {},
          themeMode: ThemeMode.system,
          onThemeModeChanged: (_) async {},
        ),
      ),
    );

    expect(find.text('Grant Super Admin Access'), findsNothing);
  });

  testWidgets('profile shows the signed-in user metadata name', (
    WidgetTester tester,
  ) async {
    final user = User.fromJson({
      'id': 'existing-user',
      'aud': 'authenticated',
      'email': 'rejoebellson.2006@gmail.com',
      'app_metadata': <String, dynamic>{},
      'user_metadata': {'full_name': 'Rejoe Bellson'},
      'created_at': DateTime.utc(2025).toIso8601String(),
    });

    await tester.pumpWidget(
      MaterialApp(
        home: ProfileScreen(
          onNotifications: () {},
          themeMode: ThemeMode.system,
          onThemeModeChanged: (_) async {},
          user: user,
        ),
      ),
    );

    expect(find.text('Rejoe Bellson'), findsOneWidget);
    expect(find.text('rejoebellson.2006@gmail.com'), findsOneWidget);
  });

  testWidgets('dashboard shows hotel overview and live mock metrics', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const HotelManagerApp(requireAuthentication: false),
    );
    await tester.pumpAndSettle();

    expect(find.text('Hotel overview'), findsOneWidget);
    expect(find.text('Room Availability'), findsOneWidget);
    expect(find.text('Reservations'), findsWidgets);
    expect(find.text('Recent reservations'), findsOneWidget);
    expect(find.text('Live data not connected'), findsNothing);
  });

  testWidgets('manager can open a reservation and accept it', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const HotelManagerApp(requireAuthentication: false),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.book_online_outlined).first);
    await tester.pumpAndSettle();

    expect(find.text('Reservations'), findsWidgets);
    expect(find.text('Isha Kapoor'), findsOneWidget);
    await tester.tap(find.text('Isha Kapoor'));
    await tester.pumpAndSettle();

    expect(find.text('RSV-20482'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Accept'),
      250,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Accept'), findsOneWidget);
    await tester.tap(find.text('Accept'));
    await tester.pumpAndSettle();
    expect(find.text('Reservation confirmed.'), findsOneWidget);
  });

  testWidgets('rooms screen loads grouped inventory for one assigned hotel', (
    WidgetTester tester,
  ) async {
    var assignmentRequests = 0;
    var roomRequests = 0;
    final image = RoomImageModel(
      id: 'image-1',
      roomId: 'room-1',
      storagePath: 'hotel/room.jpg',
      altText: 'Room photo',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: RoomsScreen(
            loadAssignedHotels: () async {
              assignmentRequests++;
              return [_hotel('hotel-1', 'Hotel One')];
            },
            loadRooms: (hotelId) async {
              roomRequests++;
              expect(hotelId, 'hotel-1');
              return [
                _room(images: [image]),
              ];
            },
            roomImageUrlBuilder: (path) => 'https://images.example/$path',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(assignmentRequests, 1);
    expect(roomRequests, 1);
    expect(find.text('Room inventory at Hotel One'), findsOneWidget);
    expect(find.text('Double Cot'), findsOneWidget);
    expect(find.text('3 rooms · 2 guests'), findsOneWidget);
    expect(find.text('AC ₹6,200 / night'), findsOneWidget);
    expect(find.text('Non-AC ₹5,400 / night'), findsOneWidget);
    expect(find.byKey(const ValueKey('room-image-image-1')), findsOneWidget);

    await tester.drag(find.byType(ListView).last, const Offset(0, 300));
    await tester.pumpAndSettle();
    expect(assignmentRequests, 2);
    expect(roomRequests, 2);
  });

  testWidgets('rooms screen offers only assigned hotels for selection', (
    WidgetTester tester,
  ) async {
    final requestedHotelIds = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: RoomsScreen(
            loadAssignedHotels: () async => [
              _hotel('hotel-1', 'Hotel One'),
              _hotel('hotel-2', 'Hotel Two'),
            ],
            loadRooms: (hotelId) async {
              requestedHotelIds.add(hotelId);
              return [_room()];
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(requestedHotelIds, isEmpty);
    await tester.tap(find.byKey(const ValueKey('assigned-hotel-selector')));
    await tester.pumpAndSettle();
    expect(find.text('Hotel One'), findsOneWidget);
    expect(find.text('Hotel Two'), findsOneWidget);
    await tester.tap(find.text('Hotel Two'));
    await tester.pumpAndSettle();

    expect(requestedHotelIds, ['hotel-2']);
    expect(find.text('Room inventory at Hotel Two'), findsOneWidget);
  });

  testWidgets('rooms screen shows no-assignment and empty-room states', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: RoomsScreen(loadAssignedHotels: () async => const []),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('No assigned hotels'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: RoomsScreen(
            key: const ValueKey('empty-room-test'),
            loadAssignedHotels: () async => [_hotel('hotel-1', 'Hotel One')],
            loadRooms: (_) async => const [],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('No rooms found'), findsOneWidget);
  });

  testWidgets('rooms screen retries after a load error', (
    WidgetTester tester,
  ) async {
    var roomRequests = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: RoomsScreen(
            loadAssignedHotels: () async => [_hotel('hotel-1', 'Hotel One')],
            loadRooms: (_) async {
              roomRequests++;
              if (roomRequests == 1) {
                throw Exception('Temporary room request failure');
              }
              return [_room()];
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Could not load rooms'), findsOneWidget);
    expect(
      find.text('Exception: Temporary room request failure'),
      findsOneWidget,
    );
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(roomRequests, 2);
    expect(find.text('Double Cot'), findsOneWidget);
  });

  testWidgets('manager can validate and submit the Add Rooms form', (
    WidgetTester tester,
  ) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.physicalSize = const Size(900, 1600);
    tester.view.devicePixelRatio = 1;

    await tester.pumpWidget(
      const HotelManagerApp(requireAuthentication: false),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.bed_outlined).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add room'));
    await tester.pumpAndSettle();

    expect(find.text('Add Rooms'), findsOneWidget);
    await tester.ensureVisible(find.text('Save Room'));
    await tester.tap(find.text('Save Room'));
    await tester.pumpAndSettle();
    expect(find.text('Room number is required.'), findsOneWidget);
    expect(find.text('Room name is required.'), findsOneWidget);
    expect(find.text('Choose a room category.'), findsOneWidget);

    Future<void> fillField(String key, String value) async {
      final field = find.byKey(ValueKey(key));
      await tester.ensureVisible(field);
      await tester.enterText(field, value);
    }

    await fillField('room-field-room-number', '401');
    await fillField('room-field-room-name', 'Garden Retreat');
    await tester.ensureVisible(find.byKey(const ValueKey('room-category')));
    await tester.tap(find.byKey(const ValueKey('room-category')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Garden Queen').last);
    await tester.pumpAndSettle();
    await fillField('room-field-maximum-guest-capacity', '2');
    await fillField('room-field-price-per-night', '6200');
    await fillField('room-field-total-number-of-rooms', '1');

    await tester.ensureVisible(find.text('Save Room'));
    await tester.tap(find.text('Save Room'));
    await tester.pumpAndSettle();
    expect(
      find.text('Room saved successfully (UI demo only).'),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('Back to room management'));
    await tester.pumpAndSettle();
    expect(find.text('Room management'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('appearance choices update the whole app theme', (
    WidgetTester tester,
  ) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    tester.view.physicalSize = const Size(900, 1200);
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(
      const HotelManagerApp(requireAuthentication: false),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.person_outline_rounded).first);
    await tester.pumpAndSettle();
    expect(find.text('APPEARANCE'), findsOneWidget);

    await tester.ensureVisible(find.text('Light Mode'));
    await tester.tap(find.text('Light Mode'));
    await tester.pumpAndSettle();
    var app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    var theme = Theme.of(tester.element(find.text('Manager profile')));
    expect(app.themeMode, ThemeMode.light);
    expect(theme.brightness, Brightness.light);
    expect(
      theme.extension<HotelThemeColors>()!.background,
      const Color(0xFFF5F7FA),
    );
    expect(
      theme.extension<HotelThemeColors>()!.accent,
      const Color(0xFF079C91),
    );
    expect(
      theme.extension<HotelThemeColors>()!.surface,
      const Color(0xFFFFFFFF),
    );
    expect(
      theme.extension<HotelThemeColors>()!.heading,
      const Color(0xFF172B3A),
    );
    expect(
      theme.extension<HotelThemeColors>()!.secondaryText,
      const Color(0xFF718096),
    );
    expect(theme.extension<HotelThemeColors>()!.input, const Color(0xFFF1F4F7));
    expect(
      theme.extension<HotelThemeColors>()!.border,
      const Color(0xFFE2E8F0),
    );
    expect(find.byIcon(Icons.radio_button_checked_rounded), findsOneWidget);

    await tester.ensureVisible(find.text('Dark Mode'));
    await tester.tap(find.text('Dark Mode'));
    await tester.pumpAndSettle();
    app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    theme = Theme.of(tester.element(find.text('Manager profile')));
    expect(app.themeMode, ThemeMode.dark);
    expect(theme.brightness, Brightness.dark);
    expect(
      theme.extension<HotelThemeColors>()!.background,
      const Color(0xFF292929),
    );
    expect(
      theme.extension<HotelThemeColors>()!.accent,
      const Color(0xFF00C8C8),
    );
    expect(
      theme.extension<HotelThemeColors>()!.surface,
      const Color(0xFF363636),
    );
    expect(
      theme.extension<HotelThemeColors>()!.heading,
      const Color(0xFFFFFFFF),
    );
    expect(
      theme.extension<HotelThemeColors>()!.secondaryText,
      const Color(0xFFB0B0B0),
    );
    expect(theme.extension<HotelThemeColors>()!.input, const Color(0xFF404040));
    expect(
      theme.extension<HotelThemeColors>()!.border,
      const Color(0xFF505050),
    );
    expect(find.byIcon(Icons.radio_button_checked_rounded), findsOneWidget);

    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    await tester.ensureVisible(find.text('System Default'));
    await tester.tap(find.text('System Default'));
    await tester.pumpAndSettle();
    app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.system);
    theme = Theme.of(tester.element(find.text('Manager profile')));
    expect(theme.brightness, Brightness.dark);
    expect(find.byIcon(Icons.radio_button_checked_rounded), findsOneWidget);

    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    await tester.pumpAndSettle();
    theme = Theme.of(tester.element(find.text('Manager profile')));
    expect(theme.brightness, Brightness.light);
  });

  test('theme preference persists after the controller is recreated', () async {
    final controller = ThemeController();
    await controller.load();
    for (final mode in ThemeMode.values) {
      await controller.setThemeMode(mode);

      final restartedController = ThemeController();
      await restartedController.load();
      expect(restartedController.themeMode, mode);
      restartedController.dispose();
    }
    controller.dispose();
  });

  testWidgets('room cards fit their content on mobile widths', (
    WidgetTester tester,
  ) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final size in [const Size(320, 640), const Size(390, 844)]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RoomsScreen(
              loadAssignedHotels: () async => [_hotel('hotel-1', 'Hotel One')],
              loadRooms: (_) async => [
                _room(),
                _room(id: 'room-2', name: 'Garden Twin', quantity: 2),
                _room(id: 'room-3', name: 'Deluxe Suite', quantity: 1),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Room management'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Deluxe Suite'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('calendar identifies a fully booked date', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const HotelManagerApp(requireAuthentication: false),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.calendar_month_outlined).first);
    await tester.pumpAndSettle();

    final fullDate = DateTime.now().add(const Duration(days: 4));
    final dateKey = ValueKey(
      'calendar-date-${fullDate.year}-${fullDate.month}-${fullDate.day}',
    );
    await tester.ensureVisible(find.byKey(dateKey));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(dateKey));
    await tester.pumpAndSettle();

    expect(find.text('FULLY BOOKED'), findsOneWidget);
    expect(
      find.text('All hotel rooms are booked for this date.'),
      findsOneWidget,
    );
  });
}
