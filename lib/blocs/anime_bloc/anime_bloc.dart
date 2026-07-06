import '../../models/movie_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'anime_event.dart';
import 'anime_state.dart';
import '../../services/api_service.dart';

class AnimeBloc extends Bloc<AnimeEvent, AnimeState> {
  final ApiService apiService;
  int _currentPage = 1;
  bool _hasMore = true;
  List<Movie> _allMovies = [];

  AnimeBloc(this.apiService) : super(AnimeInitial()) {
    on<FetchAnimeEvent>((event, emit) async {
      _currentPage = 1;
      _hasMore = true;
      _allMovies = [];
      emit(AnimeLoading());
      try {
        final movies = await apiService.getAnimationMovies(page: _currentPage);
        _allMovies = movies;
        _hasMore = movies.isNotEmpty;
        emit(AnimeLoaded(_allMovies, hasMore: _hasMore, currentPage: _currentPage));
      } catch (e) {
        emit(AnimeError(e.toString()));
      }
    });

    on<LoadMoreAnimeEvent>((event, emit) async {
      if (!_hasMore) return;
      if (state is AnimeLoaded) {
        emit(AnimeLoadingMore(_allMovies));
        try {
          _currentPage++;
          final newMovies = await apiService.getAnimationMovies(page: _currentPage);
          if (newMovies.isNotEmpty) {
            _allMovies.addAll(newMovies);
          } else {
            _hasMore = false;
          }
          emit(AnimeLoaded(_allMovies, hasMore: _hasMore, currentPage: _currentPage));
        } catch (e) {
          emit(AnimeError(e.toString()));
          emit(AnimeLoaded(_allMovies, hasMore: _hasMore, currentPage: _currentPage));
        }
      }
    });

    // Search events stay the same (search is not paginated for simplicity)
    on<SearchAnimeEvent>((event, emit) async {
      if (event.query.isEmpty) {
        emit(AnimeLoading());
        add(FetchAnimeEvent());
        return;
      }
      emit(AnimeSearchLoading());
      try {
        final allMovies = await apiService.searchMovies(event.query);
        final animeMovies = allMovies.where((movie) => 
          movie.genreIds?.contains(16) ?? false
        ).toList();
        if (animeMovies.isEmpty) {
          emit(AnimeSearchEmpty());
        } else {
          emit(AnimeSearchLoaded(animeMovies));
        }
      } catch (e) {
        emit(AnimeError(e.toString()));
      }
    });

    on<ClearAnimeSearchEvent>((event, emit) {
      emit(AnimeLoading());
      add(FetchAnimeEvent());
    });
  }
}