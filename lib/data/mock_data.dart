enum ReservationStatus { pending, confirmed, cancelled, completed }

enum RoomStatus { available, reserved, occupied, maintenance }

class HotelReservation {
  HotelReservation({
    required this.id,
    required this.guestName,
    required this.phone,
    required this.email,
    required this.hotelName,
    required this.roomType,
    required this.roomNumbers,
    required this.guestCount,
    required this.checkIn,
    required this.checkOut,
    required this.totalPrice,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.status,
  });

  final String id;
  final String guestName;
  final String phone;
  final String email;
  final String hotelName;
  final String roomType;
  final List<String> roomNumbers;
  final int guestCount;
  final DateTime checkIn;
  final DateTime checkOut;
  final double totalPrice;
  final String paymentMethod;
  final String paymentStatus;
  ReservationStatus status;

  int get roomCount => roomNumbers.length;
  int get nights => checkOut.difference(checkIn).inDays;
}

class HotelRoom {
  const HotelRoom({
    required this.number,
    required this.category,
    required this.hasAc,
    required this.capacity,
    required this.pricePerNight,
    required this.status,
    this.currentGuest,
  });

  final String number;
  final String category;
  final bool hasAc;
  final int capacity;
  final double pricePerNight;
  final RoomStatus status;
  final String? currentGuest;
}

DateTime _dateAt(DateTime date, int dayOffset) =>
    DateTime(date.year, date.month, date.day + dayOffset);

List<HotelReservation> createMockReservations(DateTime today) => [
  HotelReservation(
    id: 'RSV-20481',
    guestName: 'Aarav Mehta',
    phone: '+91 98765 43210',
    email: 'aarav.mehta@example.com',
    hotelName: 'The Grand Crest',
    roomType: 'Deluxe King',
    roomNumbers: const ['204'],
    guestCount: 2,
    checkIn: _dateAt(today, 0),
    checkOut: _dateAt(today, 2),
    totalPrice: 12400,
    paymentMethod: 'UPI',
    paymentStatus: 'Paid',
    status: ReservationStatus.confirmed,
  ),
  HotelReservation(
    id: 'RSV-20482',
    guestName: 'Isha Kapoor',
    phone: '+91 98111 22334',
    email: 'isha.kapoor@example.com',
    hotelName: 'The Grand Crest',
    roomType: 'Executive Suite',
    roomNumbers: const ['301'],
    guestCount: 2,
    checkIn: _dateAt(today, 1),
    checkOut: _dateAt(today, 4),
    totalPrice: 28800,
    paymentMethod: 'Credit card',
    paymentStatus: 'Deposit paid',
    status: ReservationStatus.pending,
  ),
  HotelReservation(
    id: 'RSV-20483',
    guestName: 'Kabir Nair',
    phone: '+91 98900 12345',
    email: 'kabir.nair@example.com',
    hotelName: 'The Grand Crest',
    roomType: 'Garden Twin',
    roomNumbers: const ['112', '113'],
    guestCount: 4,
    checkIn: _dateAt(today, 2),
    checkOut: _dateAt(today, 5),
    totalPrice: 21600,
    paymentMethod: 'Pay at hotel',
    paymentStatus: 'Unpaid',
    status: ReservationStatus.confirmed,
  ),
  HotelReservation(
    id: 'RSV-20484',
    guestName: 'Mira Shah',
    phone: '+91 98220 55667',
    email: 'mira.shah@example.com',
    hotelName: 'The Grand Crest',
    roomType: 'Deluxe King',
    roomNumbers: const ['206'],
    guestCount: 1,
    checkIn: _dateAt(today, 3),
    checkOut: _dateAt(today, 5),
    totalPrice: 9800,
    paymentMethod: 'UPI',
    paymentStatus: 'Unpaid',
    status: ReservationStatus.pending,
  ),
  HotelReservation(
    id: 'RSV-20485',
    guestName: 'Rohan Desai',
    phone: '+91 97654 00012',
    email: 'rohan.desai@example.com',
    hotelName: 'The Grand Crest',
    roomType: 'Garden Twin',
    roomNumbers: const ['115'],
    guestCount: 2,
    checkIn: _dateAt(today, -3),
    checkOut: _dateAt(today, -1),
    totalPrice: 14400,
    paymentMethod: 'Debit card',
    paymentStatus: 'Paid',
    status: ReservationStatus.completed,
  ),
  HotelReservation(
    id: 'RSV-20486',
    guestName: 'Ananya Rao',
    phone: '+91 99001 77889',
    email: 'ananya.rao@example.com',
    hotelName: 'The Grand Crest',
    roomType: 'Deluxe King',
    roomNumbers: const ['301'],
    guestCount: 2,
    checkIn: _dateAt(today, 4),
    checkOut: _dateAt(today, 6),
    totalPrice: 11200,
    paymentMethod: 'Credit card',
    paymentStatus: 'Refunded',
    status: ReservationStatus.cancelled,
  ),
  HotelReservation(
    id: 'RSV-20487',
    guestName: 'Neelam Foods Retreat',
    phone: '+91 98888 21000',
    email: 'events@neelam.example',
    hotelName: 'The Grand Crest',
    roomType: 'Private group booking',
    roomNumbers: const ['101', '102', '204', '301', '305'],
    guestCount: 8,
    checkIn: _dateAt(today, 4),
    checkOut: _dateAt(today, 6),
    totalPrice: 48000,
    paymentMethod: 'Bank transfer',
    paymentStatus: 'Deposit paid',
    status: ReservationStatus.confirmed,
  ),
];

