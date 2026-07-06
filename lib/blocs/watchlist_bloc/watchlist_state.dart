import '../../models/watchlist_item.dart';

abstract class WatchlistState {}
class WatchlistInitial extends WatchlistState {}
class WatchlistLoading extends WatchlistState {}
class WatchlistLoaded extends WatchlistState {
  final List<WatchlistItem> items;
  WatchlistLoaded(this.items);
}
class WatchlistItemChecked extends WatchlistState {
  final bool isInWatchlist;
  WatchlistItemChecked(this.isInWatchlist);
}
class WatchlistError extends WatchlistState {
  final String message;
  WatchlistError(this.message);
}
