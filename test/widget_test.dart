import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:movie_app/main.dart';
import 'package:movie_app/models/movie.dart';
import 'package:movie_app/providers/movie_provider.dart';

void main() {
  testWidgets('CineScope renders base UI', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          movieProvider.overrideWith(
            (ref) async => MovieFeed(
              movies: [
                Movie(
                  id: 1,
                  title: 'Sample Movie',
                  overview: 'Sample overview',
                  posterPath: '',
                  voteAverage: 8.2,
                  releaseDate: '2025-01-10',
                  originalLanguage: 'en',
                ),
              ],
              isFromCache: false,
            ),
          ),
        ],
        child: const CineScopeApp(),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('CineScope'), findsOneWidget);
    expect(find.text('Search movie title...'), findsOneWidget);
  });
}
