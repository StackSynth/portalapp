import 'package:flutter/material.dart';

import '../widgets/hotel_ui.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({required this.onNotifications, super.key});

  final VoidCallback onNotifications;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      children: [
        const ScreenHeading(
          title: 'Manager profile',
          subtitle: 'Your account and preferences',
        ),
        const SizedBox(height: 18),
        const HotelCard(
          child: Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: Color(0xFF245E5D),
                child: Text(
                  'AM',
                  style: TextStyle(
                    color: hotelCyan,
                    fontWeight: FontWeight.w800,
                    fontSize: 17,
                  ),
                ),
              ),
              SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Alex Morgan',
                      style: TextStyle(
                        color: hotelWhite,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Hotel Manager  ·  The Grand Crest',
                      style: TextStyle(color: hotelMuted, fontSize: 11),
                    ),
                  ],
                ),
              ),
              Icon(Icons.edit_outlined, color: hotelMuted, size: 18),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'PREFERENCES',
          style: TextStyle(
            color: hotelMuted,
            fontSize: 10,
            letterSpacing: 1.4,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        _ProfileAction(
          icon: Icons.notifications_none_rounded,
          title: 'Notifications',
          subtitle: 'Recent hotel activity',
          color: hotelOrange,
          onTap: onNotifications,
        ),
        _ProfileAction(
          icon: Icons.tune_rounded,
          title: 'Settings',
          subtitle: 'App preferences and support',
          color: hotelBlue,
          onTap: () => _showInfo(
            context,
            'Settings',
            'Your hotel manager preferences are up to date.',
          ),
        ),
        _ProfileAction(
          icon: Icons.help_outline_rounded,
          title: 'Help and support',
          subtitle: 'Get assistance with your property',
          color: hotelCyan,
          onTap: () => _showInfo(
            context,
            'Help and support',
            'Contact your property administrator for assistance.',
          ),
        ),
        const SizedBox(height: 20),
        const Center(
          child: Text(
            'THE GRAND CREST  ·  MANAGER APP',
            style: TextStyle(
              color: hotelMuted,
              fontSize: 9,
              letterSpacing: 1.2,
            ),
          ),
        ),
      ],
    );
  }

  void _showInfo(BuildContext context, String title, String message) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: hotelSurface,
        title: Text(title, style: const TextStyle(color: hotelWhite)),
        content: Text(message, style: const TextStyle(color: hotelMuted)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Done', style: TextStyle(color: hotelCyan)),
          ),
        ],
      ),
    );
  }
}

class _ProfileAction extends StatelessWidget {
  const _ProfileAction({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 9),
    child: HotelCard(
      onTap: onTap,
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
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: const TextStyle(color: hotelMuted, fontSize: 11),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: hotelMuted),
        ],
      ),
    ),
  );
}
