import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'data/backend_config.dart';
import 'data/mock_data.dart';
import 'screens/calendar_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/login_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/reservation_details_screen.dart';
import 'screens/reservations_screen.dart';
import 'screens/rooms_screen.dart';
import 'theme/hotel_theme.dart';
import 'theme/theme_controller.dart';
import 'widgets/hotel_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    final config = await BackendConfig.fetch();
    await Supabase.initialize(
      url: config.supabaseUrl,
      publishableKey: config.supabasePublishableKey,
    );

    runApp(const HotelManagerApp());
  } on Exception catch (error) {
    runApp(_BackendStartupErrorApp(error: error));
  }
}

class _BackendStartupErrorApp extends StatelessWidget {
  const _BackendStartupErrorApp({required this.error});

  final Exception error;

  @override
  Widget build(BuildContext context) => MaterialApp(
    home: Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Could not connect to the backend.'),
              const SizedBox(height: 8),
              SelectableText(error.toString(), textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    ),
  );
}

class HotelManagerApp extends StatefulWidget {
  const HotelManagerApp({this.requireAuthentication = true, super.key});

  final bool requireAuthentication;

  @override
  State<HotelManagerApp> createState() => _HotelManagerAppState();
}

class _HotelManagerAppState extends State<HotelManagerApp> {
  final _themeController = ThemeController();
  late Future<void> _themeInitialization;

  @override
  void initState() {
    super.initState();
    _themeInitialization = _themeController.load();
  }

  @override
  void dispose() {
    _themeController.dispose();
    super.dispose();
  }

  void _retryThemeLoad() {
    setState(() => _themeInitialization = _themeController.load());
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _themeController,
      builder: (context, _) => MaterialApp(
        title: 'The Grand Crest | Hotel Manager',
        debugShowCheckedModeBanner: false,
        theme: lightTheme,
        darkTheme: darkTheme,
        themeMode: _themeController.themeMode,
        themeAnimationDuration: const Duration(milliseconds: 300),
        home: FutureBuilder<void>(
          future: _themeInitialization,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return _ThemeLoadError(onRetry: _retryThemeLoad);
            }
            if (snapshot.connectionState != ConnectionState.done) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }
            if (!widget.requireAuthentication) {
              return ManagerHome(themeController: _themeController);
            }
            return _AuthenticationGate(themeController: _themeController);
          },
        ),
      ),
    );
  }
}

class _AuthenticationGate extends StatelessWidget {
  const _AuthenticationGate({required this.themeController});

  final ThemeController themeController;

  @override
  Widget build(BuildContext context) {
    final auth = Supabase.instance.client.auth;
    return StreamBuilder<AuthState>(
      stream: auth.onAuthStateChange,
      initialData: AuthState(
        AuthChangeEvent.initialSession,
        auth.currentSession,
      ),
      builder: (context, snapshot) {
        final session = snapshot.hasData
            ? snapshot.data!.session
            : auth.currentSession;
        if (session == null) {
          return const LoginScreen();
        }
        return ManagerHome(
          themeController: themeController,
          currentUser: session.user,
          canInviteManagers: session.user.appMetadata['role'] == 'super_admin',
        );
      },
    );
  }
}

class _ThemeLoadError extends StatelessWidget {
  const _ThemeLoadError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = HotelThemeColors.of(context);
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.settings_outlined, color: colors.error, size: 36),
              const SizedBox(height: 12),
              Text(
                'Could not load appearance preferences.',
                textAlign: TextAlign.center,
                style: TextStyle(color: colors.heading),
              ),
              const SizedBox(height: 8),
              FilledButton(onPressed: onRetry, child: const Text('Try again')),
            ],
          ),
        ),
      ),
    );
  }
}

class ManagerHome extends StatefulWidget {
  const ManagerHome({
    required this.themeController,
    this.currentUser,
    this.canInviteManagers = false,
    super.key,
  });

  final ThemeController themeController;
  final User? currentUser;
  final bool canInviteManagers;

  @override
  State<ManagerHome> createState() => _ManagerHomeState();
}

class _ManagerHomeState extends State<ManagerHome> {
  int _selectedIndex = 0;
  late final List<HotelReservation> _reservations = createMockReservations(
    DateTime.now(),
  );
  final List<HotelRoom> _rooms = mockHotelRooms;

  void _openReservation(HotelReservation reservation) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => ReservationDetailsScreen(
          reservation: reservation,
          onStatusChanged: (status) {
            setState(() => reservation.status = status);
          },
        ),
      ),
    );
  }

  void _showNotifications() {
    final colors = HotelThemeColors.of(context);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: colors.surface,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(20, 6, 20, 24),
          children: [
            Text(
              'Notifications',
              style: TextStyle(
                color: colors.heading,
                fontSize: 19,
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(height: 16),
            _NotificationItem(
              icon: Icons.bookmark_added_outlined,
              color: colors.success,
              title: 'New reservation received',
              subtitle: 'Isha Kapoor · Executive Suite',
              time: '12 min ago',
            ),
            SizedBox(height: 10),
            _NotificationItem(
              icon: Icons.login_rounded,
              color: colors.accent,
              title: 'Guest check-in today',
              subtitle: 'Aarav Mehta · Room 204',
              time: 'Today',
            ),
            SizedBox(height: 10),
            _NotificationItem(
              icon: Icons.cleaning_services_outlined,
              color: colors.warning,
              title: 'Room maintenance',
              subtitle: 'Room 102 is marked for maintenance',
              time: 'Yesterday',
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardScreen(
        reservations: _reservations,
        rooms: _rooms,
        onOpenReservation: _openReservation,
        onNavigate: (index) => setState(() => _selectedIndex = index),
        onNotifications: _showNotifications,
      ),
      ReservationsScreen(
        reservations: _reservations,
        onOpenReservation: _openReservation,
      ),
      const RoomsScreen(),
      CalendarScreen(
        reservations: _reservations,
        rooms: _rooms,
        onOpenReservation: _openReservation,
      ),
      ProfileScreen(
        onNotifications: _showNotifications,
        themeMode: widget.themeController.themeMode,
        onThemeModeChanged: widget.themeController.setThemeMode,
        user: widget.currentUser,
        canInviteManagers: widget.canInviteManagers,
      ),
    ];

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: IndexedStack(index: _selectedIndex, children: pages),
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        height: 68,
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.space_dashboard_outlined),
            selectedIcon: Icon(Icons.space_dashboard_rounded),
            label: 'Overview',
          ),
          NavigationDestination(
            icon: Icon(Icons.book_online_outlined),
            selectedIcon: Icon(Icons.book_online_rounded),
            label: 'Reservations',
          ),
          NavigationDestination(
            icon: Icon(Icons.bed_outlined),
            selectedIcon: Icon(Icons.bed_rounded),
            label: 'Rooms',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month_rounded),
            label: 'Calendar',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class _NotificationItem extends StatelessWidget {
  const _NotificationItem({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.time,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final String time;

  @override
  Widget build(BuildContext context) {
    final colors = HotelThemeColors.of(context);
    return HotelCard(
      child: Row(
        children: [
          AccentIcon(icon: icon, color: color, size: 38),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: colors.heading,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(color: colors.secondaryText, fontSize: 11),
                ),
              ],
            ),
          ),
          Text(
            time,
            style: TextStyle(color: colors.secondaryText, fontSize: 9),
          ),
        ],
      ),
    );
  }
}
