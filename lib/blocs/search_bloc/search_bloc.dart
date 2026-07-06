import 'package:flutter_bloc/flutter_bloc.dart';
import 'search_event.dart';
import 'search_state.dart';
import '../../services/api_service.dart';
import '../../models/search_result.dart';

class SearchBloc extends Bloc<SearchEvent, SearchState> {
  final ApiService apiService;

  SearchBloc(this.apiService) : super(SearchInitial()) {
    on<SearchMoviesAndTVEvent>((event, emit) async {
      if (event.query.isEmpty) {
        emit(SearchInitial());
        return;
      }
      emit(SearchLoading());
      try {
        final movies = await apiService.searchMoviesWithPages(event.query, maxPages: 2);
        final tvShows = await apiService.searchTVShowsWithPages(event.query, maxPages: 2);

        List<SearchResult> results = [];
        results.addAll(movies.map((m) => SearchResult(MediaType.movie, m)));
        results.addAll(tvShows.map((t) => SearchResult(MediaType.tv, t)));

        if (results.isEmpty) {
          emit(SearchEmpty());
        } else {
          emit(SearchLoaded(results));
        }
      } catch (e) {
        emit(SearchError(e.toString()));
      }
    });

    on<ClearSearchEvent>((event, emit) {
      emit(SearchInitial());
    });
  }
}