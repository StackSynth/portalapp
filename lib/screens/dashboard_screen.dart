import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../theme/hotel_theme.dart';
import '../widgets/hotel_ui.dart';
import '../widgets/reservation_card.dart';

enum DashboardCategory {
  overview,
  rooms,
  reservations,
  guests,
  calendar,
  revenue,
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    required this.reservations,
    required this.rooms,
    required this.onOpenReservation,
    required this.onNavigate,
    required this.onNotifications,
    super.key,
  });

  final List<HotelReservation> reservations;
  final List<HotelRoom> rooms;
  final ValueChanged<HotelReservation> onOpenReservation;
  final ValueChanged<int> onNavigate;
  final VoidCallback onNotifications;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  DashboardCategory _category = DashboardCategory.overview;

  void _selectCategory(DashboardCategory category) {
    if (category == DashboardCategory.rooms) {
      widget.onNavigate(2);
      return;
    }
    if (category == DashboardCategory.reservations) {
      widget.onNavigate(1);
      return;
    }
    if (category == DashboardCategory.calendar) {
      widget.onNavigate(3);
      return;
    }
    setState(() => _category = category);
  }

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(
          child: _DashboardHeader(onNotifications: widget.onNotifications),
        ),
        SliverToBoxAdapter(child: _WelcomeBanner(today: today)),
        SliverToBoxAdapter(
          child: _CategoryBar(selected: _category, onSelect: _selectCategory),
        ),
        if (_category == DashboardCategory.overview)
          SliverToBoxAdapter(
            child: _OverviewContent(
              reservations: widget.reservations,
              rooms: widget.rooms,
              today: today,
              onOpenReservation: widget.onOpenReservation,
              onNavigate: widget.onNavigate,
            ),
          )
        else
          SliverToBoxAdapter(
            child: _CategoryContent(
              category: _category,
              reservations: widget.reservations,
              rooms: widget.rooms,
              today: today,
              onOpenReservation: widget.onOpenReservation,
            ),
          ),
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }
}

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader({required this.onNotifications});

  final VoidCallback onNotifications;

  @override
  Widget build(BuildContext context) {
    final colors = HotelThemeColors.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 16, 8),
      child: Row(
        children: [
          AccentIcon(icon: Icons.hotel_rounded, color: colors.accent, size: 42),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'THE GRAND CREST',
                  style: TextStyle(
                    color: colors.secondaryText,
                    fontSize: 9,
                    letterSpacing: 1.6,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Hotel Manager',
                  style: TextStyle(
                    color: colors.heading,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onNotifications,
            tooltip: 'Notifications',
            icon: Badge(
              smallSize: 8,
              backgroundColor: colors.warning,
              child: Icon(
                Icons.notifications_none_rounded,
                color: colors.heading,
              ),
            ),
          ),
          IconButton(
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'Manager profile is available in the Profile tab.',
                ),
              ),
            ),
            tooltip: 'Manager profile',
            icon: Icon(Icons.account_circle_outlined, color: colors.heading),
          ),
        ],
      ),
    );
  }
}

