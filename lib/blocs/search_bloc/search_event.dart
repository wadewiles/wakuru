abstract class SearchEvent {}

class SearchMoviesAndTVEvent extends SearchEvent {
  final String query;
  SearchMoviesAndTVEvent(this.query);
}

class ClearSearchEvent extends SearchEvent {}