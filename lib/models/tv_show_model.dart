class TvShow {
  final int id;
  final String name;
  final String posterPath;
  final String backdropPath;
  final String overview;
  final String firstAirDate;
  final double? voteAverage;
  final List<int>? genreIds;
  final List<String>? genres;

  TvShow({
    required this.id,
    required this.name,
    required this.posterPath,
    required this.backdropPath,
    required this.overview,
    required this.firstAirDate,
    this.voteAverage,
    this.genreIds,
    this.genres,
  });

  factory TvShow.fromJson(Map<String, dynamic> json) {
    return TvShow(
      id: json['id'],
      name: json['name'] ?? 'No Title',
      posterPath: json['poster_path'] ?? '',
      backdropPath: json['backdrop_path'] ?? '',
      overview: json['overview'] ?? '',
      firstAirDate: json['first_air_date'] ?? '',
      voteAverage: (json['vote_average'] as num?)?.toDouble(),
      genreIds: (json['genre_ids'] as List?)?.map((e) => e as int).toList(),
    );
  }

  factory TvShow.fromDetailJson(Map<String, dynamic> json) {
    return TvShow(
      id: json['id'],
      name: json['name'] ?? 'No Title',
      posterPath: json['poster_path'] ?? '',
      backdropPath: json['backdrop_path'] ?? '',
      overview: json['overview'] ?? '',
      firstAirDate: json['first_air_date'] ?? '',
      voteAverage: (json['vote_average'] as num?)?.toDouble(),
      genreIds: (json['genres'] as List?)?.map((g) => g['id'] as int).toList(),
      genres: (json['genres'] as List?)?.map((g) => g['name'] as String).toList(),
    );
  }
}

class Season {
  final int seasonNumber;
  final int episodeCount;
  final String name;
  final String? posterPath;

  Season({
    required this.seasonNumber,
    required this.episodeCount,
    required this.name,
    this.posterPath,
  });

  factory Season.fromJson(Map<String, dynamic> json) {
    return Season(
      seasonNumber: json['season_number'] ?? 0,
      episodeCount: json['episode_count'] ?? 0,
      name: json['name'] ?? 'Season ${json['season_number']}',
      posterPath: json['poster_path'],
    );
  }
}