class _WelcomeBanner extends StatelessWidget {
  const _WelcomeBanner({required this.today});

  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final colors = HotelThemeColors.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Good morning, Alex',
                  style: TextStyle(
                    color: colors.heading,
                    fontSize: 23,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -.5,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Here’s what’s happening at your hotel today.',
                  style: TextStyle(color: colors.secondaryText, fontSize: 12),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              StatusBadge(label: 'Operational', color: colors.success),
              const SizedBox(height: 7),
              Text(
                formatDate(today, includeYear: true),
                style: TextStyle(color: colors.secondaryText, fontSize: 10),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CategoryBar extends StatelessWidget {
  const _CategoryBar({required this.selected, required this.onSelect});

  final DashboardCategory selected;
  final ValueChanged<DashboardCategory> onSelect;

  @override
  Widget build(BuildContext context) {
    final colors = HotelThemeColors.of(context);
    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: [
          for (final category in DashboardCategory.values)
            Padding(
              padding: const EdgeInsets.only(right: 9),
              child: ChoiceChip(
                label: Text(
                  category.name[0].toUpperCase() + category.name.substring(1),
                ),
                selected: category == selected,
                onSelected: (_) => onSelect(category),
                showCheckmark: false,
                selectedColor: colors.accent,
                backgroundColor: colors.surface,
                side: BorderSide(
                  color: category == selected ? colors.accent : colors.border,
                ),
                labelStyle: TextStyle(
                  color: category == selected
                      ? colors.background
                      : colors.heading,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _OverviewContent extends StatelessWidget {
  const _OverviewContent({
    required this.reservations,
    required this.rooms,
    required this.today,
    required this.onOpenReservation,
    required this.onNavigate,
  });

  final List<HotelReservation> reservations;
  final List<HotelRoom> rooms;
  final DateTime today;
  final ValueChanged<HotelReservation> onOpenReservation;
  final ValueChanged<int> onNavigate;

  @override
  Widget build(BuildContext context) {
    final colors = HotelThemeColors.of(context);
    final active = reservations.where(
      (r) =>
          r.status == ReservationStatus.pending ||
          r.status == ReservationStatus.confirmed,
    );
    final checkIns = reservations
        .where((r) => sameDate(r.checkIn, today))
        .length;
    final checkOuts = reservations
        .where((r) => sameDate(r.checkOut, today))
        .length;
    final staying = reservations
        .where((r) => reservationCoversDate(r, today))
        .fold<int>(0, (sum, r) => sum + r.guestCount);
    final upcoming = reservations
        .where(
          (r) =>
              r.checkIn.isAfter(today) &&
              r.status != ReservationStatus.cancelled,
        )
        .length;
    final pending = reservations
        .where((r) => r.status == ReservationStatus.pending)
        .length;
    final confirmed = reservations
        .where((r) => r.status == ReservationStatus.confirmed)
        .length;
    final cancelled = reservations
        .where((r) => r.status == ReservationStatus.cancelled)
        .length;
    final available = rooms
        .where((r) => r.status == RoomStatus.available)
        .length;
    final occupied = rooms.where((r) => r.status == RoomStatus.occupied).length;
    final maintenance = rooms
        .where((r) => r.status == RoomStatus.maintenance)
        .length;

    final cards = [
      _OverviewCardData(
        title: 'Room Availability',
        value: '$available',
        subtitle: 'rooms available',
        icon: Icons.bed_outlined,
        color: colors.accent,
        rows: [
          ('Total rooms', '${rooms.length}'),
          ('Occupied', '$occupied'),
          ('Maintenance', '$maintenance'),
        ],
        onTap: () => onNavigate(2),
      ),
      _OverviewCardData(
        title: 'Reservations',
        value: '${reservations.length}',
        subtitle: 'total reservations',
        icon: Icons.book_online_outlined,
        color: colors.info,
        rows: [
          ('Pending', '$pending'),
          ('Confirmed', '$confirmed'),
          ('Cancelled', '$cancelled'),
        ],
        onTap: () => onNavigate(1),
      ),
      _OverviewCardData(
        title: 'Guest Information',
        value: '$checkIns',
        subtitle: 'check-ins today',
        icon: Icons.groups_2_outlined,
        color: colors.warning,
        rows: [
          ('Check-outs today', '$checkOuts'),
          ('Currently staying', '$staying'),
          ('Upcoming arrivals', '$upcoming'),
        ],
        onTap: () => onNavigate(1),
      ),
      _OverviewCardData(
        title: 'Today at a glance',
        value: '${checkIns + checkOuts}',
        subtitle: 'guest movements',
        icon: Icons.wb_sunny_outlined,
        color: colors.highlight,
        rows: [
          ('Arrivals', '$checkIns'),
          ('Departures', '$checkOuts'),
          ('Active bookings', '${active.length}'),
        ],
        onTap: () => onNavigate(3),
      ),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ScreenHeading(
            title: 'Hotel overview',
            subtitle: 'A quick view of your property',
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, constraints) {
              const gap = 12.0;
              final cardWidth = (constraints.maxWidth - gap) / 2;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final card in cards)
                    SizedBox(
                      width: cardWidth,
                      child: _OverviewCard(data: card),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: 24),
          ScreenHeading(
            title: 'Recent reservations',
            subtitle: 'Latest guest activity',
            trailing: TextButton(
              onPressed: () => onNavigate(1),
              child: Text(
                'View all',
                style: TextStyle(
                  color: colors.accent,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          if (reservations.isEmpty)
            const EmptyState(
              icon: Icons.luggage_outlined,
              title: 'No reservations yet',
              message: 'New guest bookings will appear here.',
            )
          else
            ...reservations
                .take(3)
                .map(
                  (reservation) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: ReservationCard(
                      reservation: reservation,
                      compact: true,
                      onTap: () => onOpenReservation(reservation),
                    ),
                  ),
                ),
        ],
      ),
    );
  }
}

class _OverviewCardData {
  const _OverviewCardData({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.rows,
    required this.onTap,
  });

  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color color;
  final List<(String, String)> rows;
  final VoidCallback onTap;
}

class _OverviewCard extends StatelessWidget {
  const _OverviewCard({required this.data});

  final _OverviewCardData data;

  @override
  Widget build(BuildContext context) {
    final colors = HotelThemeColors.of(context);
    return HotelCard(
      onTap: data.onTap,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AccentIcon(icon: data.icon, color: data.color, size: 34),
              const Spacer(),
              Icon(
                Icons.arrow_outward_rounded,
                color: colors.secondaryText,
                size: 16,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            data.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: colors.heading,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            data.value,
            style: TextStyle(
              color: data.color,
              fontSize: 27,
              height: 1,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            data.subtitle,
            style: TextStyle(color: colors.secondaryText, fontSize: 10),
          ),
          const SizedBox(height: 12),
          for (final row in data.rows)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      row.$1,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: colors.secondaryText,
                        fontSize: 10,
                      ),
                    ),
                  ),
                  Text(
                    row.$2,
                    style: TextStyle(
                      color: colors.heading,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _CategoryContent extends StatelessWidget {
  const _CategoryContent({
    required this.category,
    required this.reservations,
    required this.rooms,
    required this.today,
    required this.onOpenReservation,
  });

  final DashboardCategory category;
  final List<HotelReservation> reservations;
  final List<HotelRoom> rooms;
  final DateTime today;
  final ValueChanged<HotelReservation> onOpenReservation;

  @override
  Widget build(BuildContext context) {
    final colors = HotelThemeColors.of(context);
    final isGuests = category == DashboardCategory.guests;
    final title = isGuests ? 'Guests in-house' : 'Revenue snapshot';
    final list = reservations
        .where(
          (r) => isGuests
              ? reservationCoversDate(r, today)
              : r.status == ReservationStatus.confirmed ||
                    r.status == ReservationStatus.completed,
        )
        .toList();
    final amount = reservations
        .where(
          (r) =>
              r.status == ReservationStatus.confirmed ||
              r.status == ReservationStatus.completed,
        )
        .fold<double>(0, (sum, r) => sum + r.totalPrice);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ScreenHeading(
            title: title,
            subtitle: isGuests
                ? 'Guests currently staying at your hotel'
                : 'Confirmed and completed booking value',
          ),
          const SizedBox(height: 14),
          HotelCard(
            child: Row(
              children: [
                AccentIcon(
                  icon: isGuests
                      ? Icons.groups_rounded
                      : Icons.payments_outlined,
                  color: isGuests ? colors.warning : colors.success,
                  size: 46,
                ),
                const SizedBox(width: 14),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isGuests
                          ? '${list.fold<int>(0, (sum, r) => sum + r.guestCount)} guests'
                          : formatCurrency(amount),
                      style: TextStyle(
                        color: colors.heading,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isGuests
                          ? '${rooms.length} rooms in the property'
                          : '${list.length} reservations included',
                      style: TextStyle(
                        color: colors.secondaryText,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          if (list.isEmpty)
            EmptyState(
              icon: isGuests
                  ? Icons.person_search_outlined
                  : Icons.query_stats_rounded,
              title: isGuests ? 'No guests in-house' : 'No revenue recorded',
              message: isGuests
                  ? 'Current stays will appear here.'
                  : 'Confirmed bookings will appear here.',
            )
          else
            ...list.map(
              (r) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: ReservationCard(
                  reservation: r,
                  compact: true,
                  onTap: () => onOpenReservation(r),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
