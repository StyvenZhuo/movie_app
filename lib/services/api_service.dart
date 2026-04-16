import 'package:dio/dio.dart';

import '../models/movie.dart';

class ApiService {
  ApiService()
    : _dio = Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 8),
          receiveTimeout: const Duration(seconds: 12),
          sendTimeout: const Duration(seconds: 8),
        ),
      );

  final Dio _dio;
  static const String _baseUrl = 'https://api.themoviedb.org/3';
  static const String _apiKey = 'e8d08a925eb3b32f6192fe4241e167e1';

  Future<List<Movie>> fetchPopularMovies() async {
    try {
      final response = await _dio.get(
        '$_baseUrl/movie/popular',
        queryParameters: {'api_key': _apiKey, 'language': 'en-US', 'page': 1},
      );

      final results = response.data['results'];
      if (results is! List) {
        throw const ApiFailure(
          'Data film tidak valid. Coba lagi beberapa saat lagi.',
        );
      }

      return results.map((e) => Movie.fromJson(e)).toList();
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError) {
        throw const ApiFailure(
          'Koneksi internet sedang bermasalah. Menampilkan data terakhir jika tersedia.',
        );
      }

      throw const ApiFailure(
        'Layanan film sedang sibuk. Mohon coba lagi sebentar.',
      );
    } catch (_) {
      throw const ApiFailure(
        'Terjadi kendala saat memuat film. Silakan coba lagi.',
      );
    }
  }
}

class ApiFailure implements Exception {
  const ApiFailure(this.message);

  final String message;

  @override
  String toString() => message;
}
