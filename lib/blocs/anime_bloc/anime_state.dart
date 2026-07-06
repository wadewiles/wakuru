import '../../models/movie_model.dart';

abstract class AnimeState {}

class AnimeInitial extends AnimeState {}

class AnimeLoading extends AnimeState {}

class AnimeLoaded extends AnimeState {
  final List<Movie> movies;
  final bool hasMore;
  final int currentPage;
  AnimeLoaded(this.movies, {this.hasMore = true, this.currentPage = 1});
}

class AnimeLoadingMore extends AnimeState {
  final List<Movie> movies;
  AnimeLoadingMore(this.movies);
}

class AnimeSearchLoading extends AnimeState {}

class AnimeSearchLoaded extends AnimeState {
  final List<Movie> movies;
  AnimeSearchLoaded(this.movies);
}

class AnimeSearchEmpty extends AnimeState {}

class AnimeError extends AnimeState {
  final String message;
  AnimeError(this.message);
}