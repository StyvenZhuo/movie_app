import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/movie.dart';
import '../services/api_service.dart';
import '../services/cache_service.dart';

class MovieFeed {
  const MovieFeed({required this.movies, required this.isFromCache, this.note});

  final List<Movie> movies;
  final bool isFromCache;
  final String? note;
}

final movieProvider = FutureProvider<MovieFeed>((ref) async {
  final api = ApiService();
  final cache = CacheService();

  try {
    final movies = await api.fetchPopularMovies();
    await cache.saveMovies(movies);
    return MovieFeed(movies: movies, isFromCache: false);
  } on ApiFailure catch (e) {
    final cached = await cache.loadMovies();
    if (cached != null && cached.isNotEmpty) {
      return MovieFeed(
        movies: cached,
        isFromCache: true,
        note: 'Anda sedang offline. Menampilkan data terakhir yang tersimpan.',
      );
    }

    throw ApiFailure(e.message);
  } catch (_) {
    final cached = await cache.loadMovies();
    if (cached != null && cached.isNotEmpty) {
      return MovieFeed(
        movies: cached,
        isFromCache: true,
        note:
            'Mode offline aktif. Menampilkan data terakhir dari penyimpanan lokal.',
      );
    }

    throw const ApiFailure(
      'Tidak ada koneksi dan belum ada data tersimpan. Sambungkan internet lalu coba lagi.',
    );
  }
});
