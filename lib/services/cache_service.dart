import '../models/movie.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class CacheService {
  static const _key = 'cached_movies';

  Future<void> saveMovies(List<Movie> movies) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(movies.map((m) => m.toJson()).toList());
    await prefs.setString(_key, encoded);
  }

  Future<List<Movie>?> loadMovies() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_key);
    if (data == null) return null;
    return (jsonDecode(data) as List).map((e) => Movie.fromJson(e)).toList();
  }
}
