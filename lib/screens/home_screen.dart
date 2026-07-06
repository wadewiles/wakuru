import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';
import '../blocs/movies_bloc/movies_bloc.dart';
import '../blocs/movies_bloc/movies_event.dart';
import '../blocs/movies_bloc/movies_state.dart';
import '../blocs/search_bloc/search_bloc.dart';
import '../blocs/search_bloc/search_event.dart';
import '../blocs/search_bloc/search_state.dart';
import '../blocs/watchlist_bloc/watchlist_bloc.dart';
import '../blocs/watchlist_bloc/watchlist_event.dart';
import '../models/movie_model.dart';
import '../models/tv_show_model.dart';
import '../models/search_result.dart';
import '../widgets/animated_brand.dart';
import '../widgets/watchlist_button.dart';
import 'video_player_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();
  double _appBarOpacity = 1.0;
  final PageController _carouselController = PageController();
  int _currentPage = 0;
  bool _isLoadingMore = false;

  @override
  void initState() {
    super.initState();
    context.read<MoviesBloc>().add(FetchMoviesEvent());
    context.read<WatchlistBloc>().add(LoadWatchlistEvent());
    _scrollController.addListener(_onScroll);
    Future.delayed(const Duration(seconds: 5), _autoRotate);
  }

  void _autoRotate() {
    if (_carouselController.hasClients) {
      final state = context.read<MoviesBloc>().state;
      if (state is MoviesLoaded && state.movies.isNotEmpty) {
        final nextPage = (_currentPage + 1) % state.movies.length;
        _carouselController.animateToPage(
          nextPage,
          duration: const Duration(milliseconds: 800),
          curve: Curves.easeInOut,
        );
        setState(() => _currentPage = nextPage);
      }
    }
    Future.delayed(const Duration(seconds: 5), _autoRotate);
  }

  void _onScroll() {
    final offset = _scrollController.offset;
    final maxOffset = 200.0;
    double opacity = 1.0 - (offset / maxOffset).clamp(0.0, 1.0);
    if (opacity != _appBarOpacity) {
      setState(() => _appBarOpacity = opacity);
    }

    final state = context.read<MoviesBloc>().state;
    if (_searchController.text.isEmpty &&
        state is MoviesLoaded &&
        state.hasMore &&
        !_isLoadingMore &&
        _scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      _isLoadingMore = true;
      context.read<MoviesBloc>().add(LoadMoreMoviesEvent());
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    _scrollController.dispose();
    _carouselController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: BlocListener<MoviesBloc, MoviesState>(
        listener: (context, state) {
          if (state is MoviesLoaded || state is MoviesError) {
            _isLoadingMore = false;
          }
        },
        child: Column(
          children: [
            // ─── Top Bar: Brand | Search Bar (fixed width) | Icons ───
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.black,
                border: Border(
                  bottom: BorderSide(
                    color: Colors.grey[800]!,
                    width: 1,
                  ),
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Row(
                  children: [
                    // ─── Brand (left) ───
                    const AnimatedBrand(),
                    const SizedBox(width: 12),
                    // ─── Search Bar (fixed width) ───
                    Container(
                      constraints: const BoxConstraints(maxWidth: 400),
                      child: Container(
                        height: 45,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.8),
                          borderRadius: BorderRadius.circular(25),
                          border: Border.all(
                            color: _searchController.text.isNotEmpty ? Colors.blue : Colors.grey[700]!,
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.search, color: Colors.white, size: 20),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextField(
                                controller: _searchController,
                                focusNode: _searchFocusNode,
                                style: const TextStyle(color: Colors.white, fontSize: 14),
                                decoration: InputDecoration(
                                  hintText: 'Search movies & TV shows...',
                                  hintStyle: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.5),
                                    fontSize: 14,
                                  ),
                                  border: InputBorder.none,
                                  contentPadding: EdgeInsets.zero,
                                ),
                                onChanged: (query) {
                                  setState(() {});
                                  if (query.isNotEmpty) {
                                    context.read<SearchBloc>().add(SearchMoviesAndTVEvent(query));
                                  } else {
                                    context.read<SearchBloc>().add(ClearSearchEvent());
                                  }
                                },
                              ),
                            ),
                            if (_searchController.text.isNotEmpty)
                              IconButton(
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                icon: const Icon(Icons.close, color: Colors.white, size: 22),
                                onPressed: () {
                                  _searchController.clear();
                                  _searchFocusNode.unfocus();
                                  context.read<SearchBloc>().add(ClearSearchEvent());
                                  setState(() {});
                                },
                              ),
                          ],
                        ),
                      ),
                    ),
                    // ─── Spacer to push icons to the right ───
                    const Spacer(),
                    // ─── Icons (outside search bar) ───
                    IconButton(
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      icon: const Icon(Icons.person_outline, color: Colors.white, size: 22),
                      onPressed: () => context.push('/auth'),
                    ),
                    IconButton(
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      icon: const Icon(Icons.settings_outlined, color: Colors.white, size: 22),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Settings coming soon!'),
                            backgroundColor: Colors.blue,
                          ),
                        );
                      },
                    ),
                    TextButton(
                      onPressed: () => context.push('/auth'),
                      child: const Text(
                        'Login',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ─── Body ───
            Expanded(
              child: BlocBuilder<SearchBloc, SearchState>(
                builder: (context, searchState) {
                  if (searchState is SearchLoading) {
                    return const Center(
                      child: CircularProgressIndicator(color: Colors.blue),
                    );
                  } else if (searchState is SearchLoaded) {
                    if (searchState.results.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.search_off,
                              color: Colors.grey[600],
                              size: 64,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No results found 😢',
                              style: TextStyle(
                                color: Colors.grey[400],
                                fontSize: 18,
                              ),
                            ),
                          ],
                        ),
                      );
                    }
                    return ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: searchState.results.length,
                      itemBuilder: (context, index) {
                        final result = searchState.results[index];
                        return _buildSearchResultTile(result);
                      },
                    );
                  } else if (searchState is SearchEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.search_off,
                            color: Colors.grey[600],
                            size: 64,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No results found 😢',
                            style: TextStyle(
                              color: Colors.grey[400],
                              fontSize: 18,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  // ─── Regular content ───
                  return BlocBuilder<MoviesBloc, MoviesState>(
                    builder: (context, moviesState) {
                      return CustomScrollView(
                        controller: _scrollController,
                        slivers: [
                          // ─── CAROUSEL ───
                          SliverToBoxAdapter(
                            child: BlocBuilder<MoviesBloc, MoviesState>(
                              builder: (context, state) {
                                if (state is MoviesLoaded && state.movies.isNotEmpty) {
                                  return SizedBox(
                                    height: 400,
                                    child: Stack(
                                      fit: StackFit.expand,
                                      children: [
                                        PageView.builder(
                                          controller: _carouselController,
                                          onPageChanged: (index) {
                                            setState(() => _currentPage = index);
                                          },
                                          itemCount: state.movies.length > 4 ? 4 : state.movies.length,
                                          itemBuilder: (context, index) {
                                            final movie = state.movies[index];
                                            return GestureDetector(
                                              onTap: () {
                                                context.push('/movie/${movie.id}', extra: movie);
                                              },
                                              child: Stack(
                                                fit: StackFit.expand,
                                                children: [
                                                  CachedNetworkImage(
                                                    imageUrl:
                                                        'https://image.tmdb.org/t/p/original${movie.backdropPath}',
                                                    fit: BoxFit.cover,
                                                    placeholder: (context, url) =>
                                                        Container(color: Colors.grey[900]),
                                                    errorWidget: (context, url, error) =>
                                                        Container(color: Colors.grey[800]),
                                                  ),
                                                  Container(
                                                    decoration: BoxDecoration(
                                                      gradient: LinearGradient(
                                                        begin: Alignment.topCenter,
                                                        end: Alignment.bottomCenter,
                                                        colors: [
                                                          Colors.transparent,
                                                          Colors.black.withValues(alpha: 0.8),
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                  // ─── Play button ───
                                                  Positioned(
                                                    top: 0,
                                                    left: 0,
                                                    right: 0,
                                                    bottom: 0,
                                                    child: Center(
                                                      child: GestureDetector(
                                                        onTap: () {
                                                          final url = 'https://www.vidking.net/embed/movie/${movie.id}?color=0dcaf0&autoPlay=true';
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
                                                        },
                                                        child: Container(
                                                          width: 60,
                                                          height: 60,
                                                          decoration: BoxDecoration(
                                                            color: Colors.blue.withValues(alpha: 0.8),
                                                            shape: BoxShape.circle,
                                                            boxShadow: [
                                                              BoxShadow(
                                                                color: Colors.blue.withValues(alpha: 0.4),
                                                                blurRadius: 30,
                                                                spreadRadius: 10,
                                                              ),
                                                            ],
                                                          ),
                                                          child: const Icon(
                                                            Icons.play_arrow,
                                                            color: Colors.white,
                                                            size: 40,
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  // Movie title
                                                  Positioned(
                                                    bottom: 30,
                                                    left: 20,
                                                    right: 20,
                                                    child: Column(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      children: [
                                                        Text(
                                                          movie.title,
                                                          style: const TextStyle(
                                                            color: Colors.white,
                                                            fontSize: 26,
                                                            fontWeight: FontWeight.bold,
                                                          ),
                                                          maxLines: 2,
                                                          overflow: TextOverflow.ellipsis,
                                                        ),
                                                        const SizedBox(height: 8),
                                                        Text(
                                                          '⭐ ${(movie.voteAverage ?? 0).toStringAsFixed(1)}/10 • ${movie.releaseDate.split('-')[0]}',
                                                          style: const TextStyle(
                                                            color: Colors.grey,
                                                            fontSize: 14,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            );
                                          },
                                        ),
                                        // Dots
                                        Positioned(
                                          bottom: 10,
                                          left: 0,
                                          right: 0,
                                          child: Row(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: List.generate(
                                              state.movies.length > 4 ? 4 : state.movies.length,
                                              (index) => Container(
                                                margin: const EdgeInsets.symmetric(horizontal: 4),
                                                width: _currentPage == index ? 12 : 6,
                                                height: 6,
                                                decoration: BoxDecoration(
                                                  color: _currentPage == index
                                                      ? Colors.blue
                                                      : Colors.white.withValues(alpha: 0.3),
                                                  borderRadius: BorderRadius.circular(3),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }
                                return Container(
                                  height: 400,
                                  color: Colors.grey[900],
                                  child: const Center(
                                    child: CircularProgressIndicator(color: Colors.blue),
                                  ),
                                );
                              },
                            ),
                          ),

                          // ─── POPULAR MOVIES GRID ───
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    '🔥 Popular Movies',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  BlocBuilder<MoviesBloc, MoviesState>(
                                    builder: (context, state) {
                                      if (state is MoviesLoading) {
                                        return _buildShimmerGrid();
                                      } else if (state is MoviesLoaded) {
                                        return Column(
                                          children: [
                                            _buildMovieGrid(state.movies),
                                            if (state.hasMore) ...[
                                              const SizedBox(height: 16),
                                              const Center(
                                                child: CircularProgressIndicator(color: Colors.blue),
                                              ),
                                            ],
                                          ],
                                        );
                                      } else if (state is MoviesLoadingMore) {
                                        return Column(
                                          children: [
                                            _buildMovieGrid(state.movies),
                                            const SizedBox(height: 16),
                                            const Center(
                                              child: CircularProgressIndicator(color: Colors.blue),
                                            ),
                                          ],
                                        );
                                      } else if (state is MoviesError) {
                                        return Center(
                                          child: Text(
                                            'Error: ${state.message}',
                                            style: const TextStyle(color: Colors.white),
                                          ),
                                        );
                                      }
                                      return const SizedBox.shrink();
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SliverToBoxAdapter(
                            child: SizedBox(height: 30),
                          ),
                        ],
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── SEARCH RESULT TILE ───
  Widget _buildSearchResultTile(SearchResult result) {
    final isMovie = result.type == MediaType.movie;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: CachedNetworkImage(
            width: 50,
            height: 70,
            imageUrl: 'https://image.tmdb.org/t/p/w500${result.posterPath}',
            fit: BoxFit.cover,
            placeholder: (context, url) => Container(
              width: 50,
              height: 70,
              color: Colors.grey[800],
            ),
            errorWidget: (context, url, error) => Container(
              width: 50,
              height: 70,
              color: Colors.grey[800],
              child: const Icon(Icons.broken_image, color: Colors.grey, size: 24),
            ),
          ),
        ),
        title: Text(
          result.title,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: isMovie ? Colors.blue : Colors.green,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                isMovie ? 'MOVIE' : 'TV',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '⭐ ${(result.voteAverage ?? 0).toStringAsFixed(1)}/10 • ${result.releaseDate.split('-')[0]}',
              style: TextStyle(
                color: Colors.grey[400],
                fontSize: 12,
              ),
            ),
          ],
        ),
        trailing: const Icon(Icons.chevron_right, color: Colors.grey),
        onTap: () {
          if (isMovie) {
            context.push('/movie/${result.id}', extra: result.data as Movie);
          } else {
            context.push('/tv/${result.id}', extra: result.data as TvShow);
          }
        },
      ),
    );
  }

  // ─── MOVIE GRID ───
  Widget _buildMovieGrid(List<Movie> movies) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.6,
      ),
      itemCount: movies.length,
      itemBuilder: (context, index) {
        final movie = movies[index];
        return _buildMoviePoster(movie);
      },
    );
  }

  // ─── SINGLE MOVIE POSTER ───
  Widget _buildMoviePoster(Movie movie) {
    return Stack(
      children: [
        GestureDetector(
          onTap: () {
            context.push('/movie/${movie.id}', extra: movie);
          },
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: CachedNetworkImage(
              imageUrl: 'https://image.tmdb.org/t/p/w500${movie.posterPath}',
              fit: BoxFit.cover,
              placeholder: (context, url) => Container(color: Colors.grey[800]),
              errorWidget: (context, url, error) => Container(
                color: Colors.grey[800],
                child: const Icon(Icons.broken_image, color: Colors.grey),
              ),
            ),
          ),
        ),
        // ─── Watchlist Icon ───
        Positioned(
          top: 8,
          right: 8,
          child: WatchlistButton(
            mediaType: MediaType.movie,
            id: movie.id,
            movie: movie,
            tvShow: null,
          ),
        ),
        // ─── Rating badge ───
        Positioned(
          top: 8,
          left: 8,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '⭐ ${(movie.voteAverage ?? 0).toStringAsFixed(1)}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ─── SHIMMER GRID ───
  Widget _buildShimmerGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.6,
      ),
      itemCount: 6,
      itemBuilder: (context, index) {
        return Shimmer.fromColors(
          baseColor: Colors.grey[800]!,
          highlightColor: Colors.grey[700]!,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.grey[800],
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      },
    );
  }
}