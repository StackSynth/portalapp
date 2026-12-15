import 'package:supabase_flutter/supabase_flutter.dart';

import 'hotel_models.dart';

class HotelRepository {
  static const _allowedRoles = <String>[
    'manager',
    'hotel_admin',
    'receptionist',
  ];

  static const _hotelColumns =
      'id,name,address,city,state,country,description,manager_id,is_active,created_at';

  static const _roomColumns =
      'id,hotel_id,room_name,category,quantity,capacity,price_with_ac,'
      'price_without_ac,duration_hours,status,description,amenities,is_ac,'
      'price_per_night,extra_guest_price,created_at,updated_at,'
      'room_images(id,room_id,storage_path,alt_text,display_order)';

  final _client = Supabase.instance.client;

  Future<List<HotelModel>> getMyAssignedHotels() async {
    final userId = _authenticatedUserId;
    final memberships = await _client
        .from('hotel_memberships')
        .select('hotel_id')
        .eq('user_id', userId)
        .eq('is_active', true)
        .inFilter('role', _allowedRoles);

    final hotelIds = memberships
        .map((membership) => membership['hotel_id'] as String)
        .toSet()
        .toList(growable: false);
    if (hotelIds.isEmpty) {
      return const [];
    }

    final hotels = await _client
        .from('hotels')
        .select(_hotelColumns)
        .inFilter('id', hotelIds)
        .eq('is_active', true)
        .order('name');

    return hotels
        .map((hotel) => HotelModel.fromJson(hotel))
        .toList(growable: false);
  }

  Future<AssignedHotelResult> getMyAssignedHotel() async =>
      AssignedHotelResult.fromHotels(await getMyAssignedHotels());

  Future<List<RoomModel>> getRoomsForHotel(String hotelId) async {
    if (hotelId.trim().isEmpty) {
      throw ArgumentError.value(hotelId, 'hotelId', 'Must not be empty.');
    }

    final userId = _authenticatedUserId;
    final membership = await _client
        .from('hotel_memberships')
        .select('id')
        .eq('user_id', userId)
        .eq('hotel_id', hotelId)
        .eq('is_active', true)
        .inFilter('role', _allowedRoles)
        .maybeSingle();
    if (membership == null) {
      throw NoActiveHotelMembershipException(hotelId);
    }

    final hotel = await _client
        .from('hotels')
        .select('id,is_active')
        .eq('id', hotelId)
        .maybeSingle();
    if (hotel == null) {
      throw HotelUnavailableException(hotelId);
    }
    if (hotel['is_active'] != true) {
      throw InactiveHotelException(hotelId);
    }

    final rooms = await _client
        .from('rooms')
        .select(_roomColumns)
        .eq('hotel_id', hotelId)
        .order('display_order', referencedTable: 'room_images');

    return rooms
        .map((room) => RoomModel.fromJson(room))
        .toList(growable: false);
  }

  String get _authenticatedUserId {
    final userId = _client.auth.currentSession?.user.id;
    if (userId == null || userId.isEmpty) {
      throw const UnauthenticatedHotelAccessException();
    }
    return userId;
  }
}

class UnauthenticatedHotelAccessException implements Exception {
  const UnauthenticatedHotelAccessException();

  @override
  String toString() => 'Sign in before accessing hotel data.';
}

class NoActiveHotelMembershipException implements Exception {
  const NoActiveHotelMembershipException(this.hotelId);

  final String hotelId;

  @override
  String toString() =>
      'No active, permitted membership exists for hotel $hotelId.';
}

class HotelUnavailableException implements Exception {
  const HotelUnavailableException(this.hotelId);

  final String hotelId;

  @override
  String toString() => 'Hotel $hotelId is not available to this account.';
}

class InactiveHotelException implements Exception {
  const InactiveHotelException(this.hotelId);

  final String hotelId;

  @override
  String toString() => 'Hotel $hotelId is inactive.';
}
