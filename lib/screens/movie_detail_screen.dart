import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';
import '../blocs/watchlist_bloc/watchlist_bloc.dart';
import '../blocs/watchlist_bloc/watchlist_event.dart';
import '../blocs/watchlist_bloc/watchlist_state.dart';
import '../models/movie_model.dart';
import '../services/api_service.dart';
import '../widgets/similar_carousel.dart';
import 'video_player_screen.dart';

class MovieDetailScreen extends StatefulWidget {
  final int movieId;
  final Movie? initialMovie;

  const MovieDetailScreen({
    super.key,
    required this.movieId,
    this.initialMovie,
  });

  @override
  State<MovieDetailScreen> createState() => _MovieDetailScreenState();
}

class _MovieDetailScreenState extends State<MovieDetailScreen>
    with SingleTickerProviderStateMixin {
  late Future<Movie> _movieFuture;
  late Future<List<Movie>> _similarFuture;
  bool _isInWatchlist = false;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeIn,
    );
    _fadeController.forward();

    if (widget.initialMovie != null) {
      _movieFuture = Future.value(widget.initialMovie);
      _similarFuture = _fetchSimilarMovies(widget.initialMovie!.id);
    } else {
      _movieFuture = _fetchMovieDetails();
      _similarFuture = _fetchSimilarMovies(widget.movieId);
    }
    context.read<WatchlistBloc>().add(CheckInWatchlistEvent(widget.movieId));
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  Future<Movie> _fetchMovieDetails() async {
    final apiService = ApiService();
    return await apiService.getMovieDetails(widget.movieId);
  }

  Future<List<Movie>> _fetchSimilarMovies(int movieId) async {
    final apiService = ApiService();
    return await apiService.getSimilarMovies(movieId);
  }

  // ─── Updated: Navigate to VideoPlayerScreen ───
  void _launchEmbed(int id) {
    final url = 'https://www.vidking.net/embed/movie/$id?color=0dcaf0&autoPlay=true';
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => VideoPlayerScreen(
          url: url,
          title: 'Watch Movie',
          isMovie: true,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: FutureBuilder<Movie>(
        future: _movieFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return _buildShimmerLoading();
          } else if (snapshot.hasError) {
            return _buildErrorWidget();
          } else if (snapshot.hasData) {
            final movie = snapshot.data!;
            return FadeTransition(
              opacity: _fadeAnimation,
              child: _buildDetailContent(movie),
            );
          } else {
            return const SizedBox.shrink();
          }
        },
      ),
    );
  }

  Widget _buildShimmerLoading() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[800]!,
      highlightColor: Colors.grey[700]!,
      child: Container(
        color: Colors.black,
        child: Column(
          children: [
            Container(height: 400, color: Colors.grey[800]),
            const SizedBox(height: 20),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              height: 30,
              width: 200,
              color: Colors.grey[800],
            ),
            const SizedBox(height: 12),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              height: 20,
              width: 150,
              color: Colors.grey[800],
            ),
            const SizedBox(height: 20),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              height: 100,
              color: Colors.grey[800],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.red.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.error_outline, color: Colors.red, size: 64),
          ),
          const SizedBox(height: 16),
          Text(
            'Failed to load movie details',
            style: TextStyle(
              color: Colors.grey[400],
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Please check your connection and try again',
            style: TextStyle(
              color: Colors.grey[500],
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () {
              setState(() {
                _movieFuture = _fetchMovieDetails();
                _similarFuture = _fetchSimilarMovies(widget.movieId);
              });
            },
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailContent(Movie movie) {
    return CustomScrollView(
      slivers: [
        // ─── HERO SECTION ───
        SliverAppBar(
          expandedHeight: 500,
          pinned: true,
          backgroundColor: Colors.black,
          leading: IconButton(
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.5),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.arrow_back, color: Colors.white, size: 24),
            ),
            onPressed: () => Navigator.pop(context),
          ),
          flexibleSpace: FlexibleSpaceBar(
            background: Stack(
              fit: StackFit.expand,
              children: [
                Hero(
                  tag: 'movie_backdrop_${movie.id}',
                  child: CachedNetworkImage(
                    imageUrl: 'https://image.tmdb.org/t/p/original${movie.backdropPath}',
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      color: Colors.grey[900],
                      child: const Center(
                        child: CircularProgressIndicator(color: Colors.blue),
                      ),
                    ),
                    errorWidget: (context, url, error) => Container(
                      color: Colors.grey[800],
                      child: const Icon(Icons.broken_image, color: Colors.grey),
                    ),
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.3),
                        Colors.black.withValues(alpha: 0.9),
                      ],
                      stops: const [0.0, 0.4, 1.0],
                    ),
                  ),
                ),
                // Play button overlay
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Center(
                    child: GestureDetector(
                      onTap: () => _launchEmbed(movie.id),
                      child: Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: Colors.blue.withValues(alpha: 0.85),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.blue.withValues(alpha: 0.5),
                              blurRadius: 40,
                              spreadRadius: 15,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.play_arrow,
                          color: Colors.white,
                          size: 50,
                        ),
                      ),
                    ),
                  ),
                ),
                // Poster thumbnail at bottom-left
                Positioned(
                  bottom: 20,
                  left: 16,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Hero(
                      tag: 'movie_poster_${movie.id}',
                      child: CachedNetworkImage(
                        width: 120,
                        height: 180,
                        imageUrl: 'https://image.tmdb.org/t/p/w500${movie.posterPath}',
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          width: 120,
                          height: 180,
                          color: Colors.grey[800],
                        ),
                        errorWidget: (context, url, error) => Container(
                          width: 120,
                          height: 180,
                          color: Colors.grey[800],
                          child: const Icon(Icons.broken_image, color: Colors.grey),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            BlocBuilder<WatchlistBloc, WatchlistState>(
              builder: (context, state) {
                if (state is WatchlistItemChecked) {
                  _isInWatchlist = state.isInWatchlist;
                }
                return Container(
                  margin: const EdgeInsets.only(right: 12),
                  child: IconButton(
                    onPressed: () {
                      if (_isInWatchlist) {
                        context
                            .read<WatchlistBloc>()
                            .add(RemoveFromWatchlistEvent(movie.id));
                      } else {
                        context
                            .read<WatchlistBloc>()
                            .add(AddToWatchlistEvent(movie));
                      }
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            _isInWatchlist
                                ? '🗑️ Removed from Watchlist'
                                : '✅ Added to Watchlist',
                          ),
                          backgroundColor: _isInWatchlist ? Colors.red : Colors.green,
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                    icon: Icon(
                      _isInWatchlist ? Icons.bookmark : Icons.bookmark_outline,
                      color: _isInWatchlist ? Colors.blue : Colors.white,
                      size: 28,
                    ),
                  ),
                );
              },
            ),
          ],
        ),

        // ─── DETAILS SECTION ───
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  movie.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                if (movie.tagline != null && movie.tagline!.isNotEmpty)
                  Text(
                    '"${movie.tagline}"',
                    style: TextStyle(
                      color: Colors.grey[400],
                      fontSize: 16,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: [
                    _buildInfoChip(
                      icon: Icons.star,
                      label: '${(movie.voteAverage ?? 0).toStringAsFixed(1)}/10',
                      color: Colors.amber,
                    ),
                    if (movie.runtime != null)
                      _buildInfoChip(
                        icon: Icons.access_time,
                        label: movie.runtime!,
                        color: Colors.grey[400]!,
                      ),
                    _buildInfoChip(
                      icon: Icons.calendar_today,
                      label: movie.releaseDate.split('-')[0],
                      color: Colors.grey[400]!,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (movie.genres != null && movie.genres!.isNotEmpty)
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: movie.genres!.map((genre) {
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.grey[800],
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.grey[700]!,
                          ),
                        ),
                        child: Text(
                          genre,
                          style: TextStyle(
                            color: Colors.grey[300],
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                const SizedBox(height: 24),

                // Overview
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey[900],
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.grey[800]!,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.article_outlined,
                            color: Colors.blue,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'Overview',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        movie.overview.isNotEmpty
                            ? movie.overview
                            : 'No overview available.',
                        style: TextStyle(
                          color: Colors.grey[300],
                          fontSize: 15,
                          height: 1.6,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Similar Movies
                FutureBuilder<List<Movie>>(
                  future: _similarFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const SizedBox(
                        height: 180,
                        child: Center(
                          child: CircularProgressIndicator(color: Colors.blue),
                        ),
                      );
                    } else if (snapshot.hasError) {
                      return const SizedBox.shrink();
                    } else if (snapshot.hasData && snapshot.data!.isNotEmpty) {
                      return SimilarMoviesCarousel(movies: snapshot.data!);
                    } else {
                      return const SizedBox.shrink();
                    }
                  },
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoChip({required IconData icon, required String label, required Color color}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 14),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}