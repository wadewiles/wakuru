import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';
import 'watchlist_event.dart';
import 'watchlist_state.dart';
import '../../models/watchlist_item.dart';


class WatchlistBloc extends Bloc<WatchlistEvent, WatchlistState> {
  late Box<WatchlistItem> watchlistBox;

  WatchlistBloc() : super(WatchlistInitial()) {
    _initBox();

    on<LoadWatchlistEvent>((event, emit) async {
      emit(WatchlistLoading());
      try {
        final items = watchlistBox.values.toList();
        emit(WatchlistLoaded(items));
      } catch (e) {
        emit(WatchlistError(e.toString()));
      }
    });

    on<AddToWatchlistEvent>((event, emit) async {
      try {
        final item = WatchlistItem.fromMovie(event.movie);
        await watchlistBox.put(event.movie.id, item);
        add(LoadWatchlistEvent());
      } catch (e) {
        emit(WatchlistError(e.toString()));
      }
    });

    on<RemoveFromWatchlistEvent>((event, emit) async {
      try {
        await watchlistBox.delete(event.movieId);
        add(LoadWatchlistEvent());
      } catch (e) {
        emit(WatchlistError(e.toString()));
      }
    });

    on<CheckInWatchlistEvent>((event, emit) async {
      try {
        final exists = watchlistBox.containsKey(event.movieId);
        emit(WatchlistItemChecked(exists));
      } catch (e) {
        emit(WatchlistError(e.toString()));
      }
    });
  }

  void _initBox() async {
    watchlistBox = await Hive.openBox<WatchlistItem>('watchlist');
  }
}
