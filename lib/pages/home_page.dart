import 'dart:async';

import 'package:flutter/material.dart';

import '../models/anime.dart';
import '../services/tenrai_service.dart';
import '../widgets/anime_grid.dart';
import 'favorite_page.dart';
import 'profile_page.dart';
import 'watchlist_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.service, required this.email});

  final TenraiService service;
  final String? email;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<List<Anime>> _anime;
  final _searchController = TextEditingController();
  Timer? _searchTimer;
  String _query = '';
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _anime = widget.service.fetchTopAnime();
  }

  @override
  void dispose() {
    _searchTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<List<Anime>> _fetchAnime() {
    return _query.isEmpty
        ? widget.service.fetchTopAnime()
        : widget.service.searchAnime(_query);
  }

  void _scheduleSearch(String text) {
    _searchTimer?.cancel();
    if (text.trim().isEmpty) {
      _search(text);
      return;
    }
    _searchTimer = Timer(
      const Duration(milliseconds: 450),
      () => _search(text),
    );
  }

  void _search(String text) {
    _searchTimer?.cancel();
    final query = text.trim();
    if (query == _query) return;

    setState(() {
      _query = query;
      _anime = _fetchAnime();
    });
  }

  Future<void> _refresh() async {
    final request = _fetchAnime();
    setState(() {
      _anime = request;
    });

    try {
      await request;
    } catch (_) {
      // FutureBuilder menampilkan error dari Future yang sama.
    }
  }

  Widget _buildCatalog() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: TextField(
            controller: _searchController,
            textInputAction: TextInputAction.search,
            onChanged: _scheduleSearch,
            onSubmitted: _search,
            decoration: InputDecoration(
              labelText: 'Cari anime',
              prefixIcon: const Icon(Icons.search),
              border: const OutlineInputBorder(),
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Hapus pencarian',
                      onPressed: () {
                        _searchController.clear();
                        _search('');
                      },
                      icon: const Icon(Icons.clear),
                    ),
            ),
          ),
        ),
        Expanded(child: _buildResults()),
      ],
    );
  }

  Widget _buildResults() {
    return FutureBuilder<List<Anime>>(
      key: ValueKey(_query),
      future: _anime,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done &&
            !snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(semanticsLabel: 'Memuat anime'),
          );
        }

        final error = snapshot.error;
        if (error != null) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    error is TenraiException
                        ? error.message
                        : 'Gagal memuat anime.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: _refresh,
                    child: const Text('Coba lagi'),
                  ),
                ],
              ),
            ),
          );
        }

        final anime = snapshot.data ?? const <Anime>[];
        return RefreshIndicator(
          onRefresh: _refresh,
          child: anime.isEmpty
              ? CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Text(
                          _query.isEmpty
                              ? 'Belum ada anime.'
                              : 'Anime tidak ditemukan.',
                        ),
                      ),
                    ),
                  ],
                )
              : AnimeGrid(anime: anime),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: switch (_selectedIndex) {
          0 => Row(
            children: [
              Image.asset('assets/images/logo.png', width: 32, height: 32),
              const SizedBox(width: 12),
              const Flexible(
                child: Text('WibuLog 1008', overflow: TextOverflow.ellipsis),
              ),
            ],
          ),
          1 => const Text('Watchlist'),
          2 => const Text('Favorit'),
          _ => const Text('Profil'),
        },
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          HeroMode(enabled: _selectedIndex == 0, child: _buildCatalog()),
          _selectedIndex == 1
              ? WatchlistPage(service: widget.service)
              : const SizedBox.shrink(),
          const FavoritePage(),
          ProfilePage(email: widget.email),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          if (index != _selectedIndex) FocusScope.of(context).unfocus();
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmark_outline),
            label: 'Watchlist',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border),
            label: 'Favorit',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
