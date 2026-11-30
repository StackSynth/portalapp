import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../theme/hotel_theme.dart';
import 'add_room_screen.dart';
import '../widgets/hotel_ui.dart';

class RoomsScreen extends StatefulWidget {
  const RoomsScreen({required this.rooms, super.key});

  final List<HotelRoom> rooms;

  @override
  State<RoomsScreen> createState() => _RoomsScreenState();
}

class _RoomsScreenState extends State<RoomsScreen> {
  RoomStatus? _filter;

  @override
  Widget build(BuildContext context) {
    final colors = HotelThemeColors.of(context);
    final rooms = widget.rooms
        .where((room) => _filter == null || room.status == _filter)
        .toList();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ScreenHeading(
                title: 'Room management',
                subtitle: 'Room inventory at The Grand Crest',
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (context) => const AddRoomScreen(),
                    ),
                  ),
                  icon: const Icon(Icons.add_rounded, size: 19),
                  label: const Text('Add room'),
                  style: FilledButton.styleFrom(
                    backgroundColor: colors.accent,
                    foregroundColor: colors.background,
                    visualDensity: VisualDensity.compact,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 36,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _RoomFilter(
                      label: 'All rooms',
                      selected: _filter == null,
                      onTap: () => setState(() => _filter = null),
                    ),
                    for (final status in RoomStatus.values)
                      _RoomFilter(
                        label: roomStatusLabel(status),
                        color: roomColor(context, status),
                        selected: _filter == status,
                        onTap: () => setState(() => _filter = status),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: rooms.isEmpty
              ? const EmptyState(
                  icon: Icons.bed_outlined,
                  title: 'No rooms match',
                  message: 'Choose a different availability filter.',
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                  itemCount: (rooms.length + 1) ~/ 2,
                  itemBuilder: (context, rowIndex) {
                    final firstIndex = rowIndex * 2;
                    final secondIndex = firstIndex + 1;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: _RoomCard(
                                room: rooms[firstIndex],
                                onTap: () => _showRoomDetails(
                                  context,
                                  rooms[firstIndex],
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: secondIndex < rooms.length
                                  ? _RoomCard(
                                      room: rooms[secondIndex],
                                      onTap: () => _showRoomDetails(
                                        context,
                                        rooms[secondIndex],
                                      ),
                                    )
                                  : const SizedBox.shrink(),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  void _showRoomDetails(BuildContext context, HotelRoom room) {
    final colors = HotelThemeColors.of(context);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: colors.surface,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 8, 22, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Room ${room.number}',
                style: TextStyle(
                  color: colors.heading,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 14),
              _RoomProperty(label: 'Category', value: room.category),
              _RoomProperty(
                label: 'Air conditioning',
                value: room.hasAc ? 'AC' : 'Non-AC',
              ),
              _RoomProperty(
                label: 'Capacity',
                value: '${room.capacity} guests',
              ),
              _RoomProperty(
                label: 'Rate per night',
                value: formatCurrency(room.pricePerNight),
              ),
              _RoomProperty(
                label: 'Current guest',
                value: room.currentGuest ?? '—',
              ),
              const SizedBox(height: 8),
              StatusBadge(
                label: roomStatusLabel(room.status),
                color: roomColor(context, room.status),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoomCard extends StatelessWidget {
  const _RoomCard({required this.room, required this.onTap});

  final HotelRoom room;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = HotelThemeColors.of(context);
    final color = roomColor(context, room.status);
    return HotelCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              AccentIcon(icon: Icons.bed_rounded, color: color, size: 36),
              const Spacer(),
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Room ${room.number}',
            style: TextStyle(
              color: colors.heading,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            room.category,
            style: TextStyle(color: colors.secondaryText, fontSize: 11),
          ),
          Text(
            '${room.hasAc ? 'AC' : 'Non-AC'}  ·  ${room.capacity} guests',
            style: TextStyle(color: colors.secondaryText, fontSize: 10),
          ),
          const SizedBox(height: 5),
          Text(
            '${formatCurrency(room.pricePerNight)} / night',
            style: TextStyle(
              color: colors.heading,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          StatusBadge(label: roomStatusLabel(room.status), color: color),
          if (room.currentGuest != null) ...[
            const SizedBox(height: 6),
            Text(
              room.currentGuest!,
              style: TextStyle(color: colors.secondaryText, fontSize: 10),
            ),
          ],
        ],
      ),
    );
  }
}

class _RoomFilter extends StatelessWidget {
  const _RoomFilter({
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
        padding: const EdgeInsets.symmetric(horizontal: 3),
      ),
    );
  }
}

class _RoomProperty extends StatelessWidget {
  const _RoomProperty({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = HotelThemeColors.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(color: colors.secondaryText, fontSize: 12),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: colors.heading,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
