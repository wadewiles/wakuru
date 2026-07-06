import '../../models/movie_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'movies_event.dart';
import 'movies_state.dart';
import '../../services/api_service.dart';

class MoviesBloc extends Bloc<MoviesEvent, MoviesState> {
  final ApiService apiService;
  int _currentPage = 1;
  bool _hasMore = true;
  List<Movie> _allMovies = [];

  MoviesBloc(this.apiService) : super(MoviesInitial()) {
    on<FetchMoviesEvent>((event, emit) async {
      _currentPage = 1;
      _hasMore = true;
      _allMovies = [];
      emit(MoviesLoading());
      try {
        final movies = await apiService.getPopularMovies(page: _currentPage);
        _allMovies = movies;
        _hasMore = movies.isNotEmpty; // if empty, no more
        emit(MoviesLoaded(_allMovies, hasMore: _hasMore, currentPage: _currentPage));
      } catch (e) {
        emit(MoviesError(e.toString()));
      }
    });

    on<LoadMoreMoviesEvent>((event, emit) async {
      if (!_hasMore) return;
      if (state is MoviesLoaded) {
        // Show loading more indicator
        emit(MoviesLoadingMore(_allMovies));
        try {
          _currentPage++;
          final newMovies = await apiService.getPopularMovies(page: _currentPage);
          if (newMovies.isNotEmpty) {
            _allMovies.addAll(newMovies);
          } else {
            _hasMore = false;
          }
          emit(MoviesLoaded(_allMovies, hasMore: _hasMore, currentPage: _currentPage));
        } catch (e) {
          // If error, we can go back to loaded state with error message? 
          // For simplicity, just emit error but keep existing movies
          emit(MoviesError(e.toString()));
          // Re-emit last loaded state
          emit(MoviesLoaded(_allMovies, hasMore: _hasMore, currentPage: _currentPage));
        }
      }
    });
  }
}