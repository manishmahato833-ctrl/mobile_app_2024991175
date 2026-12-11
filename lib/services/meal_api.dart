import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/meal.dart';

class MealApi {
  static const base = 'https://www.themealdb.com/api/json/v1/1';

  Future<List<Map<String, dynamic>>> categories() async {
    final response = await http.get(Uri.parse(base + '/categories.php'));
    _check(response);
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return (data['categories'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
  }

  Future<List<Meal>> byCategory(String category) async {
    final uri = Uri.parse(base + '/filter.php').replace(queryParameters: {'c': category});
    final response = await http.get(uri);
    _check(response);
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return (data['meals'] as List<dynamic>? ?? [])
        .map((item) => Meal.fromJson(item as Map<String, dynamic>)).toList();
  }

  Future<List<Meal>> search(String query) async {
    final uri = Uri.parse(base + '/search.php').replace(queryParameters: {'s': query});
    final response = await http.get(uri);
    _check(response);
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return (data['meals'] as List<dynamic>? ?? [])
        .map((item) => Meal.fromJson(item as Map<String, dynamic>)).toList();
  }

  Future<Meal?> details(String id) async {
    final uri = Uri.parse(base + '/lookup.php').replace(queryParameters: {'i': id});
    final response = await http.get(uri);
    _check(response);
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final meals = data['meals'] as List<dynamic>?;
    if (meals == null || meals.isEmpty) return null;
    return Meal.fromJson(meals.first as Map<String, dynamic>);
  }

  Future<Meal?> random() async {
    final response = await http.get(Uri.parse(base + '/random.php'));
    _check(response);
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final meals = data['meals'] as List<dynamic>?;
    if (meals == null || meals.isEmpty) return null;
    return Meal.fromJson(meals.first as Map<String, dynamic>);
  }

  void _check(http.Response response) {
    if (response.statusCode != 200) {
      throw Exception('Could not load recipes. Check your internet connection.');
    }
  }
}
