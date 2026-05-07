import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/meal.dart';

class FavoriteService {
  static const String _boxName = 'favorites';

  static Box<Meal> get _box => Hive.box<Meal>(_boxName);

  static Future<void> init() async {
    await Hive.openBox<Meal>(_boxName);
  }

  static void addFavorite(Meal meal) {
    _box.put(meal.idMeal, meal);
  }

  static void removeFavorite(String mealId) {
    _box.delete(mealId);
  }

  static bool isFavorite(String mealId) {
    return _box.containsKey(mealId);
  }

  static List<Meal> getFavorites() {
    return _box.values.toList();
  }

  static ValueListenable<Box<Meal>> get listenable => _box.listenable();
}
