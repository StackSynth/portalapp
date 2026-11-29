import 'package:flutter/material.dart';

import 'data/mock_data.dart';
import 'screens/calendar_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/reservation_details_screen.dart';
import 'screens/reservations_screen.dart';
import 'screens/rooms_screen.dart';
import 'widgets/hotel_ui.dart';

void main() {
  runApp(const HotelManagerApp());
}

class HotelManagerApp extends StatelessWidget {
  const HotelManagerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'The Grand Crest | Hotel Manager',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: hotelBackground,
        colorScheme: ColorScheme.fromSeed(
          seedColor: hotelCyan,
          brightness: Brightness.dark,
          surface: hotelSurface,
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: const Color(0xFF222222),
          indicatorColor: hotelCyan.withValues(alpha: .18),
          labelTextStyle: WidgetStateProperty.resolveWith(
            (states) => TextStyle(
              color: states.contains(WidgetState.selected)
                  ? hotelCyan
                  : hotelMuted,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
          iconTheme: WidgetStateProperty.resolveWith(
            (states) => IconThemeData(
              color: states.contains(WidgetState.selected)
                  ? hotelCyan
                  : hotelMuted,
              size: 22,
            ),
          ),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: hotelBackground,
          foregroundColor: hotelWhite,
          centerTitle: false,
        ),
        fontFamily: 'Roboto',
      ),
      home: const ManagerHome(),
    );
  }
}

class ManagerHome extends StatefulWidget {
  const ManagerHome({super.key});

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
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: hotelSurface,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(20, 6, 20, 24),
          children: const [
            Text(
              'Notifications',
              style: TextStyle(
                color: hotelWhite,
                fontSize: 19,
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(height: 16),
            _NotificationItem(
              icon: Icons.bookmark_added_outlined,
              color: hotelGreen,
              title: 'New reservation received',
              subtitle: 'Isha Kapoor · Executive Suite',
              time: '12 min ago',
            ),
            SizedBox(height: 10),
            _NotificationItem(
              icon: Icons.login_rounded,
              color: hotelCyan,
              title: 'Guest check-in today',
              subtitle: 'Aarav Mehta · Room 204',
              time: 'Today',
            ),
            SizedBox(height: 10),
            _NotificationItem(
              icon: Icons.cleaning_services_outlined,
              color: hotelOrange,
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
      RoomsScreen(rooms: _rooms),
      CalendarScreen(
        reservations: _reservations,
        rooms: _rooms,
        onOpenReservation: _openReservation,
      ),
      ProfileScreen(onNotifications: _showNotifications),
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
                  style: const TextStyle(
                    color: hotelWhite,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(color: hotelMuted, fontSize: 11),
                ),
              ],
            ),
          ),
          Text(time, style: const TextStyle(color: hotelMuted, fontSize: 9)),
        ],
      ),
    );
  }
}
