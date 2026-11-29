import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../widgets/hotel_ui.dart';
import '../widgets/reservation_card.dart';

class ReservationsScreen extends StatefulWidget {
  const ReservationsScreen({
    required this.reservations,
    required this.onOpenReservation,
    super.key,
  });

  final List<HotelReservation> reservations;
  final ValueChanged<HotelReservation> onOpenReservation;

  @override
  State<ReservationsScreen> createState() => _ReservationsScreenState();
}

class _ReservationsScreenState extends State<ReservationsScreen> {
  final _searchController = TextEditingController();
  ReservationStatus? _filter;
  DateTime? _arrivalDateFilter;
  bool _loading = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    setState(() => _loading = true);
    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _chooseArrivalDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _arrivalDateFilter ?? DateTime.now(),
      firstDate: DateTime(DateTime.now().year - 1),
      lastDate: DateTime(DateTime.now().year + 2),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: Theme.of(context).colorScheme
              .copyWith(primary: hotelCyan, surface: hotelSurface),
        ),
        child: child!,
      ),
    );
    if (selected != null && mounted) {
      setState(() => _arrivalDateFilter = selected);
    }
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text.trim().toLowerCase();
    final filtered = widget.reservations.where((r) {
      final matchesStatus = _filter == null || r.status == _filter;
      final matchesQuery =
          query.isEmpty ||
          r.guestName.toLowerCase().contains(query) ||
          r.id.toLowerCase().contains(query) ||
          r.roomType.toLowerCase().contains(query);
      final matchesArrivalDate =
          _arrivalDateFilter == null ||
          sameDate(r.checkIn, _arrivalDateFilter!);
      return matchesStatus && matchesQuery && matchesArrivalDate;
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
          child: Column(
            children: [
              const ScreenHeading(
                title: 'Reservations',
                subtitle: 'Manage bookings at The Grand Crest',
              ),
              const SizedBox(height: 15),
              TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                style: const TextStyle(color: hotelWhite),
                decoration: InputDecoration(
                  hintText: 'Search guest, ID or room type',
                  hintStyle: const TextStyle(color: hotelMuted, fontSize: 13),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: hotelMuted,
                  ),
                  suffixIcon: _searchController.text.isEmpty
                      ? null
                      : IconButton(
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                          },
                          icon: const Icon(
                            Icons.close_rounded,
                            color: hotelMuted,
                          ),
                        ),
                  filled: true,
                  fillColor: hotelSurface,
                  contentPadding: const EdgeInsets.symmetric(vertical: 13),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: hotelBorder),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: hotelBorder),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: hotelCyan),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 36,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ActionChip(
                        onPressed: _chooseArrivalDate,
                        avatar: Icon(
                          Icons.calendar_today_outlined,
                          size: 14,
                          color: _arrivalDateFilter == null
                              ? hotelMuted
                              : hotelBackground,
                        ),
                        label: Text(
                          _arrivalDateFilter == null
                              ? 'Arrival date'
                              : formatDate(_arrivalDateFilter!),
                        ),
                        labelStyle: TextStyle(
                          color: _arrivalDateFilter == null
                              ? hotelWhite
                              : hotelBackground,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                        backgroundColor: _arrivalDateFilter == null
                            ? hotelSurface
                            : hotelCyan,
                        side: BorderSide(
                          color: _arrivalDateFilter == null
                              ? hotelBorder
                              : hotelCyan,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                      ),
                    ),
                    if (_arrivalDateFilter != null)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ActionChip(
                          onPressed: () =>
                              setState(() => _arrivalDateFilter = null),
                          label: const Text('Clear date'),
                          labelStyle: const TextStyle(
                            color: hotelWhite,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                          backgroundColor: hotelSurface,
                          side: const BorderSide(color: hotelBorder),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                        ),
                      ),
                    _FilterChip(
                      label: 'All',
                      selected: _filter == null,
                      onTap: () => setState(() => _filter = null),
                    ),
                    for (final status in ReservationStatus.values)
                      _FilterChip(
                        label: reservationLabel(status),
                        selected: _filter == status,
                        color: reservationColor(status),
                        onTap: () => setState(() => _filter = status),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _refresh,
            color: hotelCyan,
            backgroundColor: hotelSurface,
            child: _loading
                ? const Center(
                    child: CircularProgressIndicator(color: hotelCyan),
                  )
                : filtered.isEmpty
                ? ListView(
                    children: const [
                      SizedBox(height: 30),
                      EmptyState(
                        icon: Icons.search_off_rounded,
                        title: 'No reservations found',
                        message: 'Try another search or status filter.',
                      ),
                    ],
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) => ReservationCard(
                      reservation: filtered[index],
                      onTap: () => widget.onOpenReservation(filtered[index]),
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.color = hotelCyan,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ActionChip(
        onPressed: onTap,
        label: Text(label),
        labelStyle: TextStyle(
          color: selected ? hotelBackground : hotelWhite,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
        backgroundColor: selected ? color : hotelSurface,
        side: BorderSide(color: selected ? color : hotelBorder),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(horizontal: 4),
      ),
    );
  }
}
