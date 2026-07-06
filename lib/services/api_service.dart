import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../models/movie_model.dart';
import '../models/tv_show_model.dart';

class ApiService {
  static const String baseUrl = 'https://api.themoviedb.org/3';
  final String apiKey = dotenv.env['TMDB_API_KEY'] ?? '';

  // -------------------- MOVIES --------------------
  Future<List<Movie>> getPopularMovies({int page = 1}) async {
    final response = await http.get(
      Uri.parse('$baseUrl/movie/popular?api_key=$apiKey&page=$page'),
    );
    return _handleMovieResponse(response);
  }

  Future<List<Movie>> searchMovies(String query) async {
    final response = await http.get(
      Uri.parse('$baseUrl/search/movie?api_key=$apiKey&query=$query&include_adult=true'),
    );
    return _handleMovieResponse(response);
  }

  Future<List<Movie>> searchMoviesWithPages(String query, {int maxPages = 3}) async {
    List<Movie> allMovies = [];
    for (int page = 1; page <= maxPages; page++) {
      final response = await http.get(
        Uri.parse('$baseUrl/search/movie?api_key=$apiKey&query=$query&page=$page&include_adult=true'),
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List results = data['results'];
        if (results.isEmpty) break;
        allMovies.addAll(results.map((json) => Movie.fromJson(json)).toList());
      } else {
        break;
      }
    }
    return allMovies;
  }

  Future<List<Movie>> getAnimationMovies({int page = 1}) async {
    final response = await http.get(
      Uri.parse('$baseUrl/discover/movie?api_key=$apiKey&with_genres=16&sort_by=popularity.desc&page=$page'),
    );
    return _handleMovieResponse(response);
  }

  Future<Movie> getMovieDetails(int id) async {
    final response = await http.get(
      Uri.parse('$baseUrl/movie/$id?api_key=$apiKey'),
    );
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return Movie.fromJson(data);
    } else {
      throw Exception('Failed to load movie details');
    }
  }

  // -------------------- TV SHOWS --------------------
  Future<List<TvShow>> searchTVShows(String query) async {
    final response = await http.get(
      Uri.parse('$baseUrl/search/tv?api_key=$apiKey&query=$query&include_adult=true'),
    );
    return _handleTvResponse(response);
  }

  Future<List<TvShow>> searchTVShowsWithPages(String query, {int maxPages = 3}) async {
    List<TvShow> allShows = [];
    for (int page = 1; page <= maxPages; page++) {
      final response = await http.get(
        Uri.parse('$baseUrl/search/tv?api_key=$apiKey&query=$query&page=$page&include_adult=true'),
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List results = data['results'];
        if (results.isEmpty) break;
        allShows.addAll(results.map((json) => TvShow.fromJson(json)).toList());
      } else {
        break;
      }
    }
    return allShows;
  }

  Future<TvShow> getTVShowDetails(int id) async {
    final response = await http.get(
      Uri.parse('$baseUrl/tv/$id?api_key=$apiKey'),
    );
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return TvShow.fromDetailJson(data);
    } else {
      throw Exception('Failed to load TV show details');
    }
  }

  Future<List<Season>> getTVSeasons(int tvId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/tv/$tvId?api_key=$apiKey'),
    );
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final List seasons = data['seasons'] ?? [];
      return seasons.map((s) => Season.fromJson(s)).toList();
    } else {
      throw Exception('Failed to load seasons');
    }
  }

  // -------------------- SIMILAR CONTENT --------------------
  Future<List<Movie>> getSimilarMovies(int movieId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/movie/$movieId/similar?api_key=$apiKey'),
    );
    return _handleMovieResponse(response);
  }

  Future<List<TvShow>> getSimilarTVShows(int tvId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/tv/$tvId/similar?api_key=$apiKey'),
    );
    return _handleTvResponse(response);
  }

  // -------------------- HELPERS --------------------
  List<Movie> _handleMovieResponse(http.Response response) {
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final List results = data['results'];
      return results.map((json) => Movie.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load movies');
    }
  }

  List<TvShow> _handleTvResponse(http.Response response) {
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final List results = data['results'];
      return results.map((json) => TvShow.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load TV shows');
    }
  }
}