import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class UserProvider with ChangeNotifier {
  Map<String, dynamic>? _currentUser;
  bool _isLoading = false;

  Map<String, dynamic>? get currentUser => _currentUser;
  bool get isLoading => _isLoading;

  String get displayName {
    final rawName = _currentUser?['name'] ?? _currentUser?['nama'] ?? '';
    final name = rawName.toString().trim();
    return name.isNotEmpty ? name : 'Guest';
  }

  String get displayInitial {
    final name = displayName;
    return name.isNotEmpty ? name[0].toLowerCase() : 'g';
  }

  bool get isGuest => _currentUser == null || displayName == 'Guest';

  String get name => displayName;
  String get email => _currentUser?['email'] ?? '';
  String get phone => _currentUser?['phone'] ?? '';
  String get city => _currentUser?['city'] ?? '';

  // IP 10.0.2.2 khusus emulator Android untuk akses localhost komputer
  // Ubah baris ini:
  final String baseUrl = "http://localhost/foodiego_api";

  // Fungsi Login (Kata async ditaruh SETELAH tanda kurung parameter, bukan di depan Future)
  Future<Map<String, dynamic>> signIn(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await http.post(
        Uri.parse("$baseUrl/login.php"),
        body: {"email": email, "password": password},
      ).timeout(const Duration(seconds: 10)); // Tambah batas waktu tunggu

      final data = json.decode(response.body);
      if (data['status'] == 'success') {
        _currentUser = data['user'];
        _isLoading = false;
        notifyListeners();
        return {"success": true, "message": data['message']};
      } else {
        _isLoading = false;
        notifyListeners();
        return {"success": false, "message": data['message']};
      }
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return {"success": false, "message": "Gagal terhubung ke server backend"};
    }
  }

  // Fungsi Register
  Future<Map<String, dynamic>> signUp(
      String name, String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await http.post(
        Uri.parse("$baseUrl/register.php"),
        body: {"name": name, "email": email, "password": password},
      ).timeout(const Duration(seconds: 10));

      final data = json.decode(response.body);
      _isLoading = false;
      notifyListeners();

      if (data['status'] == 'success') {
        return {"success": true, "message": data['message']};
      } else {
        return {"success": false, "message": data['message']};
      }
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return {"success": false, "message": "Gagal terhubung ke server backend"};
    }
  }

  Future<void> updateProfile({
    required String name,
    required String email,
    required String phone,
    required String city,
  }) async {
    if (_currentUser != null) {
      _currentUser!['name'] = name;
      _currentUser!['email'] = email;
      _currentUser!['phone'] = phone;
      _currentUser!['city'] = city;
      notifyListeners();
    }
  }

  void logout() {
    _currentUser = null;
    notifyListeners();
  }
}
