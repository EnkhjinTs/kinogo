import 'dart:async';

import 'package:flutter/material.dart';

import '../models/movie.dart';
import '../services/tmdb_service.dart';
import '../widgets/message_view.dart';
import '../widgets/movie_card.dart';

class SearchTab extends StatefulWidget {
  const SearchTab({super.key, required this.onOpenMovie});

  final void Function(Movie) onOpenMovie;

  @override
  State<SearchTab> createState() => _SearchTabState();
}

class _SearchTabState extends State<SearchTab> {
  final _api = TmdbService();
  Timer? _debounce;

  String _query = '';
  bool _loading = false;
  String? _error;
  List<Movie> _results = [];

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    // Үсэг бүрт API дуудахгүйн тулд бичиж дуусахыг хүлээнэ.
    _debounce = Timer(
      const Duration(milliseconds: 500),
      () => _search(value.trim()),
    );
  }

  Future<void> _search(String query) async {
    setState(() {
      _query = query;
      _error = null;
      _loading = query.isNotEmpty;
      if (query.isEmpty) _results = [];
    });
    if (query.isEmpty) return;

    try {
      final results = await _api.search(query);
      if (!mounted || query != _query) return;
      setState(() => _results = results);
    } catch (e) {
      if (!mounted || query != _query) return;
      setState(() => _error = '$e');
    } finally {
      if (mounted && query == _query) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              onChanged: _onChanged,
              onSubmitted: (value) {
                _debounce?.cancel();
                _search(value.trim());
              },
              textInputAction: TextInputAction.search,
              decoration: const InputDecoration(
                hintText: 'Киноны нэрээр хайх (англиар)',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
        ),
        if (_query.isEmpty)
          const SliverToBoxAdapter(
            child: MessageView(
              icon: Icons.search_rounded,
              message: 'Жишээ нь: Interstellar, Coco, Dune',
            ),
          )
        else if (_loading)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            ),
          )
        else if (_error != null)
          SliverToBoxAdapter(
            child: MessageView(
              icon: Icons.wifi_off_rounded,
              message: _error!,
              onRetry: () => _search(_query),
            ),
          )
        else if (_results.isEmpty)
          const SliverToBoxAdapter(
            child: MessageView(message: 'Тохирох кино олдсонгүй.'),
          )
        else
          MovieGrid(movies: _results, onOpenMovie: widget.onOpenMovie),
      ],
    );
  }
}
