import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';
import '../models/tv_show_model.dart';
import '../services/api_service.dart';
import '../widgets/similar_carousel.dart';
import 'video_player_screen.dart';

class TvDetailScreen extends StatefulWidget {
  final int tvId;
  final TvShow? initialShow;

  const TvDetailScreen({super.key, required this.tvId, this.initialShow});

  @override
  State<TvDetailScreen> createState() => _TvDetailScreenState();
}

class _TvDetailScreenState extends State<TvDetailScreen>
    with SingleTickerProviderStateMixin {
  late Future<TvShow> _tvFuture;
  late Future<List<Season>> _seasonsFuture;
  late Future<List<TvShow>> _similarFuture;
  int _selectedSeason = 1;
  int _selectedEpisode = 1;
  List<Season> _seasons = [];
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

    if (widget.initialShow != null) {
      _tvFuture = Future.value(widget.initialShow);
      _similarFuture = _fetchSimilarTVShows(widget.initialShow!.id);
    } else {
      _tvFuture = _fetchTvDetails();
      _similarFuture = _fetchSimilarTVShows(widget.tvId);
    }
    _seasonsFuture = _fetchSeasons();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  Future<TvShow> _fetchTvDetails() async {
    final api = ApiService();
    return await api.getTVShowDetails(widget.tvId);
  }

  Future<List<Season>> _fetchSeasons() async {
    final api = ApiService();
    final seasons = await api.getTVSeasons(widget.tvId);
    return seasons.where((s) => s.seasonNumber > 0).toList();
  }

  Future<List<TvShow>> _fetchSimilarTVShows(int tvId) async {
    final api = ApiService();
    return await api.getSimilarTVShows(tvId);
  }

  void _launchEmbed(int tvId, int season, int episode) {
    final url = 'https://www.vidking.net/embed/tv/$tvId/$season/$episode';
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => VideoPlayerScreen(
          url: url,
          title: 'Watch Episode $episode',
          isMovie: false,
          tvId: tvId,
          initialSeason: season,
          initialEpisode: episode,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('TV Show', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.black,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: FutureBuilder<TvShow>(
        future: _tvFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return _buildShimmerLoading();
          } else if (snapshot.hasError) {
            return _buildErrorWidget();
          } else if (snapshot.hasData) {
            final show = snapshot.data!;
            return FadeTransition(
              opacity: _fadeAnimation,
              child: _buildDetailContent(show),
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
            Container(height: 300, color: Colors.grey[800]),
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
              height: 80,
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
            'Failed to load TV show details',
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
                _tvFuture = _fetchTvDetails();
                _seasonsFuture = _fetchSeasons();
                _similarFuture = _fetchSimilarTVShows(widget.tvId);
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

  Widget _buildDetailContent(TvShow show) {
    return CustomScrollView(
      slivers: [
        // ─── HERO SECTION WITH PLAY BUTTON ───
        SliverAppBar(
          expandedHeight: 380,
          pinned: true,
          backgroundColor: Colors.black,
          flexibleSpace: FlexibleSpaceBar(
            background: Stack(
              fit: StackFit.expand,
              children: [
                Hero(
                  tag: 'tv_backdrop_${show.id}',
                  child: CachedNetworkImage(
                    imageUrl: 'https://image.tmdb.org/t/p/original${show.backdropPath}',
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
                // ⭐ PLAY BUTTON OVERLAY (center)
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Center(
                    child: GestureDetector(
                      onTap: () => _launchEmbed(show.id, _selectedSeason, _selectedEpisode),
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
                      tag: 'tv_poster_${show.id}',
                      child: CachedNetworkImage(
                        width: 100,
                        height: 150,
                        imageUrl: 'https://image.tmdb.org/t/p/w500${show.posterPath}',
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          width: 100,
                          height: 150,
                          color: Colors.grey[800],
                        ),
                        errorWidget: (context, url, error) => Container(
                          width: 100,
                          height: 150,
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
        ),

        // ─── DETAILS SECTION ───
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(left: 16, right: 16, top: 80, bottom: 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  show.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                if (show.genres != null && show.genres!.isNotEmpty)
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: show.genres!.map((genre) {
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
                const SizedBox(height: 16),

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
                        show.overview.isNotEmpty
                            ? show.overview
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

                // ─── SEASON / EPISODE SELECTOR ───
                FutureBuilder<List<Season>>(
                  future: _seasonsFuture,
                  builder: (context, snap) {
                    if (snap.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: CircularProgressIndicator(color: Colors.blue),
                      );
                    } else if (snap.hasError) {
                      return Text(
                        'Error loading seasons',
                        style: TextStyle(color: Colors.red[300]),
                      );
                    } else if (snap.hasData) {
                      _seasons = snap.data!;
                      if (_seasons.isEmpty) {
                        return const Text(
                          'No seasons available',
                          style: TextStyle(color: Colors.grey),
                        );
                      }
                      if (!_seasons.any((s) => s.seasonNumber == _selectedSeason)) {
                        _selectedSeason = _seasons.first.seasonNumber;
                      }
                      final currentSeason = _seasons.firstWhere(
                        (s) => s.seasonNumber == _selectedSeason,
                      );
                      if (_selectedEpisode > currentSeason.episodeCount) {
                        _selectedEpisode = 1;
                      }

                      return Container(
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
                            const Row(
                              children: [
                                Icon(Icons.tv, color: Colors.blue, size: 20),
                                SizedBox(width: 8),
                                Text(
                                  'Select Episode',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: Colors.black,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: Colors.grey[800]!),
                                    ),
                                    padding: const EdgeInsets.symmetric(horizontal: 12),
                                    child: DropdownButtonHideUnderline(
                                      child: DropdownButton<int>(
                                        value: _selectedSeason,
                                        dropdownColor: Colors.grey[900],
                                        style: const TextStyle(color: Colors.white),
                                        isExpanded: true,
                                        items: _seasons.map((s) {
                                          return DropdownMenuItem<int>(
                                            value: s.seasonNumber,
                                            child: Text('Season ${s.seasonNumber}'),
                                          );
                                        }).toList(),
                                        onChanged: (val) {
                                          setState(() {
                                            _selectedSeason = val!;
                                            final newSeason = _seasons.firstWhere(
                                              (s) => s.seasonNumber == _selectedSeason,
                                            );
                                            _selectedEpisode = 1;
                                            if (_selectedEpisode > newSeason.episodeCount) {
                                              _selectedEpisode = newSeason.episodeCount;
                                            }
                                          });
                                          // Auto‑navigate when season changes (optional)
                                          _launchEmbed(show.id, _selectedSeason, _selectedEpisode);
                                        },
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: Colors.black,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: Colors.grey[800]!),
                                    ),
                                    padding: const EdgeInsets.symmetric(horizontal: 12),
                                    child: DropdownButtonHideUnderline(
                                      child: DropdownButton<int>(
                                        value: _selectedEpisode,
                                        dropdownColor: Colors.grey[900],
                                        style: const TextStyle(color: Colors.white),
                                        isExpanded: true,
                                        items: List.generate(
                                          currentSeason.episodeCount,
                                          (i) => DropdownMenuItem<int>(
                                            value: i + 1,
                                            child: Text('Episode ${i + 1}'),
                                          ),
                                        ),
                                        onChanged: (val) {
                                          setState(() {
                                            _selectedEpisode = val!;
                                          });
                                          // Auto‑navigate when episode changes (optional)
                                           _launchEmbed(show.id, _selectedSeason, _selectedEpisode);
                                        },
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            // ─── Watch Episode Button ───
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: () => _launchEmbed(show.id, _selectedSeason, _selectedEpisode),
                                icon: const Icon(Icons.play_arrow),
                                label: const Text(
                                  '▶ Watch Episode',
                                  style: TextStyle(fontSize: 16),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.blue,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    } else {
                      return const SizedBox.shrink();
                    }
                  },
                ),
                const SizedBox(height: 24),

                // ─── SIMILAR TV SHOWS ───
                FutureBuilder<List<TvShow>>(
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
                      return SimilarTVCarousel(shows: snapshot.data!);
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
}