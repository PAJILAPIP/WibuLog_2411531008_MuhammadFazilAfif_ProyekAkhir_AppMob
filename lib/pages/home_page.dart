import 'package:flutter/material.dart';

import '../models/anime.dart';
import '../services/tenrai_service.dart';
import '../widgets/anime_card.dart';
import 'anime_detail_page.dart';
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
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _anime = widget.service.fetchTopAnime();
  }

  Future<void> _refresh() async {
    final request = widget.service.fetchTopAnime();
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
    return FutureBuilder<List<Anime>>(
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
              ? const CustomScrollView(
                  physics: AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(child: Text('Belum ada anime.')),
                    ),
                  ],
                )
              : GridView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 220,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.66,
                  ),
                  itemCount: anime.length,
                  itemBuilder: (context, index) {
                    final item = anime[index];
                    return AnimeCard(
                      anime: item,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => AnimeDetailPage(anime: item),
                          ),
                        );
                      },
                    );
                  },
                ),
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
          _ => const Text('Profil'),
        },
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          _buildCatalog(),
          _selectedIndex == 1 ? const WatchlistPage() : const SizedBox.shrink(),
          ProfilePage(email: widget.email),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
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
            icon: Icon(Icons.person_outline),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
