# Build by

Styven - 2331165 - 6PSIB
Tugas Lab Pengembangan Mobile

# CineScope

CineScope is a Flutter-based movie discovery application that fetches real-time data from TMDB (The Movie Database) API. The app is built with a clean, modular architecture using Riverpod as state management to satisfy academic deliverables and practical production standards.

## Key Features

- Data-driven architecture with clear separation: model, service, provider, and view.
- Real-time movie fetch from TMDB Popular Movies endpoint.
- Offline readiness with local caching via SharedPreferences.
- Search and filter feature with asynchronous logic using async/await + FutureBuilder.
- Creative loading state using shimmer skeleton cards.
- Friendly error UI with retry action (no raw technical exception shown to user).
- Reusable widgets for consistency and clean code.

## Folder Structure

```text
lib/
	main.dart                 # App root, ProviderScope, theme
	models/
		movie.dart              # Movie entity + JSON serialization
	services/
		api_service.dart        # API integration and error mapping
		cache_service.dart      # Local cache read/write
	providers/
		movie_provider.dart     # Async state orchestration (network + cache fallback)
	views/
		home_screen.dart        # Main UI, search/filter, FutureBuilder flow
	widget/
		app_state_view.dart     # Reusable empty/error state UI
		movie_card.dart         # Reusable movie item card
		shimmer_loader.dart     # Reusable shimmer loading widget
```

## Why Riverpod?

Riverpod was chosen because:

- It cleanly separates business logic from UI.
- It provides predictable and testable state handling.
- Dependency injection and refresh/invalidate patterns are simple and scalable.
- It keeps asynchronous code maintainable when adding more features later.

## Offline Readiness Strategy

1. App fetches fresh data from TMDB through `ApiService`.
2. On successful fetch, response is saved to local cache via `CacheService`.
3. If fetch fails (network/API issue), provider reads cached movies automatically.
4. If no cache exists, app shows a friendly fallback state with retry button.

This approach ensures users still see the last successful data when internet is disconnected.

## Error Handling Approach

- Technical errors are mapped into user-friendly messages in `ApiService`.
- UI layer never exposes raw stack traces or HTTP status codes.
- `AppStateView` is used for graceful error and empty states.
- Pull-to-refresh and retry button are provided for recovery.

## Search & Filter (Asynchronous)

- Search input and filter chips are applied using async/await.
- `FutureBuilder` is used to process and render filtered results without freezing the UI.
- Available filters:
  - All
  - Top Rated
  - Latest

## Reusable Widgets

1. `MovieCard` for consistent movie item rendering.
2. `ShimmerLoader` for consistent loading skeleton.
3. `AppStateView` for consistent empty/error state presentation.
