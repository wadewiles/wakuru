import '../../models/movie_model.dart';

abstract class WatchlistEvent {}
class AddToWatchlistEvent extends WatchlistEvent {
  final Movie movie;
  AddToWatchlistEvent(this.movie);
}
class RemoveFromWatchlistEvent extends WatchlistEvent {
  final int movieId;
  RemoveFromWatchlistEvent(this.movieId);
}
class LoadWatchlistEvent extends WatchlistEvent {}
class CheckInWatchlistEvent extends WatchlistEvent {
  final int movieId;
  CheckInWatchlistEvent(this.movieId);
}
