import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../theme/hotel_theme.dart';
import 'hotel_ui.dart';

class ReservationCard extends StatelessWidget {
  const ReservationCard({
    required this.reservation,
    required this.onTap,
    this.compact = false,
    super.key,
  });

  final HotelReservation reservation;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = HotelThemeColors.of(context);
    final statusColor = reservationColor(context, reservation.status);
    return HotelCard(
      onTap: onTap,
      padding: EdgeInsets.all(compact ? 14 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  reservation.guestName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colors.heading,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              StatusBadge(
                label: reservationLabel(reservation.status),
                color: statusColor,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${reservation.id}  ·  ${reservation.hotelName}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: colors.secondaryText, fontSize: 11),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Icon(Icons.bed_outlined, size: 16, color: colors.accent),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  '${reservation.roomType}  ·  ${reservation.roomCount} ${reservation.roomCount == 1 ? 'room' : 'rooms'}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: colors.heading, fontSize: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          Row(
            children: [
              Icon(
                Icons.calendar_today_outlined,
                size: 14,
                color: colors.secondaryText,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  '${formatDate(reservation.checkIn)} – ${formatDate(reservation.checkOut)}  ·  ${reservation.nights} nights',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: colors.secondaryText, fontSize: 11),
                ),
              ),
              Text(
                formatCurrency(reservation.totalPrice),
                style: TextStyle(
                  color: colors.highlight,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          if (!compact) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                _MiniInfo(
                  icon: Icons.people_outline_rounded,
                  label: '${reservation.guestCount} guests',
                ),
                const SizedBox(width: 16),
                _MiniInfo(
                  icon: Icons.payments_outlined,
                  label: reservation.paymentStatus,
                ),
                const Spacer(),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 13,
                  color: colors.secondaryText,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _MiniInfo extends StatelessWidget {
  const _MiniInfo({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = HotelThemeColors.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: colors.secondaryText),
        const SizedBox(width: 5),
        Text(
          label,
          style: TextStyle(color: colors.secondaryText, fontSize: 11),
        ),
      ],
    );
  }
}
