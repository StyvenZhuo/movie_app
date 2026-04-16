class Movie {
  final int id;
  final String title;
  final String overview;
  final String posterPath;
  final double voteAverage;
  final String releaseDate;
  final String originalLanguage;

  Movie({
    required this.id,
    required this.title,
    required this.overview,
    required this.posterPath,
    required this.voteAverage,
    required this.releaseDate,
    required this.originalLanguage,
  });

  factory Movie.fromJson(Map<String, dynamic> json) => Movie(
    id: json['id'],
    title: json['title'],
    overview: json['overview'] ?? '',
    posterPath: json['poster_path'] ?? '',
    voteAverage: (json['vote_average'] ?? 0).toDouble(),
    releaseDate: json['release_date'] ?? '',
    originalLanguage: json['original_language'] ?? 'en',
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'overview': overview,
    'poster_path': posterPath,
    'vote_average': voteAverage,
    'release_date': releaseDate,
    'original_language': originalLanguage,
  };
}
