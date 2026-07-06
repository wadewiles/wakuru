import '../../models/movie_model.dart';

abstract class MoviesState {}

class MoviesInitial extends MoviesState {}

class MoviesLoading extends MoviesState {}

class MoviesLoaded extends MoviesState {
  final List<Movie> movies;
  final bool hasMore;       // NEW
  final int currentPage;    // NEW
  MoviesLoaded(this.movies, {this.hasMore = true, this.currentPage = 1});
}

class MoviesLoadingMore extends MoviesState {
  final List<Movie> movies; // existing movies
  MoviesLoadingMore(this.movies);
}

class MoviesError extends MoviesState {
  final String message;
  MoviesError(this.message);
}