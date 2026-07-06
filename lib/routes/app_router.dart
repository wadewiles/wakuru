import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../screens/home_screen.dart';
import '../screens/auth_screen.dart';
import '../screens/movie_detail_screen.dart';
import '../screens/watchlist_screen.dart';
import '../screens/anime_screen.dart';
import '../screens/tv_detail_screen.dart';
import '../screens/splash_screen.dart';  // 👈 import
import '../models/movie_model.dart';
import '../models/tv_show_model.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/splash', // 👈 start with splash
  routes: [
    // ─── Splash ───
    GoRoute(
      path: '/splash',
      pageBuilder: (context, state) => const MaterialPage(
        child: SplashScreen(),
      ),
    ),
    // ─── Bottom Nav ───
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return Scaffold(
          backgroundColor: Colors.black,
          body: navigationShell,
          bottomNavigationBar: BottomNavigationBar(
            backgroundColor: Colors.black,
            selectedItemColor: Colors.blue,
            unselectedItemColor: Colors.grey,
            currentIndex: navigationShell.currentIndex,
            onTap: (index) => navigationShell.goBranch(
              index,
              initialLocation: index == 0,
            ),
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.home),
                label: 'Home',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.animation),
                label: 'Anime',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.bookmark),
                label: 'Watchlist',
              ),
            ],
          ),
        );
      },
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/',
              pageBuilder: (context, state) => const MaterialPage(
                child: HomeScreen(),
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/anime',
              pageBuilder: (context, state) => const MaterialPage(
                child: AnimeScreen(),
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/watchlist',
              pageBuilder: (context, state) => const MaterialPage(
                child: WatchlistScreen(),
              ),
            ),
          ],
        ),
      ],
    ),
    // ─── Auth ───
    GoRoute(
      path: '/auth',
      pageBuilder: (context, state) => const MaterialPage(
        child: AuthScreen(),
      ),
    ),
    // ─── Movie Detail ───
    GoRoute(
      path: '/movie/:id',
      pageBuilder: (context, state) {
        final movieId = int.parse(state.pathParameters['id']!);
        final movie = state.extra as Movie?;
        return MaterialPage(
          child: MovieDetailScreen(movieId: movieId, initialMovie: movie),
        );
      },
    ),
    // ─── TV Detail ───
    GoRoute(
      path: '/tv/:id',
      pageBuilder: (context, state) {
        final tvId = int.parse(state.pathParameters['id']!);
        final show = state.extra as TvShow?;
        return MaterialPage(
          child: TvDetailScreen(tvId: tvId, initialShow: show),
        );
      },
    ),
  ],
);