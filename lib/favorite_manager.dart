import 'package:flutter/material.dart';

// Đây là một lớp giả lập Tour để dễ quản lý
class Tour {
  final String id;
  final String title;
  final String imagePath;
  final String price;

  Tour({required this.id, required this.title, required this.imagePath, required this.price});
}

class FavoriteManager extends ChangeNotifier {
  final List<Tour> _favoriteTours = [];

  List<Tour> get favoriteTours => _favoriteTours;

  bool isFavorite(Tour tour) {
    return _favoriteTours.any((t) => t.id == tour.id);
  }

  void toggleFavorite(Tour tour) {
    if (isFavorite(tour)) {
      _favoriteTours.removeWhere((t) => t.id == tour.id);
    } else {
      _favoriteTours.add(tour);
    }
    notifyListeners();
  }
}

// Global instance để dễ dàng truy cập từ mọi nơi
final favoriteManager = FavoriteManager();