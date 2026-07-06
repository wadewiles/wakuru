import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../blocs/watchlist_bloc/watchlist_bloc.dart';
import '../blocs/watchlist_bloc/watchlist_event.dart';
import '../blocs/watchlist_bloc/watchlist_state.dart';
import '../models/movie_model.dart';
import '../models/tv_show_model.dart';
import '../models/search_result.dart';

class WatchlistButton extends StatefulWidget {
  final MediaType mediaType;
  final int id;
  final Movie? movie;
  final TvShow? tvShow;

  const WatchlistButton({
    super.key,
    required this.mediaType,
    required this.id,
    this.movie,
    this.tvShow,
  });

  @override
  State<WatchlistButton> createState() => _WatchlistButtonState();
}

class _WatchlistButtonState extends State<WatchlistButton> {
  @override
  void initState() {
    super.initState();
    // Check if the item is in the watchlist
    context.read<WatchlistBloc>().add(CheckInWatchlistEvent(widget.id));
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WatchlistBloc, WatchlistState>(
      builder: (context, state) {
        bool isInWatchlist = false;
        if (state is WatchlistItemChecked) {
          isInWatchlist = state.isInWatchlist;
        }
        return GestureDetector(
          onTap: () {
            if (isInWatchlist) {
              context
                  .read<WatchlistBloc>()
                  .add(RemoveFromWatchlistEvent(widget.id));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Removed from Watchlist'),
                  backgroundColor: Colors.red,
                  duration: Duration(seconds: 1),
                ),
              );
            } else {
              // Add to watchlist – need to pass the actual item
              if (widget.mediaType == MediaType.movie && widget.movie != null) {
                context
                    .read<WatchlistBloc>()
                    .add(AddToWatchlistEvent(widget.movie!));
              } else if (widget.mediaType == MediaType.tv && widget.tvShow != null) {
                // TV shows – we don't have a direct AddToWatchlistEvent for TV yet
                // We'll need to convert TvShow to WatchlistItem manually or create a separate event.
                // For now, we'll just show a snackbar indicating not supported yet.
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('TV shows watchlist coming soon!'),
                    backgroundColor: Colors.orange,
                  ),
                );
                return;
              }
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Added to Watchlist'),
                  backgroundColor: Colors.green,
                  duration: Duration(seconds: 1),
                ),
              );
            }
            // Refresh the check status
            context.read<WatchlistBloc>().add(CheckInWatchlistEvent(widget.id));
          },
          child: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.6),
              shape: BoxShape.circle,
              border: Border.all(
                color: isInWatchlist ? Colors.blue : Colors.white.withValues(alpha: 0.3),
                width: 1.5,
              ),
            ),
            child: Icon(
              isInWatchlist ? Icons.bookmark : Icons.bookmark_outline,
              color: isInWatchlist ? Colors.blue : Colors.white,
              size: 18,
            ),
          ),
        );
      },
    );
  }
}