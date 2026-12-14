import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/anime.dart';
import '../services/tenrai_service.dart';
import '../services/watchlist_database.dart';
import '../widgets/anime_poster.dart';

class WatchlistPage extends StatefulWidget {
  const WatchlistPage({super.key, required this.service});

  final TenraiService service;

  @override
  State<WatchlistPage> createState() => _WatchlistPageState();
}

class _WatchlistPageState extends State<WatchlistPage> {
  late final WatchlistDatabase _database;
  late Future<List<Anime>> _anime;
  final _requestedPosterIds = <int>{};
  final _posterUrls = <int, String>{};
  bool _isRemoving = false;

  @override
  void initState() {
    super.initState();
    _database = context.read<WatchlistDatabase>();
    if (_database.isSupported) _anime = _loadAnime();
  }

  Future<List<Anime>> _loadAnime() async {
    final anime = await _database.getAnime();
    if (mounted) unawaited(_loadMissingPosters(anime));
    return anime;
  }

  Future<void> _loadMissingPosters(List<Anime> anime) async {
    final ids = [
      for (final item in anime)
        if ((item.imageUrl?.isEmpty ?? true) &&
            _requestedPosterIds.add(item.id))
          item.id,
    ];

    for (var start = 0; start < ids.length; start += 25) {
      try {
        final posters = await widget.service.fetchPosterUrls(
          ids.skip(start).take(25).toList(),
        );
        await _database.savePosterUrls(posters);
        if (!mounted) return;
        setState(() => _posterUrls.addAll(posters));
      } catch (_) {
        // Watchlist tetap dapat dibaca dari SQLite saat poster gagal dimuat.
        return;
      }
    }
  }

  void _reload() {
    setState(() {
      _anime = _loadAnime();
    });
  }

  Future<bool> _remove(int animeId) async {
    if (_isRemoving) return false;
    setState(() {
      _isRemoving = true;
    });

    try {
      await _database.removeAnime(animeId);
      return true;
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal menghapus anime. Coba lagi.')),
        );
      }
      return false;
    } finally {
      if (mounted) {
        setState(() {
          _isRemoving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_database.isSupported) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Watchlist SQLite tersedia di Android, iOS, dan macOS.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return FutureBuilder<List<Anime>>(
      future: _anime,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Gagal memuat watchlist.'),
                FilledButton(
                  onPressed: _reload,
                  child: const Text('Coba lagi'),
                ),
              ],
            ),
          );
        }

        final anime = snapshot.data ?? const <Anime>[];
        if (anime.isEmpty) {
          return const Center(child: Text('Watchlist masih kosong.'));
        }

        return ListView.builder(
          physics: _isRemoving ? const NeverScrollableScrollPhysics() : null,
          itemCount: anime.length,
          itemBuilder: (context, index) {
            final item = anime[index];
            final colors = Theme.of(context).colorScheme;
            final savedPoster = item.imageUrl;
            return Dismissible(
              key: ValueKey(item.id),
              direction: DismissDirection.endToStart,
              background: Container(
                alignment: AlignmentDirectional.centerEnd,
                padding: const EdgeInsetsDirectional.only(end: 20),
                color: colors.errorContainer,
                child: Icon(
                  Icons.delete_outline,
                  color: colors.onErrorContainer,
                ),
              ),
              confirmDismiss: (_) => _remove(item.id),
              onDismissed: (_) => _reload(),
              child: ListTile(
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: SizedBox(
                    width: 40,
                    height: 52,
                    child: AnimePoster(
                      imageUrl: savedPoster?.isNotEmpty == true
                          ? savedPoster
                          : _posterUrls[item.id],
                    ),
                  ),
                ),
                title: Text(item.title),
                trailing: IconButton(
                  tooltip: 'Hapus dari watchlist',
                  onPressed: _isRemoving
                      ? null
                      : () async {
                          if (await _remove(item.id) && mounted) _reload();
                        },
                  icon: const Icon(Icons.delete_outline),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
