import 'package:flutter/material.dart';

import '../common.dart';
import '../models/movie.dart';
import '../services/tmdb_service.dart';
import '../widgets/message_view.dart';
import '../widgets/movie_card.dart';
import '../widgets/movie_poster.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key, required this.onOpenMovie});

  final void Function(Movie) onOpenMovie;

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  final _api = TmdbService();

  List<Movie> _top = [];
  List<Movie> _movies = [];
  int _page = 1;
  int? _genreId;

  bool _loading = true;
  bool _loadingMore = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<List<Movie>> _fetch(int page) {
    final genre = _genreId;
    return genre == null
        ? _api.popular(page: page)
        : _api.byGenre(genre, page: page);
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final results = await Future.wait([_api.topRated(), _fetch(1)]);
      if (!mounted) return;
      setState(() {
        _top = results[0];
        _movies = results[1];
        _page = 1;
      });
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _selectGenre(int? id) async {
    setState(() {
      _genreId = id;
      _movies = [];
      _loadingMore = true;
      _error = null;
    });
    try {
      final list = await _fetch(1);
      if (!mounted || _genreId != id) return;
      setState(() {
        _movies = list;
        _page = 1;
      });
    } catch (e) {
      if (mounted && _genreId == id) setState(() => _error = '$e');
    } finally {
      if (mounted && _genreId == id) setState(() => _loadingMore = false);
    }
  }

  Future<void> _more() async {
    final genre = _genreId;
    setState(() => _loadingMore = true);
    try {
      final list = await _fetch(_page + 1);
      if (!mounted || _genreId != genre) return;
      setState(() {
        _movies = [..._movies, ...list];
        _page++;
      });
    } catch (e) {
      if (mounted) notify(context, '$e');
    } finally {
      if (mounted && _genreId == genre) setState(() => _loadingMore = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());

    if (_error != null && _top.isEmpty && _movies.isEmpty) {
      return Center(
        child: MessageView(
          icon: Icons.wifi_off_rounded,
          message: _error!,
          onRetry: () {
            setState(() => _loading = true);
            _load();
          },
        ),
      );
    }

    final featured = _top.isNotEmpty ? _top.first : null;
    final genreTitle = _genreId == null
        ? 'Алдартай кино'
        : genreNames[_genreId]?.$1 ?? 'Кино';

    return RefreshIndicator(
      onRefresh: _load,
      child: CustomScrollView(
        key: const PageStorageKey('home'),
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (featured != null) _Featured(
                    movie: featured,
                    onOpen: () => widget.onOpenMovie(featured),
                  ),
                  const SizedBox(height: 24),
                  heading(context, 'Киноны төрөл'),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 40,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        _chip('Бүгд', null),
                        for (final entry in genreNames.entries)
                          _chip(entry.value.$1, entry.key),
                      ],
                    ),
                  ),
                  if (_genreId == null && _top.length > 1) ...[
                    const SizedBox(height: 24),
                    heading(context, 'Өндөр үнэлгээтэй'),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 210,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: _top.length - 1,
                        separatorBuilder: (_, _) => const SizedBox(width: 12),
                        itemBuilder: (context, index) {
                          final movie = _top[index + 1];
                          return SizedBox(
                            width: 132,
                            child: MovieCard(
                              movie: movie,
                              onTap: () => widget.onOpenMovie(movie),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  heading(context, genreTitle),
                ],
              ),
            ),
          ),
          if (_error != null && _movies.isEmpty)
            SliverToBoxAdapter(
              child: MessageView(
                message: _error!,
                onRetry: () => _selectGenre(_genreId),
              ),
            ),
          MovieGrid(movies: _movies, onOpenMovie: widget.onOpenMovie),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              child: _loadingMore
                  ? const Center(child: CircularProgressIndicator())
                  : _movies.isEmpty
                  ? const SizedBox.shrink()
                  : OutlinedButton(
                      onPressed: _more,
                      child: const Text('Цааш үзэх'),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String label, int? id) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: _genreId == id,
        onSelected: (_) {
          if (_genreId != id) _selectGenre(id);
        },
      ),
    );
  }
}

class _Featured extends StatelessWidget {
  const _Featured({required this.movie, required this.onOpen});

  final Movie movie;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: SizedBox(
        height: 240,
        child: Stack(
          fit: StackFit.expand,
          children: [
            MoviePoster(movie: movie),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, background],
                ),
              ),
            ),
            Positioned(
              left: 20,
              right: 20,
              bottom: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Онцлох кино', style: TextStyle(color: accent)),
                  Text(
                    movie.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 8),
                  FilledButton(
                    onPressed: onOpen,
                    child: const Text('Дэлгэрэнгүй'),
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
