import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/reservation.dart';
import '../models/restaurant.dart';

class ReservationProvider extends ChangeNotifier {
  final List<Reservation> _reservations = [];
  
  // Pastikan URL ini sama dengan yang ada di UserProvider
  final String baseUrl = "http://localhost/foodiego_api";

  List<Reservation> get reservations => List.unmodifiable(_reservations.reversed);

  Future<Map<String, dynamic>> addReservation({
    required Restaurant restaurant,
    required DateTime date,
    required String time,
    required int guestCount,
    required String customerName,
    required String customerPhone,
    required String userId, // Tambahkan userId untuk pengirimannya
    String? note,
  }) async {
    try {
      // 1. Kirim data ke PHP API
       final response = await http.post(
    Uri.parse("$baseUrl/reservasi.php"),
    body: {
    "user_id": userId,
   "restaurant_id": restaurant.id, // Sesuaikan dengan yang ditangkap PHP
    "date": "${date.year}-${date.month}-${date.day}",
    "time": time,
    "guest_count": guestCount.toString(),
    "customer_name": customerName,
     "customer_phone": customerPhone,
  },
);
      final data = json.decode(response.body);

      // 2. Jika sukses di database, baru tambahkan ke list lokal
      if (data['status'] == 'success') {
        final reservation = Reservation(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          restaurantId: restaurant.id,
          restaurantName: restaurant.name,
          restaurantImage: restaurant.image,
          date: date,
          time: time,
          guestCount: guestCount,
          customerName: customerName,
          customerPhone: customerPhone,
          note: note,
        );
        _reservations.add(reservation);
        notifyListeners();
        return {"success": true};
      } else {
        return {"success": false, "message": data['message']};
      }
    } catch (e) {
      return {"success": false, "message": "Gagal terhubung ke server"};
    }
  }

  void cancelReservation(String id) {
    final r = _reservations.firstWhere((e) => e.id == id);
    r.status = 'Dibatalkan';
    notifyListeners();
  }

  void removeReservation(String id) {
    _reservations.removeWhere((e) => e.id == id);
    notifyListeners();
  }
}