import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../theme/hotel_theme.dart';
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
    final colors = HotelThemeColors.of(context);
    final selected = await showDatePicker(
      context: context,
      initialDate: _arrivalDateFilter ?? DateTime.now(),
      firstDate: DateTime(DateTime.now().year - 1),
      lastDate: DateTime(DateTime.now().year + 2),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: Theme.of(context).colorScheme
              .copyWith(primary: colors.accent, surface: colors.surface),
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
    final colors = HotelThemeColors.of(context);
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
                style: TextStyle(color: colors.heading),
                decoration: InputDecoration(
                  hintText: 'Search guest, ID or room type',
                  hintStyle: TextStyle(
                    color: colors.secondaryText,
                    fontSize: 13,
                  ),
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: colors.secondaryText,
                  ),
                  suffixIcon: _searchController.text.isEmpty
                      ? null
                      : IconButton(
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                          },
                          icon: Icon(
                            Icons.close_rounded,
                            color: colors.secondaryText,
                          ),
                        ),
                  filled: true,
                  fillColor: colors.input,
                  contentPadding: const EdgeInsets.symmetric(vertical: 13),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: colors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: colors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: colors.accent),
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
                              ? colors.secondaryText
                              : colors.background,
                        ),
                        label: Text(
                          _arrivalDateFilter == null
                              ? 'Arrival date'
                              : formatDate(_arrivalDateFilter!),
                        ),
                        labelStyle: TextStyle(
                          color: _arrivalDateFilter == null
                              ? colors.heading
                              : colors.background,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                        backgroundColor: _arrivalDateFilter == null
                            ? colors.surface
                            : colors.accent,
                        side: BorderSide(
                          color: _arrivalDateFilter == null
                              ? colors.border
                              : colors.accent,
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
                          labelStyle: TextStyle(
                            color: colors.heading,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                          backgroundColor: colors.surface,
                          side: BorderSide(color: colors.border),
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
                        color: reservationColor(context, status),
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
            color: colors.accent,
            backgroundColor: colors.surface,
            child: _loading
                ? Center(child: CircularProgressIndicator(color: colors.accent))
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
    this.color,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final colors = HotelThemeColors.of(context);
    final chipColor = color ?? colors.accent;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ActionChip(
        onPressed: onTap,
        label: Text(label),
        labelStyle: TextStyle(
          color: selected ? colors.background : colors.heading,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
        backgroundColor: selected ? chipColor : colors.surface,
        side: BorderSide(color: selected ? chipColor : colors.border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(horizontal: 4),
      ),
    );
  }
}
