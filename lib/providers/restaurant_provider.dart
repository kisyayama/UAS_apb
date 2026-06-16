import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import '../models/restaurant.dart';

enum SortOption { rating, nearest, name }

class RestaurantProvider extends ChangeNotifier {
  List<Restaurant> _restaurants = [];
  bool _isLoading = true;

  // Filter & search state
  String _searchQuery = '';
  String _selectedCategory = 'Semua';
  String _selectedCity = 'Semua';
  SortOption _sortOption = SortOption.rating;
  bool _onlyOpenNow = false;

  // Lokasi user
  double? _userLat;
  double? _userLng;
  String _locationStatus = 'Lokasi belum diaktifkan';

  List<Restaurant> get restaurants => _restaurants;
  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;
  String get selectedCity => _selectedCity;
  SortOption get sortOption => _sortOption;
  bool get onlyOpenNow => _onlyOpenNow;
  bool get hasLocation => _userLat != null && _userLng != null;
  String get locationStatus => _locationStatus;

  List<String> get categories {
    final set = <String>{'Semua'};
    for (final r in _restaurants) {
      set.add(r.category);
    }
    return set.toList();
  }

  List<String> get cities {
    final set = <String>{'Semua'};
    for (final r in _restaurants) {
      set.add(r.city);
    }
    return set.toList();
  }

  Future<void> loadRestaurants() async {
    _isLoading = true;
    notifyListeners();
    try {
      final jsonStr =
          await rootBundle.loadString('assets/data/restaurants.json');
      final List<dynamic> data = json.decode(jsonStr);
      _restaurants = data
          .map((e) => Restaurant.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      _restaurants = [];
    }
    _isLoading = false;
    notifyListeners();
  }

  /// Minta izin lokasi & ambil posisi user saat ini
  Future<void> getCurrentLocation() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        _locationStatus = 'Izin lokasi ditolak';
        notifyListeners();
        return;
      }

      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _locationStatus = 'Layanan lokasi tidak aktif';
        notifyListeners();
        return;
      }

      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
      );
      _userLat = pos.latitude;
      _userLng = pos.longitude;
      _locationStatus = 'Lokasi aktif';

      for (final r in _restaurants) {
        r.distanceKm = r.distanceFrom(_userLat!, _userLng!);
      }
    } catch (e) {
      _locationStatus = 'Gagal mendapatkan lokasi';
    }
    notifyListeners();
  }

  /// Set lokasi manual (fallback jika GPS tidak tersedia, default Jakarta)
  void setManualLocation(double lat, double lng, String label) {
    _userLat = lat;
    _userLng = lng;
    _locationStatus = label;
    for (final r in _restaurants) {
      r.distanceKm = r.distanceFrom(_userLat!, _userLng!);
    }
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setCity(String city) {
    _selectedCity = city;
    notifyListeners();
  }

  void setSortOption(SortOption option) {
    _sortOption = option;
    notifyListeners();
  }

  void toggleOpenNowFilter(bool value) {
    _onlyOpenNow = value;
    notifyListeners();
  }

  void toggleFavorite(String id) {
    final r = _restaurants.firstWhere((e) => e.id == id);
    r.isFavorite = !r.isFavorite;
    notifyListeners();
  }

  List<Restaurant> get favorites =>
      _restaurants.where((r) => r.isFavorite).toList();

  List<Restaurant> get popularRestaurants =>
      _restaurants.where((r) => r.isPopular).toList();

  /// Daftar restoran setelah difilter & disortir
  List<Restaurant> get filteredRestaurants {
    var list = _restaurants.where((r) {
      final matchSearch = _searchQuery.isEmpty ||
          r.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          r.category.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          r.city.toLowerCase().contains(_searchQuery.toLowerCase());

      final matchCategory =
          _selectedCategory == 'Semua' || r.category == _selectedCategory;

      final matchCity = _selectedCity == 'Semua' || r.city == _selectedCity;

      final matchOpen = !_onlyOpenNow || r.isOpenNow();

      return matchSearch && matchCategory && matchCity && matchOpen;
    }).toList();

    switch (_sortOption) {
      case SortOption.rating:
        list.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case SortOption.nearest:
        if (hasLocation) {
          list.sort((a, b) =>
              (a.distanceKm ?? double.infinity)
                  .compareTo(b.distanceKm ?? double.infinity));
        } else {
          list.sort((a, b) => b.rating.compareTo(a.rating));
        }
        break;
      case SortOption.name:
        list.sort((a, b) => a.name.compareTo(b.name));
        break;
    }

    return list;
  }

  Restaurant? getById(String id) {
    try {
      return _restaurants.firstWhere((r) => r.id == id);
    } catch (e) {
      return null;
    }
  }
}
