import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/movie.dart';
import '../providers/movie_provider.dart';
import '../services/api_service.dart';
import '../widget/app_state_view.dart';
import '../widget/movie_card.dart';
import '../widget/shimmer_loader.dart';

enum MovieFilter { all, topRated, latest }

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  MovieFilter _activeFilter = MovieFilter.all;
  Future<List<Movie>>? _searchFuture;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _searchFuture = null;
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<List<Movie>> _searchAndFilterMovies(List<Movie> movies) async {
    await Future<void>.delayed(const Duration(milliseconds: 220));

    final query = _searchController.text.trim().toLowerCase();
    final now = DateTime.now();

    return movies.where((movie) {
      final matchesQuery =
          query.isEmpty || movie.title.toLowerCase().contains(query);

      final matchesFilter = switch (_activeFilter) {
        MovieFilter.all => true,
        MovieFilter.topRated => movie.voteAverage >= 7.5,
        MovieFilter.latest =>
          movie.releaseDate.isNotEmpty &&
              _safeYear(movie.releaseDate) >= now.year - 1,
      };

      return matchesQuery && matchesFilter;
    }).toList();
  }

  int _safeYear(String rawDate) {
    final parsed = DateTime.tryParse(rawDate);
    return parsed?.year ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    final movieAsync = ref.watch(movieProvider);
    final theme = Theme.of(context);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFEFF4F8), Color(0xFFF9F4E9)],
          ),
        ),
        child: SafeArea(
          child: RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(movieProvider);
              await ref.read(movieProvider.future);
            },
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'CineScope',
                          style: theme.textTheme.displaySmall?.copyWith(
                            color: const Color(0xFF0B3C5D),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Discover trending movies with clean architecture and offline-ready data.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: const Color(0xFF4C5965),
                          ),
                        ),
                        const SizedBox(height: 16),
                        _SearchField(controller: _searchController),
                        const SizedBox(height: 12),
                        _FilterRow(
                          activeFilter: _activeFilter,
                          onChanged: (filter) {
                            setState(() {
                              _activeFilter = filter;
                              _searchFuture = null;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                movieAsync.when(
                  loading: () => const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: ShimmerLoader(scrollable: false),
                    ),
                  ),
                  error: (error, _) {
                    final message = error is ApiFailure
                        ? error.message
                        : 'Ups, ada kendala saat membuka data film.';

                    return SliverFillRemaining(
                      hasScrollBody: false,
                      child: AppStateView(
                        icon: Icons.wifi_tethering_error_rounded,
                        title: 'Tidak Bisa Memuat Film',
                        message: message,
                        actionLabel: 'Coba Lagi',
                        onPressed: () => ref.invalidate(movieProvider),
                      ),
                    );
                  },
                  data: (feed) {
                    final future = _searchFuture ??= _searchAndFilterMovies(
                      feed.movies,
                    );

                    return SliverToBoxAdapter(
                      child: FutureBuilder<List<Movie>>(
                        future: future,
                        builder: (context, snapshot) {
                          if (!snapshot.hasData) {
                            return const SizedBox(
                              height: 300,
                              child: ShimmerLoader(scrollable: false),
                            );
                          }

                          final movies = snapshot.data!;
                          if (movies.isEmpty) {
                            return const Padding(
                              padding: EdgeInsets.only(top: 24),
                              child: AppStateView(
                                icon: Icons.search_off_rounded,
                                title: 'Film Tidak Ditemukan',
                                message:
                                    'Coba kata kunci lain atau ubah filter Anda.',
                              ),
                            );
                          }

                          return Padding(
                            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                            child: Column(
                              children: [
                                if (feed.isFromCache)
                                  Container(
                                    width: double.infinity,
                                    margin: const EdgeInsets.only(bottom: 12),
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFFF4D9),
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: const Color(0xFFF4CD7C),
                                      ),
                                    ),
                                    child: Text(
                                      feed.note ??
                                          'Mode offline aktif. Menampilkan data terakhir.',
                                      style: theme.textTheme.bodyMedium
                                          ?.copyWith(
                                            color: const Color(0xFF6A4C08),
                                            fontWeight: FontWeight.w500,
                                          ),
                                    ),
                                  ),
                                ...movies.map(
                                  (movie) => Padding(
                                    padding: const EdgeInsets.only(bottom: 14),
                                    child: MovieCard(movie: movie),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        hintText: 'Search movie title...',
        prefixIcon: const Icon(Icons.search_rounded),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

class _FilterRow extends StatelessWidget {
  const _FilterRow({required this.activeFilter, required this.onChanged});

  final MovieFilter activeFilter;
  final ValueChanged<MovieFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      children: [
        ChoiceChip(
          label: const Text('All'),
          selected: activeFilter == MovieFilter.all,
          onSelected: (_) => onChanged(MovieFilter.all),
        ),
        ChoiceChip(
          label: const Text('Top Rated'),
          selected: activeFilter == MovieFilter.topRated,
          onSelected: (_) => onChanged(MovieFilter.topRated),
        ),
        ChoiceChip(
          label: const Text('Latest'),
          selected: activeFilter == MovieFilter.latest,
          onSelected: (_) => onChanged(MovieFilter.latest),
        ),
      ],
    );
  }
}
