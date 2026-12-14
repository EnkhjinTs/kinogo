import 'package:flutter/material.dart';

import '../common.dart';
import '../models/movie.dart';
import 'movie_poster.dart';

class MovieCard extends StatelessWidget {
  const MovieCard({super.key, required this.movie, required this.onTap});

  final Movie movie;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: surface,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  MoviePoster(movie: movie),
                  Positioned(
                    top: 8,
                    left: 8,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        child: Text(
                          '★ ${movie.ratingLabel}',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    movie.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    '${movie.year == 0 ? '—' : movie.year} · '
                    '${movie.inPlan ? 'Багц' : 'Түрээс'}',
                    style: const TextStyle(color: accent),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Кинонуудын тор (CustomScrollView дотор ашиглана).
class MovieGrid extends StatelessWidget {
  const MovieGrid({super.key, required this.movies, required this.onOpenMovie});

  final List<Movie> movies;
  final void Function(Movie) onOpenMovie;

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 235,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          mainAxisExtent: 244,
        ),
        delegate: SliverChildBuilderDelegate((context, index) {
          final movie = movies[index];
          return MovieCard(movie: movie, onTap: () => onOpenMovie(movie));
        }, childCount: movies.length),
      ),
    );
  }
}
