import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/mock_data.dart';
import '../theme/hotel_theme.dart';
import '../widgets/hotel_ui.dart';

class ReservationDetailsScreen extends StatefulWidget {
  const ReservationDetailsScreen({
    required this.reservation,
    required this.onStatusChanged,
    super.key,
  });

  final HotelReservation reservation;
  final ValueChanged<ReservationStatus> onStatusChanged;

  @override
  State<ReservationDetailsScreen> createState() =>
      _ReservationDetailsScreenState();
}

class _ReservationDetailsScreenState extends State<ReservationDetailsScreen> {
  late ReservationStatus _status = widget.reservation.status;

  void _updateStatus(ReservationStatus status) {
    setState(() => _status = status);
    widget.onStatusChanged(status);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Reservation ${reservationLabel(status).toLowerCase()}.'),
      ),
    );
  }

  Future<void> _contactCustomer() async {
    await Clipboard.setData(ClipboardData(text: widget.reservation.phone));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Customer phone number copied to clipboard.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = HotelThemeColors.of(context);
    final reservation = widget.reservation;
    final color = reservationColor(context, _status);
    final subtotal = reservation.totalPrice / 1.12;
    final taxes = reservation.totalPrice - subtotal;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        backgroundColor: colors.background,
        foregroundColor: colors.heading,
        title: const Text(
          'Reservation details',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 6, 20, 24),
        children: [
          HotelCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'RESERVATION ID',
                        style: TextStyle(
                          color: colors.secondaryText,
                          fontSize: 10,
                          letterSpacing: 1.2,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    StatusBadge(label: reservationLabel(_status), color: color),
                  ],
                ),
                const SizedBox(height: 7),
                Text(
                  reservation.id,
                  style: TextStyle(
                    color: colors.heading,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  reservation.hotelName,
                  style: TextStyle(color: colors.secondaryText, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _DetailSection(
            title: 'Customer information',
            icon: Icons.person_outline_rounded,
            children: [
              _DetailRow(label: 'Guest name', value: reservation.guestName),
              _DetailRow(label: 'Email', value: reservation.email),
              _DetailRow(label: 'Phone', value: reservation.phone),
              _DetailRow(label: 'Guests', value: '${reservation.guestCount}'),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _contactCustomer,
                  icon: const Icon(Icons.phone_outlined, size: 17),
                  label: const Text('Contact customer'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: colors.accent,
                    side: BorderSide(color: colors.accent),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _DetailSection(
            title: 'Booking information',
            icon: Icons.calendar_month_outlined,
            children: [
              _DetailRow(
                label: 'Check-in',
                value: formatDate(reservation.checkIn, includeYear: true),
              ),
              _DetailRow(
                label: 'Check-out',
                value: formatDate(reservation.checkOut, includeYear: true),
              ),
              _DetailRow(
                label: 'Length of stay',
                value: '${reservation.nights} nights',
              ),
              _DetailRow(
                label: 'Number of guests',
                value: '${reservation.guestCount}',
              ),
            ],
          ),
          const SizedBox(height: 12),
          _DetailSection(
            title: 'Room details',
            icon: Icons.bed_outlined,
            children: [
              _DetailRow(label: 'Room category', value: reservation.roomType),
              _DetailRow(
                label: 'Quantity',
                value:
                    '${reservation.roomCount} ${reservation.roomCount == 1 ? 'room' : 'rooms'}',
              ),
              _DetailRow(
                label: 'Room number${reservation.roomCount == 1 ? '' : 's'}',
                value: reservation.roomNumbers.join(', '),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _DetailSection(
            title: 'Price and payment',
            icon: Icons.payments_outlined,
            children: [
              _DetailRow(
                label: 'Room subtotal',
                value: formatCurrency(subtotal),
              ),
              _DetailRow(label: 'Taxes and fees', value: formatCurrency(taxes)),
              Divider(color: colors.border, height: 22),
              _DetailRow(
                label: 'Total estimated price',
                value: formatCurrency(reservation.totalPrice),
                emphasize: true,
              ),
              _DetailRow(
                label: 'Payment method',
                value: reservation.paymentMethod,
              ),
              _DetailRow(
                label: 'Payment status',
                value: reservation.paymentStatus,
              ),
            ],
          ),
          if (_status == ReservationStatus.pending) ...[
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _updateStatus(ReservationStatus.cancelled),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: colors.error,
                      side: BorderSide(color: colors.error),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: const Text('Reject'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () => _updateStatus(ReservationStatus.confirmed),
                    style: FilledButton.styleFrom(
                      backgroundColor: colors.success,
                      foregroundColor: colors.background,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: const Text('Accept'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _DetailSection extends StatelessWidget {
  const _DetailSection({
    required this.title,
    required this.icon,
    required this.children,
  });

  final String title;
  final IconData icon;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = HotelThemeColors.of(context);
    return HotelCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AccentIcon(icon: icon, color: colors.accent, size: 34),
              const SizedBox(width: 10),
              Text(
                title,
                style: TextStyle(
                  color: colors.heading,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
    this.emphasize = false,
  });

  final String label;
  final String value;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final colors = HotelThemeColors.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(color: colors.secondaryText, fontSize: 12),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                color: emphasize ? colors.highlight : colors.heading,
                fontSize: emphasize ? 14 : 12,
                fontWeight: emphasize ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
