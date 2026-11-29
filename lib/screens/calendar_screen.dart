import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../widgets/hotel_ui.dart';
import '../widgets/reservation_card.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({
    required this.reservations,
    required this.rooms,
    required this.onOpenReservation,
    super.key,
  });

  final List<HotelReservation> reservations;
  final List<HotelRoom> rooms;
  final ValueChanged<HotelReservation> onOpenReservation;

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime _selectedDate = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final firstOfMonth = DateTime(_month.year, _month.month);
    final startOffset = firstOfMonth.weekday - 1;
    final monthTitle = _monthTitle(_month);
    final selectedReservations = widget.reservations
        .where(
          (reservation) => reservationCoversDate(reservation, _selectedDate),
        )
        .toList();
    final bookedRooms = selectedReservations.fold<int>(
      0,
      (total, reservation) => total + reservation.roomCount,
    );
    final availableRooms = (widget.rooms.length - bookedRooms).clamp(
      0,
      widget.rooms.length,
    );
    final fullyBooked =
        widget.rooms.isNotEmpty && bookedRooms >= widget.rooms.length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      children: [
        const ScreenHeading(
          title: 'Booking calendar',
          subtitle: 'Room availability by date',
        ),
        const SizedBox(height: 16),
        HotelCard(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
          child: Column(
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () => setState(
                      () => _month = DateTime(_month.year, _month.month - 1),
                    ),
                    icon: const Icon(
                      Icons.chevron_left_rounded,
                      color: hotelWhite,
                    ),
                    tooltip: 'Previous month',
                  ),
                  Expanded(
                    child: Text(
                      monthTitle,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: hotelWhite,
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => setState(
                      () => _month = DateTime(_month.year, _month.month + 1),
                    ),
                    icon: const Icon(
                      Icons.chevron_right_rounded,
                      color: hotelWhite,
                    ),
                    tooltip: 'Next month',
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: const ['M', 'T', 'W', 'T', 'F', 'S', 'S']
                    .map(
                      (day) => Expanded(
                        child: Center(
                          child: Text(
                            day,
                            style: const TextStyle(
                              color: hotelMuted,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 9),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: 42,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  mainAxisSpacing: 4,
                  crossAxisSpacing: 4,
                  childAspectRatio: .9,
                ),
                itemBuilder: (context, index) {
                  final date = DateTime(
                    _month.year,
                    _month.month,
                    index - startOffset + 1,
                  );
                  final inMonth = date.month == _month.month;
                  final selected = sameDate(date, _selectedDate);
                  final booked = _bookedFor(date);
                  final color = _availabilityColor(booked);
                  return Semantics(
                    button: true,
                    label:
                        '${formatDate(date, includeYear: true)}, $booked rooms booked',
                    child: InkWell(
                      key: ValueKey(
                        'calendar-date-${date.year}-${date.month}-${date.day}',
                      ),
                      borderRadius: BorderRadius.circular(12),
                      onTap: () {
                        setState(() {
                          _selectedDate = date;
                          if (!inMonth) {
                            _month = DateTime(date.year, date.month);
                          }
                        });
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        decoration: BoxDecoration(
                          color: selected
                              ? hotelCyan.withValues(alpha: .18)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: selected
                                ? hotelCyan
                                : color.withValues(alpha: inMonth ? .25 : .08),
                            width: selected ? 1.5 : 1,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '${date.day}',
                              style: TextStyle(
                                color: inMonth
                                    ? (selected ? hotelCyan : hotelWhite)
                                    : hotelMuted.withValues(alpha: .45),
                                fontSize: 12,
                                fontWeight: selected
                                    ? FontWeight.w800
                                    : FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              width: 5,
                              height: 5,
                              decoration: BoxDecoration(
                                color: inMonth ? color : Colors.transparent,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              const Wrap(
                spacing: 14,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  _Legend(color: hotelGreen, label: 'Available'),
                  _Legend(color: hotelOrange, label: 'Partially booked'),
                  _Legend(color: hotelRed, label: 'Fully booked'),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        HotelCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Availability details',
                      style: TextStyle(
                        color: hotelWhite,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (fullyBooked)
                    const StatusBadge(label: 'FULLY BOOKED', color: hotelRed),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                formatDate(_selectedDate, includeYear: true),
                style: const TextStyle(color: hotelMuted, fontSize: 12),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  _AvailabilityMetric(
                    label: 'Total rooms',
                    value: '${widget.rooms.length}',
                    color: hotelBlue,
                  ),
                  _AvailabilityMetric(
                    label: 'Booked',
                    value: '$bookedRooms',
                    color: fullyBooked ? hotelRed : hotelOrange,
                  ),
                  _AvailabilityMetric(
                    label: 'Available',
                    value: '$availableRooms',
                    color: availableRooms == 0 ? hotelRed : hotelGreen,
                  ),
                ],
              ),
              if (fullyBooked) ...[
                const SizedBox(height: 13),
                const Row(
                  children: [
                    Icon(
                      Icons.error_outline_rounded,
                      color: hotelRed,
                      size: 17,
                    ),
                    SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        'All hotel rooms are booked for this date.',
                        style: TextStyle(
                          color: hotelRed,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 18),
        ScreenHeading(
          title: 'Reservations',
          subtitle: selectedReservations.isEmpty
              ? 'No active stays on this date'
              : '${selectedReservations.length} booking${selectedReservations.length == 1 ? '' : 's'} include this date',
        ),
        const SizedBox(height: 10),
        if (selectedReservations.isEmpty)
          const EmptyState(
            icon: Icons.event_available_outlined,
            title: 'No bookings for this date',
            message: 'Choose another date to see its reservation schedule.',
          )
        else
          ...selectedReservations.map(
            (reservation) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: ReservationCard(
                reservation: reservation,
                compact: true,
                onTap: () => widget.onOpenReservation(reservation),
              ),
            ),
          ),
      ],
    );
  }

  int _bookedFor(DateTime date) => widget.reservations
      .where((reservation) => reservationCoversDate(reservation, date))
      .fold<int>(0, (total, reservation) => total + reservation.roomCount);

  Color _availabilityColor(int booked) {
    if (widget.rooms.isNotEmpty && booked >= widget.rooms.length) {
      return hotelRed;
    }
    if (booked > 0) return hotelOrange;
    return hotelGreen;
  }

  String _monthTitle(DateTime date) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${months[date.month - 1]} ${date.year}';
  }
}

class _AvailabilityMetric extends StatelessWidget {
  const _AvailabilityMetric({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: hotelMuted, fontSize: 10)),
        const SizedBox(height: 5),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 19,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    ),
  );
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 7,
        height: 7,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      const SizedBox(width: 5),
      Text(label, style: const TextStyle(color: hotelMuted, fontSize: 9)),
    ],
  );
}
