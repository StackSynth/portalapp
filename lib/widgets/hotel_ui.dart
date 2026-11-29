import 'package:flutter/material.dart';

import '../data/mock_data.dart';

const hotelBackground = Color(0xFF292929);
const hotelSurface = Color(0xFF333333);
const hotelSurfaceRaised = Color(0xFF3A3A3A);
const hotelBorder = Color(0xFF484848);
const hotelWhite = Color(0xFFF7F8F8);
const hotelMuted = Color(0xFFA6A9AA);
const hotelCyan = Color(0xFF35D0D0);
const hotelGreen = Color(0xFF45CC8A);
const hotelOrange = Color(0xFFFFA64D);
const hotelBlue = Color(0xFF68A7FF);
const hotelYellow = Color(0xFFFFD166);
const hotelRed = Color(0xFFFF6B6B);

Color reservationColor(ReservationStatus status) => switch (status) {
  ReservationStatus.pending => hotelOrange,
  ReservationStatus.confirmed => hotelGreen,
  ReservationStatus.cancelled => hotelRed,
  ReservationStatus.completed => hotelBlue,
};

String reservationLabel(ReservationStatus status) =>
    status.name[0].toUpperCase() + status.name.substring(1);

Color roomColor(RoomStatus status) => switch (status) {
  RoomStatus.available => hotelGreen,
  RoomStatus.reserved => hotelOrange,
  RoomStatus.occupied => hotelRed,
  RoomStatus.maintenance => hotelMuted,
};

String roomStatusLabel(RoomStatus status) => switch (status) {
  RoomStatus.available => 'Available',
  RoomStatus.reserved => 'Reserved',
  RoomStatus.occupied => 'Occupied',
  RoomStatus.maintenance => 'Maintenance',
};

class HotelCard extends StatelessWidget {
  const HotelCard({
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: hotelSurface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: hotelBorder.withValues(alpha: .72)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x22000000),
                blurRadius: 16,
                offset: Offset(0, 7),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}

class AccentIcon extends StatelessWidget {
  const AccentIcon({
    required this.icon,
    required this.color,
    this.size = 38,
    super.key,
  });

  final IconData icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: .15),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, size: size * .5, color: color),
    );
  }
}

class StatusBadge extends StatelessWidget {
  const StatusBadge({required this.label, required this.color, super.key});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .13),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: color.withValues(alpha: .24)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class ScreenHeading extends StatelessWidget {
  const ScreenHeading({
    required this.title,
    this.subtitle,
    this.trailing,
    super.key,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: hotelWhite,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -.35,
                ),
              ),
              if (subtitle case final String subtitleText) ...[
                const SizedBox(height: 4),
                Text(
                  subtitleText,
                  style: const TextStyle(color: hotelMuted, fontSize: 12),
                ),
              ],
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    required this.icon,
    required this.title,
    required this.message,
    super.key,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 38, horizontal: 18),
      child: Column(
        children: [
          AccentIcon(icon: icon, color: hotelCyan, size: 60),
          const SizedBox(height: 14),
          Text(
            title,
            style: const TextStyle(
              color: hotelWhite,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: hotelMuted, height: 1.45),
          ),
        ],
      ),
    );
  }
}
