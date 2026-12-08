import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../theme/hotel_theme.dart';

Color reservationColor(BuildContext context, ReservationStatus status) {
  final colors = HotelThemeColors.of(context);
  return switch (status) {
    ReservationStatus.pending => colors.warning,
    ReservationStatus.confirmed => colors.success,
    ReservationStatus.cancelled => colors.error,
    ReservationStatus.completed => colors.info,
  };
}

Color roomColor(BuildContext context, RoomStatus status) {
  final colors = HotelThemeColors.of(context);
  return switch (status) {
    RoomStatus.available => colors.success,
    RoomStatus.reserved => colors.warning,
    RoomStatus.occupied => colors.error,
    RoomStatus.maintenance => colors.secondaryText,
  };
}

String reservationLabel(ReservationStatus status) =>
    status.name[0].toUpperCase() + status.name.substring(1);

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
    final colors = HotelThemeColors.of(context);
    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: colors.border.withValues(alpha: .72)),
            boxShadow: [
              BoxShadow(
                color: colors.shadow,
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
    final colors = HotelThemeColors.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: colors.heading,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -.35,
                ),
              ),
              if (subtitle case final String subtitleText) ...[
                const SizedBox(height: 4),
                Text(
                  subtitleText,
                  style: TextStyle(color: colors.secondaryText, fontSize: 12),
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
    final colors = HotelThemeColors.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 38, horizontal: 18),
      child: Column(
        children: [
          AccentIcon(icon: icon, color: colors.accent, size: 60),
          const SizedBox(height: 14),
          Text(
            title,
            style: TextStyle(
              color: colors.heading,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(color: colors.secondaryText, height: 1.45),
          ),
        ],
      ),
    );
  }
}
