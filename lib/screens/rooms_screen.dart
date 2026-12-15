import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/hotel_models.dart';
import '../data/hotel_repository.dart';
import '../data/mock_data.dart';
import '../theme/hotel_theme.dart';
import 'add_room_screen.dart';
import '../widgets/hotel_ui.dart';

class RoomsScreen extends StatefulWidget {
  const RoomsScreen({
    this.loadAssignedHotels,
    this.loadRooms,
    this.roomImageUrlBuilder,
    super.key,
  });

  final Future<List<HotelModel>> Function()? loadAssignedHotels;
  final Future<List<RoomModel>> Function(String hotelId)? loadRooms;
  final String Function(String storagePath)? roomImageUrlBuilder;

  @override
  State<RoomsScreen> createState() => _RoomsScreenState();
}

class _RoomsScreenState extends State<RoomsScreen> {
  static const _roomImagesBucket = 'roomsphotos';

  RoomStatus? _filter;
  List<HotelModel> _hotels = const [];
  List<RoomModel> _rooms = const [];
  HotelModel? _selectedHotel;
  String? _error;
  bool _loading = true;
  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    _loadHotels();
  }

  Future<List<HotelModel>> _getAssignedHotels() {
    final loader = widget.loadAssignedHotels;
    return loader == null ? HotelRepository().getMyAssignedHotels() : loader();
  }

  Future<List<RoomModel>> _getRooms(String hotelId) {
    final loader = widget.loadRooms;
    return loader == null
        ? HotelRepository().getRoomsForHotel(hotelId)
        : loader(hotelId);
  }

  Future<void> _loadHotels() async {
    final requestId = ++_requestId;
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final hotels = await _getAssignedHotels();
      if (!mounted || requestId != _requestId) return;

      final previousHotelId = _selectedHotel?.id;
      HotelModel? selectedHotel;
      if (hotels.length == 1) {
        selectedHotel = hotels.single;
      } else if (previousHotelId != null) {
        for (final hotel in hotels) {
          if (hotel.id == previousHotelId) {
            selectedHotel = hotel;
            break;
          }
        }
      }

      setState(() {
        _hotels = hotels;
        _selectedHotel = selectedHotel;
        _rooms = const [];
        _loading = selectedHotel != null;
      });

      if (selectedHotel == null) return;

      final rooms = await _getRooms(selectedHotel.id);
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _rooms = rooms;
        _loading = false;
      });
    } on Exception catch (error) {
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _error = error.toString();
        _loading = false;
      });
    }
  }

  Future<void> _selectHotel(String hotelId) async {
    HotelModel? hotel;
    for (final assignedHotel in _hotels) {
      if (assignedHotel.id == hotelId) {
        hotel = assignedHotel;
        break;
      }
    }
    if (hotel == null) return;

    final requestId = ++_requestId;
    setState(() {
      _selectedHotel = hotel;
      _rooms = const [];
      _error = null;
      _loading = true;
    });

    try {
      final rooms = await _getRooms(hotel.id);
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _rooms = rooms;
        _loading = false;
      });
    } on Exception catch (error) {
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _error = error.toString();
        _loading = false;
      });
    }
  }

  Future<void> _refresh() => _loadHotels();

  List<RoomModel> get _filteredRooms => _rooms.where((room) {
    return _filter == null || _roomStatus(room.status) == _filter;
  }).toList();

  RoomStatus? _roomStatus(String status) {
    for (final roomStatus in RoomStatus.values) {
      if (roomStatus.name == status.trim().toLowerCase()) {
        return roomStatus;
      }
    }
    return null;
  }

  String _roomImageUrl(String path) =>
      widget.roomImageUrlBuilder?.call(path) ??
      Supabase.instance.client.storage
          .from(_roomImagesBucket)
          .getPublicUrl(path);

  @override
  Widget build(BuildContext context) {
    final colors = HotelThemeColors.of(context);
    final rooms = _filteredRooms;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ScreenHeading(
                title: 'Room management',
                subtitle: _selectedHotel == null
                    ? 'Room inventory at your assigned hotel'
                    : 'Room inventory at ${_selectedHotel!.name}',
              ),
              if (_hotels.length > 1) ...[
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  key: const ValueKey('assigned-hotel-selector'),
                  initialValue: _selectedHotel?.id,
                  decoration: const InputDecoration(labelText: 'Select hotel'),
                  isExpanded: true,
                  items: [
                    for (final hotel in _hotels)
                      DropdownMenuItem<String>(
                        value: hotel.id,
                        child: Text(
                          hotel.name,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (hotelId) {
                    if (hotelId != null) _selectHotel(hotelId);
                  },
                ),
              ],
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
          child: RefreshIndicator(
            onRefresh: _refresh,
            color: colors.accent,
            backgroundColor: colors.surface,
            child: _loading
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      const SizedBox(height: 110),
                      Center(
                        child: CircularProgressIndicator(color: colors.accent),
                      ),
                    ],
                  )
                : _error != null
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      const SizedBox(height: 40),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Column(
                          children: [
                            EmptyState(
                              icon: Icons.cloud_off_outlined,
                              title: 'Could not load rooms',
                              message: _error!,
                            ),
                            FilledButton.icon(
                              onPressed: _refresh,
                              icon: const Icon(Icons.refresh_rounded),
                              label: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  )
                : _hotels.isEmpty
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: const [
                      EmptyState(
                        icon: Icons.hotel_outlined,
                        title: 'No assigned hotels',
                        message: 'No active hotel assignments are available for this account.',
                      ),
                    ],
                  )
                : _selectedHotel == null
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: const [
                      EmptyState(
                        icon: Icons.hotel_outlined,
                        title: 'Select a hotel',
                        message: 'Choose one of your assigned hotels to view its rooms.',
                      ),
                    ],
                  )
                : rooms.isEmpty
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: const [
                      EmptyState(
                        icon: Icons.bed_outlined,
                        title: 'No rooms found',
                        message: 'This hotel has no rooms to display yet.',
                      ),
                    ],
                  )
                : ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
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
                                  imageUrlBuilder: _roomImageUrl,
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
                                        imageUrlBuilder: _roomImageUrl,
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
        ),
      ],
    );
  }

  void _showRoomDetails(BuildContext context, RoomModel room) {
    final colors = HotelThemeColors.of(context);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: colors.surface,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 8, 22, 28),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  room.roomName,
                  style: TextStyle(
                    color: colors.heading,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 14),
                _RoomProperty(label: 'Category', value: room.category ?? '—'),
                _RoomProperty(label: 'Quantity', value: '${room.quantity}'),
                _RoomProperty(
                  label: 'Capacity',
                  value: '${room.capacity} guests',
                ),
                ..._priceProperties(room),
                if (room.durationHours != null)
                  _RoomProperty(
                    label: 'Duration',
                    value: '${room.durationHours} hours',
                  ),
                if (room.extraGuestPrice != null)
                  _RoomProperty(
                    label: 'Extra guest charge',
                    value: formatCurrency(room.extraGuestPrice!),
                  ),
                _RoomProperty(
                  label: 'Status',
                  value: _statusLabel(room.status),
                ),
                if (room.description?.trim().isNotEmpty == true)
                  _RoomProperty(label: 'Description', value: room.description!),
                if (room.amenities?.isNotEmpty == true)
                  _RoomProperty(
                    label: 'Amenities',
                    value: room.amenities!.join(', '),
                  ),
                if (room.roomImages.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 132,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: room.roomImages.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 10),
                      itemBuilder: (context, index) => _RoomImage(
                        image: room.roomImages[index],
                        imageUrlBuilder: _roomImageUrl,
                        width: 210,
                        height: 132,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _priceProperties(RoomModel room) {
    final prices = <Widget>[];
    if (room.priceWithAc != null) {
      prices.add(
        _RoomProperty(
          label: 'AC rate per night',
          value: formatCurrency(room.priceWithAc!),
        ),
      );
    }
    if (room.priceWithoutAc != null) {
      prices.add(
        _RoomProperty(
          label: 'Non-AC rate per night',
          value: formatCurrency(room.priceWithoutAc!),
        ),
      );
    }
    if (prices.isEmpty) {
      prices.add(
        _RoomProperty(
          label: 'Rate per night',
          value: formatCurrency(room.pricePerNight),
        ),
      );
    }
    return prices;
  }

  String _statusLabel(String status) => status
      .trim()
      .replaceAll('_', ' ')
      .split(RegExp(r'\s+'))
      .where((word) => word.isNotEmpty)
      .map((word) => '${word[0].toUpperCase()}${word.substring(1)}')
      .join(' ');
}

