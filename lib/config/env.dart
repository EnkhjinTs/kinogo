/// Түлхүүр, хаягуудыг кодонд бичихгүй. env.json-оос уншина:
///   flutter run --dart-define-from-file=env.json
class Env {
  /// https://www.themoviedb.org → Settings → API → API Key (v3)
  static const tmdbApiKey = String.fromEnvironment('TMDB_API_KEY');

  /// Манай Node.js Movie API (BED411). Android эмуляторт компьютерийн
  /// localhost нь 10.0.2.2 байдаг. Жинхэнэ утсаар бол компьютерийн IP-г бичнэ.
  static const movieApiUrl = String.fromEnvironment(
    'MOVIE_API_URL',
    defaultValue: 'http://10.0.2.2:5000',
  );
}
