abstract class AnimeEvent {}
class FetchAnimeEvent extends AnimeEvent {}
class LoadMoreAnimeEvent extends AnimeEvent {}  // NEW
class SearchAnimeEvent extends AnimeEvent {
  final String query;
  SearchAnimeEvent(this.query);
}
class ClearAnimeSearchEvent extends AnimeEvent {}