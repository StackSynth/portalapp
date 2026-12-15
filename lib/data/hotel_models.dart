class HotelModel {
  const HotelModel({
    required this.id,
    required this.name,
    this.address,
    this.city,
    this.state,
    this.country,
    this.description,
    this.managerId,
    this.isActive,
    this.createdAt,
  });

  final String id;
  final String name;
  final String? address;
  final String? city;
  final String? state;
  final String? country;
  final String? description;
  final String? managerId;
  final bool? isActive;
  final DateTime? createdAt;

  factory HotelModel.fromJson(Map<String, dynamic> json) => HotelModel(
    id: _requiredString(json, 'id'),
    name: _requiredString(json, 'name'),
    address: json['address'] as String?,
    city: json['city'] as String?,
    state: json['state'] as String?,
    country: json['country'] as String?,
    description: json['description'] as String?,
    managerId: json['manager_id'] as String?,
    isActive: json['is_active'] as bool?,
    createdAt: _optionalDateTime(json['created_at'], 'created_at'),
  );
}

class RoomImageModel {
  const RoomImageModel({
    required this.id,
    required this.roomId,
    required this.storagePath,
    this.altText,
    this.displayOrder,
  });

  final String id;
  final String roomId;
  final String storagePath;
  final String? altText;
  final int? displayOrder;

  factory RoomImageModel.fromJson(Map<String, dynamic> json) => RoomImageModel(
    id: _requiredString(json, 'id'),
    roomId: _requiredString(json, 'room_id'),
    storagePath: _requiredString(json, 'storage_path'),
    altText: json['alt_text'] as String?,
    displayOrder: json['display_order'] as int?,
  );
}

class RoomModel {
  const RoomModel({
    required this.id,
    required this.hotelId,
    required this.roomName,
    required this.quantity,
    required this.capacity,
    required this.status,
    required this.pricePerNight,
    required this.roomImages,
    this.category,
    this.priceWithAc,
    this.priceWithoutAc,
    this.durationHours,
    this.description,
    this.amenities,
    this.isAc,
    this.extraGuestPrice,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String hotelId;
  final String roomName;
  final String? category;
  final int quantity;
  final int capacity;
  final double? priceWithAc;
  final double? priceWithoutAc;
  final int? durationHours;
  final String status;
  final String? description;
  final List<String>? amenities;
  final bool? isAc;
  final double pricePerNight;
  final double? extraGuestPrice;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final List<RoomImageModel> roomImages;

  factory RoomModel.fromJson(Map<String, dynamic> json) {
    final rawImages = json['room_images'];
    if (rawImages is! List) {
      throw const FormatException('Expected room_images to be a list.');
    }

    final roomImages = rawImages.map((image) {
      final imageJson = _objectMap(image, 'room_images item');
      return RoomImageModel.fromJson(imageJson);
    }).toList()..sort(_compareImageOrder);

    return RoomModel(
      id: _requiredString(json, 'id'),
      hotelId: _requiredString(json, 'hotel_id'),
      roomName: _requiredString(json, 'room_name'),
      category: json['category'] as String?,
      quantity: _requiredInt(json, 'quantity'),
      capacity: _requiredInt(json, 'capacity'),
      priceWithAc: _optionalDouble(json['price_with_ac'], 'price_with_ac'),
      priceWithoutAc: _optionalDouble(
        json['price_without_ac'],
        'price_without_ac',
      ),
      durationHours: json['duration_hours'] as int?,
      status: _requiredString(json, 'status'),
      description: json['description'] as String?,
      amenities: _optionalStringList(json['amenities'], 'amenities'),
      isAc: json['is_ac'] as bool?,
      pricePerNight: _requiredDouble(json, 'price_per_night'),
      extraGuestPrice: _optionalDouble(
        json['extra_guest_price'],
        'extra_guest_price',
      ),
      createdAt: _optionalDateTime(json['created_at'], 'created_at'),
      updatedAt: _optionalDateTime(json['updated_at'], 'updated_at'),
      roomImages: List.unmodifiable(roomImages),
    );
  }
}

sealed class AssignedHotelResult {
  const AssignedHotelResult();

  factory AssignedHotelResult.fromHotels(List<HotelModel> hotels) {
    if (hotels.isEmpty) {
      return const NoAssignedHotel();
    }
    if (hotels.length == 1) {
      return SingleAssignedHotel(hotels.single);
    }
    return MultipleAssignedHotels(hotels);
  }
}

final class NoAssignedHotel extends AssignedHotelResult {
  const NoAssignedHotel();
}

final class SingleAssignedHotel extends AssignedHotelResult {
  const SingleAssignedHotel(this.hotel);

  final HotelModel hotel;
}

final class MultipleAssignedHotels extends AssignedHotelResult {
  MultipleAssignedHotels(List<HotelModel> hotels)
    : hotels = List.unmodifiable(hotels);

  final List<HotelModel> hotels;
}

int _compareImageOrder(RoomImageModel first, RoomImageModel second) {
  final firstOrder = first.displayOrder;
  final secondOrder = second.displayOrder;
  if (firstOrder == null) {
    return secondOrder == null ? 0 : 1;
  }
  if (secondOrder == null) {
    return -1;
  }
  return firstOrder.compareTo(secondOrder);
}

String _requiredString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is String) {
    return value;
  }
  throw FormatException('Expected $key to be a non-null string.');
}

int _requiredInt(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is int) {
    return value;
  }
  throw FormatException('Expected $key to be a non-null integer.');
}

double _requiredDouble(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is num) {
    return value.toDouble();
  }
  throw FormatException('Expected $key to be a non-null number.');
}

double? _optionalDouble(Object? value, String key) {
  if (value == null) {
    return null;
  }
  if (value is num) {
    return value.toDouble();
  }
  throw FormatException('Expected $key to be a number or null.');
}

DateTime? _optionalDateTime(Object? value, String key) {
  if (value == null) {
    return null;
  }
  if (value is String) {
    return DateTime.parse(value);
  }
  throw FormatException('Expected $key to be a timestamp string or null.');
}

List<String>? _optionalStringList(Object? value, String key) {
  if (value == null) {
    return null;
  }
  if (value is! List) {
    throw FormatException('Expected $key to be a string list or null.');
  }
  return value
      .map((item) {
        if (item is String) {
          return item;
        }
        throw FormatException('Expected every $key item to be a string.');
      })
      .toList(growable: false);
}

Map<String, dynamic> _objectMap(Object? value, String key) {
  if (value is Map<String, dynamic>) {
    return value;
  }
  if (value is Map) {
    final result = <String, dynamic>{};
    for (final entry in value.entries) {
      if (entry.key is! String) {
        throw FormatException('Expected $key keys to be strings.');
      }
      result[entry.key as String] = entry.value;
    }
    return result;
  }
  throw FormatException('Expected $key to be an object.');
}
