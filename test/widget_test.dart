import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:hotel_manager/data/mock_data.dart';
import 'package:hotel_manager/main.dart';
import 'package:hotel_manager/screens/rooms_screen.dart';
import 'package:hotel_manager/widgets/hotel_ui.dart';

void main() {
  testWidgets('dashboard shows hotel overview and live mock metrics', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const HotelManagerApp());

    expect(find.text('Hotel overview'), findsOneWidget);
    expect(find.text('Room Availability'), findsOneWidget);
    expect(find.text('Reservations'), findsWidgets);
    expect(find.text('Recent reservations'), findsOneWidget);
    expect(find.text('Live data not connected'), findsNothing);
  });

  testWidgets('manager can open a reservation and accept it', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const HotelManagerApp());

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

  testWidgets('bottom navigation opens room management', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const HotelManagerApp());

    await tester.tap(find.byIcon(Icons.bed_outlined).first);
    await tester.pumpAndSettle();

    expect(find.text('Room management'), findsOneWidget);
    expect(find.text('Room 101'), findsOneWidget);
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
          home: Scaffold(body: RoomsScreen(rooms: mockHotelRooms)),
        ),
      );

      expect(find.text('Room management'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Kabir Nair').first,
        150,
        scrollable: find.byType(Scrollable).last,
      );

      final guest = find.text('Kabir Nair').first;
      final guestRect = tester.getRect(guest);
      final card = find
          .ancestor(of: guest, matching: find.byType(HotelCard))
          .first;
      final cardRect = tester.getRect(card);
      expect(cardRect.contains(guestRect.topLeft), isTrue);
      expect(cardRect.contains(guestRect.bottomRight), isTrue);

      await tester.scrollUntilVisible(
        find.text('Room 305'),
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
    await tester.pumpWidget(const HotelManagerApp());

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
