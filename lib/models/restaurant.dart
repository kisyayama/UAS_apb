import 'dart:math';

class MenuItem {
  final String name;
  final int price;

  MenuItem({required this.name, required this.price});

  factory MenuItem.fromJson(Map<String, dynamic> json) {
    return MenuItem(
      name: json['name'] as String,
      price: json['price'] as int,
    );
  }
}

class Restaurant {
  final String id;
  final String name;
  final String category;
  final String city;
  final String address;
  final double latitude;
  final double longitude;
  final double rating;
  final String priceRange;
  final String image;
  final String description;
  final String openHour;
  final String closeHour;
  final List<String> openDays;
  final List<MenuItem> menu;
  bool isFavorite;
  final bool isPopular;

  // Diisi runtime, jarak dari lokasi user (km)
  double? distanceKm;

  Restaurant({
    required this.id,
    required this.name,
    required this.category,
    required this.city,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.rating,
    required this.priceRange,
    required this.image,
    required this.description,
    required this.openHour,
    required this.closeHour,
    required this.openDays,
    required this.menu,
    this.isFavorite = false,
    this.isPopular = false,
    this.distanceKm,
  });

  factory Restaurant.fromJson(Map<String, dynamic> json) {
    return Restaurant(
      id: json['id'] as String,
      name: json['name'] as String,
      category: json['category'] as String,
      city: json['city'] as String,
      address: json['address'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      rating: (json['rating'] as num).toDouble(),
      priceRange: json['priceRange'] as String,
      image: json['image'] as String,
      description: json['description'] as String,
      openHour: json['openHour'] as String,
      closeHour: json['closeHour'] as String,
      openDays: List<String>.from(json['openDays'] as List),
      menu: (json['menu'] as List)
          .map((m) => MenuItem.fromJson(m as Map<String, dynamic>))
          .toList(),
      isFavorite: json['isFavorite'] as bool? ?? false,
      isPopular: json['isPopular'] as bool? ?? false,
    );
  }

  /// Cek apakah buka pada hari tertentu (nama hari dalam Bahasa Indonesia)
  bool isOpenOnDay(String dayName) {
    return openDays.contains(dayName);
  }

  /// Cek apakah buka sekarang (hari & jam saat ini)
  bool isOpenNow() {
    final now = DateTime.now();
    final dayNames = [
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Minggu'
    ];
    final todayName = dayNames[now.weekday - 1];
    if (!isOpenOnDay(todayName)) return false;

    final openParts = openHour.split(':');
    final closeParts = closeHour.split(':');
    final openMinutes =
        int.parse(openParts[0]) * 60 + int.parse(openParts[1]);
    final closeMinutes =
        int.parse(closeParts[0]) * 60 + int.parse(closeParts[1]);
    final nowMinutes = now.hour * 60 + now.minute;

    if (closeMinutes < openMinutes) {
      // buka melewati tengah malam, misal 16:00 - 01:00
      return nowMinutes >= openMinutes || nowMinutes <= closeMinutes;
    }
    return nowMinutes >= openMinutes && nowMinutes <= closeMinutes;
  }

  /// Hitung jarak (km) dari koordinat user menggunakan formula Haversine
  double distanceFrom(double userLat, double userLng) {
    const earthRadius = 6371.0; // km
    final dLat = _degToRad(latitude - userLat);
    final dLng = _degToRad(longitude - userLng);

    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_degToRad(userLat)) *
            cos(_degToRad(latitude)) *
            sin(dLng / 2) *
            sin(dLng / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return earthRadius * c;
  }

  double _degToRad(double deg) => deg * (pi / 180);
}
