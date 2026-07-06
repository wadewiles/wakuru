class Movie {
  final int id;
  final String title;
  final String posterPath;
  final String backdropPath;
  final String overview;
  final String releaseDate;
  final double? voteAverage;
  final List<int>? genreIds;
  final String? runtime;      // NEW – movie duration
  final String? tagline;      // NEW – catchy phrase
  final List<String>? genres; // NEW – genre names (not just IDs)

  Movie({
    required this.id,
    required this.title,
    required this.posterPath,
    required this.backdropPath,
    required this.overview,
    required this.releaseDate,
    this.voteAverage,
    this.genreIds,
    this.runtime,
    this.tagline,
    this.genres,
  });

  factory Movie.fromJson(Map<String, dynamic> json) {
    return Movie(
      id: json['id'],
      title: json['title'] ?? 'No Title',
      posterPath: json['poster_path'] ?? '',
      backdropPath: json['backdrop_path'] ?? '',
      overview: json['overview'] ?? '',
      releaseDate: json['release_date'] ?? '',
      voteAverage: (json['vote_average'] as num?)?.toDouble(),
      genreIds: (json['genre_ids'] as List?)?.map((e) => e as int).toList(),
      runtime: json['runtime'] != null ? '${json['runtime']} min' : null,
      tagline: json['tagline'],
      genres: (json['genres'] as List?)?.map((g) => g['name'] as String).toList(),
    );
  }

  // Factory for search results (which have fewer fields)
  factory Movie.fromSearchJson(Map<String, dynamic> json) {
    return Movie(
      id: json['id'],
      title: json['title'] ?? 'No Title',
      posterPath: json['poster_path'] ?? '',
      backdropPath: json['backdrop_path'] ?? '',
      overview: json['overview'] ?? '',
      releaseDate: json['release_date'] ?? '',
      voteAverage: (json['vote_average'] as num?)?.toDouble(),
      genreIds: (json['genre_ids'] as List?)?.map((e) => e as int).toList(),
    );
  }
}