class _RoomCard extends StatelessWidget {
  const _RoomCard({
    required this.room,
    required this.imageUrlBuilder,
    required this.onTap,
  });

  final RoomModel room;
  final String Function(String path) imageUrlBuilder;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = HotelThemeColors.of(context);
    final color = _statusColor(context, room.status);
    return HotelCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              if (room.roomImages.isEmpty)
                AccentIcon(icon: Icons.bed_rounded, color: color, size: 36)
              else
                _RoomImage(
                  image: room.roomImages.first,
                  imageUrlBuilder: imageUrlBuilder,
                  width: 48,
                  height: 42,
                ),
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
            room.roomName,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: colors.heading,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            room.category ?? 'Uncategorized',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: colors.secondaryText, fontSize: 11),
          ),
          Text(
            '${room.quantity} ${room.quantity == 1 ? 'room' : 'rooms'} · ${room.capacity} guests',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: colors.secondaryText, fontSize: 10),
          ),
          const SizedBox(height: 5),
          for (final price in _roomPrices(room))
            Text(
              price,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: colors.heading,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          const SizedBox(height: 8),
          StatusBadge(label: _statusLabel(room.status), color: color),
        ],
      ),
    );
  }

  List<String> _roomPrices(RoomModel room) {
    if (room.priceWithAc != null || room.priceWithoutAc != null) {
      return [
        if (room.priceWithAc != null)
          'AC ${formatCurrency(room.priceWithAc!)} / night',
        if (room.priceWithoutAc != null)
          'Non-AC ${formatCurrency(room.priceWithoutAc!)} / night',
      ];
    }
    final prefix = room.isAc == null
        ? ''
        : room.isAc!
        ? 'AC '
        : 'Non-AC ';
    return ['$prefix${formatCurrency(room.pricePerNight)} / night'];
  }

  String _statusLabel(String status) => status
      .trim()
      .replaceAll('_', ' ')
      .split(RegExp(r'\s+'))
      .where((word) => word.isNotEmpty)
      .map((word) => '${word[0].toUpperCase()}${word.substring(1)}')
      .join(' ');

  Color _statusColor(BuildContext context, String status) {
    for (final roomStatus in RoomStatus.values) {
      if (roomStatus.name == status.trim().toLowerCase()) {
        return roomColor(context, roomStatus);
      }
    }
    return HotelThemeColors.of(context).info;
  }
}

class _RoomImage extends StatelessWidget {
  const _RoomImage({
    required this.image,
    required this.imageUrlBuilder,
    required this.width,
    required this.height,
  });

  final RoomImageModel image;
  final String Function(String path) imageUrlBuilder;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final colors = HotelThemeColors.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(
        width: width,
        height: height,
        child: Image.network(
          imageUrlBuilder(image.storagePath),
          key: ValueKey('room-image-${image.id}'),
          fit: BoxFit.cover,
          semanticLabel: image.altText,
          errorBuilder: (context, error, stackTrace) => ColoredBox(
            color: colors.input,
            child: Icon(
              Icons.image_not_supported_outlined,
              color: colors.secondaryText,
            ),
          ),
        ),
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
                color: colors.heading,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
