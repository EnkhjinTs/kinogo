import 'movie.dart';

/// Түрээсэлсэн кино, дуусах хугацаатай нь.
class Rental {
  const Rental(this.movie, this.until);

  final Movie movie;
  final DateTime until;
}
