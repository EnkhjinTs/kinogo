import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/env.dart';
import '../models/movie.dart';

class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// The Movie Database (TMDB) API.
/// https://developer.themoviedb.org/reference/intro/getting-started
class TmdbService {
  TmdbService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<Map<String, dynamic>> _get(
    String path, [
    Map<String, String> params = const {},
  ]) async {
    if (Env.tmdbApiKey.isEmpty) {
      throw const ApiException(
        'TMDB API key олдсонгүй. env.json файлаа шалгаад '
        '--dart-define-from-file=env.json-оор ажиллуулна уу.',
      );
    }

    final uri = Uri.https('api.themoviedb.org', '/3$path', {
      'api_key': Env.tmdbApiKey,
      'language': 'en-US',
      ...params,
    });

    final http.Response res;
    try {
      res = await _client.get(uri).timeout(const Duration(seconds: 15));
    } catch (_) {
      throw const ApiException('Интернэт холболтоо шалгана уу.');
    }

    if (res.statusCode == 401) {
      throw const ApiException('TMDB API key буруу байна.');
    }
    if (res.statusCode != 200) {
      throw ApiException('TMDB алдаа буцаалаа (${res.statusCode}).');
    }
    return jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
  }

  Future<List<Movie>> _list(
    String path, [
    Map<String, String> params = const {},
  ]) async {
    final data = await _get(path, params);
    return ((data['results'] as List<dynamic>?) ?? [])
        .map((e) => Movie.fromTmdb(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<Movie>> popular({int page = 1}) =>
      _list('/movie/popular', {'page': '$page'});

  Future<List<Movie>> topRated() => _list('/movie/top_rated');

  Future<List<Movie>> nowPlaying() => _list('/movie/now_playing');

  /// Тухайн төрлийн кинонууд, алдартай нь эхэндээ.
  Future<List<Movie>> byGenre(int genreId, {int page = 1}) =>
      _list('/discover/movie', {
        'with_genres': '$genreId',
        'sort_by': 'popularity.desc',
        'include_adult': 'false',
        'page': '$page',
      });

  Future<List<Movie>> search(String query) =>
      _list('/search/movie', {'query': query, 'include_adult': 'false'});

  Future<MovieDetails> details(int tmdbId) async {
    final data = await _get('/movie/$tmdbId', {'append_to_response': 'videos'});

    final genres = ((data['genres'] as List<dynamic>?) ?? [])
        .map((g) => (g as Map<String, dynamic>)['id'] as int)
        .map((id) => genreNames[id]?.$1)
        .whereType<String>()
        .toList();

    final videos = ((data['videos']?['results'] as List<dynamic>?) ?? [])
        .cast<Map<String, dynamic>>()
        .where((v) => v['site'] == 'YouTube')
        .toList();
    final trailers = videos.where((v) => v['type'] == 'Trailer').toList();
    final video = trailers.isNotEmpty
        ? trailers.first
        : (videos.isNotEmpty ? videos.first : null);

    return MovieDetails(
      genres: genres,
      runtime: (data['runtime'] as num?)?.toInt(),
      trailerKey: video?['key'] as String?,
    );
  }
}
