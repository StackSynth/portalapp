import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_manager/data/hotel_models.dart';

void main() {
  group('AssignedHotelResult.fromHotels', () {
    test('returns an explicit no-assignment result for an empty list', () {
      expect(AssignedHotelResult.fromHotels(const []), isA<NoAssignedHotel>());
    });

    test('returns the hotel when there is exactly one assignment', () {
      const hotel = HotelModel(id: 'hotel-1', name: 'Hotel One');

      final result = AssignedHotelResult.fromHotels([hotel]);

      expect(result, isA<SingleAssignedHotel>());
      expect((result as SingleAssignedHotel).hotel, same(hotel));
    });

    test('preserves all hotels in an explicit multiple-assignment result', () {
      const hotels = [
        HotelModel(id: 'hotel-1', name: 'Hotel One'),
        HotelModel(id: 'hotel-2', name: 'Hotel Two'),
      ];

      final result = AssignedHotelResult.fromHotels(hotels);

      expect(result, isA<MultipleAssignedHotels>());
      expect((result as MultipleAssignedHotels).hotels, hotels);
    });
  });

  test('RoomModel parses database values and orders embedded images', () {
    final room = RoomModel.fromJson({
      'id': 'room-1',
      'hotel_id': 'hotel-1',
      'room_name': 'Deluxe',
      'category': 'Suite',
      'quantity': 2,
      'capacity': 3,
      'price_with_ac': 120.5,
      'price_without_ac': null,
      'duration_hours': 12,
      'status': 'published',
      'description': null,
      'amenities': ['Wi-Fi', 'TV'],
      'is_ac': true,
      'price_per_night': 2500,
      'extra_guest_price': 500,
      'created_at': null,
      'updated_at': null,
      'room_images': [
        {
          'id': 'image-2',
          'room_id': 'room-1',
          'storage_path': 'rooms/image-2.jpg',
          'alt_text': null,
          'display_order': 2,
        },
        {
          'id': 'image-1',
          'room_id': 'room-1',
          'storage_path': 'rooms/image-1.jpg',
          'alt_text': 'Room',
          'display_order': 1,
        },
      ],
    });

    expect(room.priceWithAc, 120.5);
    expect(room.pricePerNight, 2500);
    expect(room.amenities, ['Wi-Fi', 'TV']);
    expect(room.roomImages.map((image) => image.id), ['image-1', 'image-2']);
  });
}
