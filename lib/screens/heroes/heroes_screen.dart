import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import '../../providers/hero_provider.dart';
import '../../providers/card_provider.dart';
import '../../data/models/hero_model.dart';
import '../hero_detail/hero_detail_screen.dart';

class HeroesScreen extends StatefulWidget {
  const HeroesScreen({super.key});
  @override
  State<HeroesScreen> createState() => _HeroesScreenState();
}

class _HeroesScreenState extends State<HeroesScreen> {
  static const _pageSize = 30;
  final PagingController<int, HeroModel> _pagingController =
  PagingController(firstPageKey: 0);

  @override
  void initState() {
    super.initState();
    _pagingController.addPageRequestListener(_fetchPage);
  }

  Future<void> _fetchPage(int pageKey) async {
    final provider = context.read<HeroProvider>();
    final all = await provider.fetchHeroes(); // offline-first
    final newItems = all.skip(pageKey).take(_pageSize).toList();
    final isLast = newItems.length < _pageSize;
    if (isLast) {
      _pagingController.appendLastPage(newItems);
    } else {
      final nextKey = pageKey + newItems.length;
      _pagingController.appendPage(newItems, nextKey);
    }
  }

  @override
  void dispose() {
    _pagingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final heroProvider = context.read<HeroProvider>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Heróis'),
        backgroundColor: Colors.deepPurple,
        actions: [
          IconButton(
            tooltip: 'Atualizar',
            icon: const Icon(Icons.refresh),
            onPressed: () async {
              await heroProvider.fetchHeroes(forceRefresh: true);
              _pagingController.refresh();
            },
          ),
        ],
      ),
      body: PagedListView<int, HeroModel>(
        pagingController: _pagingController,
        padding: const EdgeInsets.all(10),
        builderDelegate: PagedChildBuilderDelegate<HeroModel>(
          itemBuilder: (context, hero, index) {
            final imageUrl = hero.images?['md'] ?? hero.images?['sm'];

            // appearance tipado no model
            final ap = hero.appearance ?? {};
            final race = ap['race'] ?? 'N/D';
            final heightList =
            (ap['height'] is List) ? ap['height'] as List : const [];
            final weightList =
            (ap['weight'] is List) ? ap['weight'] as List : const [];
            final height =
            heightList.isNotEmpty ? '${heightList.first}' : 'N/D';
            final weight =
            weightList.isNotEmpty ? '${weightList.first}' : 'N/D';

            final hasCard = context.watch<CardProvider>().hasCard(hero.id);
            final strength = hero.powerstats?['strength'] ?? 'N/A';
            final speed = hero.powerstats?['speed'] ?? 'N/A';

            return Card(
              margin: const EdgeInsets.symmetric(vertical: 8),
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              child: ListTile(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => HeroDetailScreen(hero: hero),
                    ),
                  );
                },
                leading: CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.grey[300],
                  child: ClipOval(
                    child: imageUrl == null
                        ? const Icon(Icons.person)
                        : CachedNetworkImage(
                      imageUrl: imageUrl,
                      width: 60,
                      height: 60,
                      fit: BoxFit.cover,
                      placeholder: (_, __) =>
                      const CircularProgressIndicator(strokeWidth: 2),
                      errorWidget: (_, __, ___) =>
                      const Icon(Icons.broken_image),
                    ),
                  ),
                ),
                title: Text(
                  hero.name ?? 'Sem nome',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text("Força: $strength | Velocidade: $speed"),
                      Text("Raça: $race"),
                      Text("Altura/Peso: $height • $weight"),
                    ],
                  ),
                ),
                trailing: IconButton(
                  tooltip: hasCard ? 'Remover carta' : 'Guardar carta',
                  icon: Icon(
                    hasCard ? Icons.bookmark_remove : Icons.bookmark_add,
                  ),
                  onPressed: () {
                    final cards = context.read<CardProvider>();
                    if (hasCard) {
                      cards.removeCard(hero.id);
                    } else {
                      cards.addCard(hero);
                    }
                  },
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
