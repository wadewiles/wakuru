import 'movie_model.dart';
import 'tv_show_model.dart';

enum MediaType { movie, tv }

class SearchResult {
  final MediaType type;
  final dynamic data; // Movie or TvShow

  SearchResult(this.type, this.data);

  int get id => type == MediaType.movie ? (data as Movie).id : (data as TvShow).id;
  String get title => type == MediaType.movie ? (data as Movie).title : (data as TvShow).name;
  String get posterPath => type == MediaType.movie ? (data as Movie).posterPath : (data as TvShow).posterPath;
  String get backdropPath => type == MediaType.movie ? (data as Movie).backdropPath : (data as TvShow).backdropPath;
  String get overview => type == MediaType.movie ? (data as Movie).overview : (data as TvShow).overview;
  double? get voteAverage => type == MediaType.movie ? (data as Movie).voteAverage : (data as TvShow).voteAverage;
  String get releaseDate => type == MediaType.movie ? (data as Movie).releaseDate : (data as TvShow).firstAirDate;
}