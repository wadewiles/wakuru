import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../blocs/movies_bloc/movies_bloc.dart';
import '../blocs/movies_bloc/movies_event.dart';
import '../blocs/movies_bloc/movies_state.dart';
import '../widgets/animated_brand.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _isDataLoaded = false;
  bool _isTimerComplete = false;

  @override
  void initState() {
    super.initState();
    _loadData();

    Timer(const Duration(seconds: 3), () {
      setState(() => _isTimerComplete = true);
      _navigateIfReady();
    });
  }

  Future<void> _loadData() async {
    final moviesBloc = context.read<MoviesBloc>();
    moviesBloc.add(FetchMoviesEvent());

    await for (final state in moviesBloc.stream) {
      if (state is MoviesLoaded) {
        final movies = state.movies;
        for (int i = 0; i < movies.length && i < 20; i++) {
          final posterUrl = 'https://image.tmdb.org/t/p/w500${movies[i].posterPath}';
          try {
            await precacheImage(NetworkImage(posterUrl), context);
          } catch (e) {
            // ignore
          }
        }
        setState(() => _isDataLoaded = true);
        _navigateIfReady();
        break;
      } else if (state is MoviesError) {
        await Future.delayed(const Duration(milliseconds: 500));
        setState(() => _isDataLoaded = true);
        _navigateIfReady();
        break;
      }
    }
  }

  void _navigateIfReady() {
    if (_isDataLoaded && _isTimerComplete && mounted) {
      context.go('/');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(
              width: 260,
              child: AnimatedBrand(
                fontSize: 34,
                width: 260,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Wade_Wyles',
              style: TextStyle(
                color: Colors.grey[400],
                fontSize: 14,
                letterSpacing: 2,
                fontWeight: FontWeight.w300,
              ),
            ),
            const SizedBox(height: 40),
            const CircularProgressIndicator(
              color: Colors.blue,
              strokeWidth: 2,
            ),
          ],
        ),
      ),
    );
  }
}