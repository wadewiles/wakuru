import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';
import '../blocs/anime_bloc/anime_bloc.dart';
import '../blocs/anime_bloc/anime_event.dart';
import '../blocs/anime_bloc/anime_state.dart';
import '../blocs/watchlist_bloc/watchlist_bloc.dart';
import '../blocs/watchlist_bloc/watchlist_event.dart';
import '../models/movie_model.dart';
import '../models/search_result.dart';
import '../widgets/watchlist_button.dart';
import '../widgets/animated_brand.dart'; // ADD THIS

class AnimeScreen extends StatefulWidget {
  const AnimeScreen({super.key});

  @override
  State<AnimeScreen> createState() => _AnimeScreenState();
}

class _AnimeScreenState extends State<AnimeScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();
  bool _isLoadingMore = false;

  @override
  void initState() {
    super.initState();
    context.read<AnimeBloc>().add(FetchAnimeEvent());
    context.read<WatchlistBloc>().add(LoadWatchlistEvent());
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    final state = context.read<AnimeBloc>().state;
    if (_searchController.text.isEmpty &&
        state is AnimeLoaded &&
        state.hasMore &&
        !_isLoadingMore &&
        _scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      _isLoadingMore = true;
      context.read<AnimeBloc>().add(LoadMoreAnimeEvent());
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const AnimatedBrand(), // CHANGED to AnimatedBrand
        backgroundColor: Colors.black,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.person_outline, color: Colors.white),
            onPressed: () => context.push('/auth'),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: Colors.white),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Settings coming soon!'),
                  backgroundColor: Colors.blue,
                ),
              );
            },
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
                        hintText: 'Search anime...',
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
                          context.read<AnimeBloc>().add(SearchAnimeEvent(query));
                        } else {
                          context.read<AnimeBloc>().add(ClearAnimeSearchEvent());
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
                        context.read<AnimeBloc>().add(ClearAnimeSearchEvent());
                        setState(() {});
                      },
                    ),
                  if (_searchController.text.isEmpty)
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
        ),
      ),
      body: BlocListener<AnimeBloc, AnimeState>(
        listener: (context, state) {
          if (state is AnimeLoaded || state is AnimeError) {
            _isLoadingMore = false;
          }
        },
        child: BlocBuilder<AnimeBloc, AnimeState>(
          builder: (context, state) {
            if (state is AnimeSearchLoading) {
              return const Center(
                child: CircularProgressIndicator(color: Colors.blue),
              );
            } else if (state is AnimeSearchLoaded) {
              if (state.movies.isEmpty) {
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
                        'No anime found 😢',
                        style: TextStyle(
                          color: Colors.grey[400],
                          fontSize: 18,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: () {
                          _searchController.clear();
                          context.read<AnimeBloc>().add(ClearAnimeSearchEvent());
                        },
                        child: const Text(
                          'Clear search',
                          style: TextStyle(color: Colors.blue),
                        ),
                      ),
                    ],
                  ),
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: state.movies.length,
                itemBuilder: (context, index) {
                  final movie = state.movies[index];
                  return _buildSearchResultTile(movie);
                },
              );
            } else if (state is AnimeSearchEmpty) {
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
                      'No anime found 😢',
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
            if (state is AnimeLoading) {
              return _buildShimmerGrid();
            } else if (state is AnimeLoaded) {
              return GridView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.6,
                ),
                itemCount: state.movies.length + (state.hasMore ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index == state.movies.length) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(16.0),
                        child: CircularProgressIndicator(color: Colors.blue),
                      ),
                    );
                  }
                  final movie = state.movies[index];
                  return _buildAnimePoster(movie);
                },
              );
            } else if (state is AnimeLoadingMore) {
              return GridView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.6,
                ),
                itemCount: state.movies.length + 1,
                itemBuilder: (context, index) {
                  if (index == state.movies.length) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(16.0),
                        child: CircularProgressIndicator(color: Colors.blue),
                      ),
                    );
                  }
                  final movie = state.movies[index];
                  return _buildAnimePoster(movie);
                },
              );
            } else if (state is AnimeError) {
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
      ),
    );
  }

  Widget _buildSearchResultTile(Movie movie) {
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
            imageUrl: 'https://image.tmdb.org/t/p/w500${movie.posterPath}',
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
          movie.title,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          '⭐ ${(movie.voteAverage ?? 0).toStringAsFixed(1)}/10 • ${movie.releaseDate.split('-')[0]}',
          style: TextStyle(
            color: Colors.grey[400],
            fontSize: 12,
          ),
        ),
        trailing: IconButton(
          icon: const Icon(Icons.chevron_right, color: Colors.grey),
          onPressed: () {
            context.push('/movie/${movie.id}', extra: movie);
          },
        ),
        onTap: () {
          context.push('/movie/${movie.id}', extra: movie);
        },
      ),
    );
  }

  Widget _buildAnimePoster(Movie movie) {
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

  Widget _buildShimmerGrid() {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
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