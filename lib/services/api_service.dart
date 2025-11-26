import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/category.dart';
import '../models/meal_summary.dart';
import '../models/meal_detail.dart';

class ApiService {
  static const String base = 'https://www.themealdb.com/api/json/v1/1';

  Future<List<Category>> fetchCategories() async {
    final res = await http.get(Uri.parse('$base/categories.php'));
    if (res.statusCode == 200) {
      final jsonData = json.decode(res.body) as Map<String, dynamic>;
      final list = jsonData['categories'] as List<dynamic>;
      return list.map((e) => Category.fromJson(e as Map<String, dynamic>)).toList();
    }
    throw Exception('Failed to load categories');
  }

  Future<List<MealSummary>> fetchMealsByCategory(String category) async {
    final res = await http.get(Uri.parse('$base/filter.php?c=$category'));
    if (res.statusCode == 200) {
      final jsonData = json.decode(res.body) as Map<String, dynamic>;
      final list = (jsonData['meals'] ?? []) as List<dynamic>;
      return list.map((e) => MealSummary.fromJson(e as Map<String, dynamic>)).toList();
    }
    throw Exception('Failed to load meals for category $category');
  }

  Future<List<MealSummary>> searchMeals(String query) async {
    final res = await http.get(Uri.parse('$base/search.php?s=$query'));
    if (res.statusCode == 200) {
      final jsonData = json.decode(res.body) as Map<String, dynamic>;
      final list = (jsonData['meals'] ?? []) as List<dynamic>;
      return list.map((e) => MealSummary.fromJson(e as Map<String, dynamic>)).toList();
    }
    throw Exception('Failed to search meals');
  }

  Future<MealDetail> lookupMealById(String id) async {
    final res = await http.get(Uri.parse('$base/lookup.php?i=$id'));
    if (res.statusCode == 200) {
      final jsonData = json.decode(res.body) as Map<String, dynamic>;
      final list = (jsonData['meals'] ?? []) as List<dynamic>;
      if (list.isNotEmpty) return MealDetail.fromJson(list.first as Map<String, dynamic>);
      throw Exception('Meal not found');
    }
    throw Exception('Failed to load meal detail');
  }

  Future<MealDetail> fetchRandomMeal() async {
    final res = await http.get(Uri.parse('$base/random.php'));
    if (res.statusCode == 200) {
      final jsonData = json.decode(res.body) as Map<String, dynamic>;
      final list = jsonData['meals'] as List<dynamic>;
      return MealDetail.fromJson(list.first as Map<String, dynamic>);
    }
    throw Exception('Failed to load random meal');
  }
}
