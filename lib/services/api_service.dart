import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/meal.dart';

class MealApiService {
  static const String _baseUrl = 'https://www.themealdb.com/api/json/v1/1';

  static Future<List<Meal>> getMealsByCategory(String category) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/filter.php?c=$category'),
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final meals = data['meals'] as List?;
        if (meals == null) return [];
        return meals.map((m) => Meal.fromJson(m)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  static Future<List<Meal>> getMealsByFirstLetter(String letter) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/search.php?f=$letter'),
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final meals = data['meals'] as List?;
        if (meals == null) return [];
        return meals.map((m) => Meal.fromJson(m)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  static Future<List<Meal>> searchMeals(String query) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/search.php?s=$query'),
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final meals = data['meals'] as List?;
        if (meals == null) return [];
        return meals.map((m) => Meal.fromJson(m)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  static Future<Meal?> getMealById(String id) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/lookup.php?i=$id'),
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final meals = data['meals'] as List?;
        if (meals == null || meals.isEmpty) return null;
        return Meal.fromJson(meals[0]);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  static Future<List<String>> getCategories() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/categories.php'),
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final categories = data['categories'] as List?;
        if (categories == null) return [];
        return categories.map((c) => c['strCategory'].toString()).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }
}