const mockHotelRooms = <HotelRoom>[
  HotelRoom(
    number: '101',
    category: 'Garden Queen',
    hasAc: true,
    capacity: 2,
    pricePerNight: 6200,
    status: RoomStatus.available,
  ),
  HotelRoom(
    number: '102',
    category: 'Garden Queen',
    hasAc: false,
    capacity: 2,
    pricePerNight: 5400,
    status: RoomStatus.maintenance,
  ),
  HotelRoom(
    number: '112',
    category: 'Garden Twin',
    hasAc: true,
    capacity: 2,
    pricePerNight: 7200,
    status: RoomStatus.reserved,
    currentGuest: 'Kabir Nair',
  ),
  HotelRoom(
    number: '113',
    category: 'Garden Twin',
    hasAc: true,
    capacity: 2,
    pricePerNight: 7200,
    status: RoomStatus.reserved,
    currentGuest: 'Kabir Nair',
  ),
  HotelRoom(
    number: '204',
    category: 'Deluxe King',
    hasAc: true,
    capacity: 2,
    pricePerNight: 6200,
    status: RoomStatus.occupied,
    currentGuest: 'Aarav Mehta',
  ),
  HotelRoom(
    number: '206',
    category: 'Deluxe King',
    hasAc: true,
    capacity: 2,
    pricePerNight: 4900,
    status: RoomStatus.reserved,
    currentGuest: 'Mira Shah',
  ),
  HotelRoom(
    number: '301',
    category: 'Executive Suite',
    hasAc: true,
    capacity: 3,
    pricePerNight: 9600,
    status: RoomStatus.reserved,
    currentGuest: 'Isha Kapoor',
  ),
  HotelRoom(
    number: '305',
    category: 'Executive Suite',
    hasAc: true,
    capacity: 3,
    pricePerNight: 9600,
    status: RoomStatus.available,
  ),
];

bool sameDate(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

bool reservationCoversDate(HotelReservation reservation, DateTime date) =>
    reservation.status != ReservationStatus.cancelled &&
    reservation.status != ReservationStatus.completed &&
    !date.isBefore(reservation.checkIn) &&
    date.isBefore(reservation.checkOut);

String formatDate(DateTime date, {bool includeYear = false}) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${date.day} ${months[date.month - 1]}${includeYear ? ' ${date.year}' : ''}';
}

String formatCurrency(double amount) {
  final rounded = amount.round().toString();
  final grouped = rounded.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (match) => ',',
  );
  return '₹$grouped';
}
