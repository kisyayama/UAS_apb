class Reservation {
  final String id;
  final String restaurantId;
  final String restaurantName;
  final String restaurantImage;
  final DateTime date;
  final String time;
  final int guestCount;
  final String customerName;
  final String customerPhone;
  final String? note;
  String status; // 'Menunggu Konfirmasi', 'Dikonfirmasi', 'Dibatalkan'

  Reservation({
    required this.id,
    required this.restaurantId,
    required this.restaurantName,
    required this.restaurantImage,
    required this.date,
    required this.time,
    required this.guestCount,
    required this.customerName,
    required this.customerPhone,
    this.note,
    this.status = 'Menunggu Konfirmasi',
  });
}
