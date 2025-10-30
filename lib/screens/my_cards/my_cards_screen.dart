
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../providers/card_provider.dart';
import '../my_card_detail/my_card_detail_screen.dart';

class MyCardsScreen extends StatelessWidget {
  const MyCardsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cards = context.watch<CardProvider>().cards;
    return Scaffold(
      appBar: AppBar(title: const Text('Minhas Cartas')),
      body: cards.isEmpty
          ? const Center(child: Text('Nenhuma carta guardada.'))
          : GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: .7,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: cards.length,
        itemBuilder: (_, i) {
          final hero = cards[i];
          final imageUrl = hero.images?['md'] ?? hero.images?['sm'];
          return InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => MyCardDetailScreen(hero: hero),
                ),
              );
            }, // navegação com envio de dados
            child: Card(
              child: Column(
                children: [
                  if (imageUrl != null)
                    CachedNetworkImage(
                      imageUrl: imageUrl,
                      height: 160,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => const SizedBox(
                        height: 160,
                        child: Center(
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                      errorWidget: (_, __, ___) =>
                      const Icon(Icons.broken_image),
                    ),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text(
                      hero.name ?? 'Sem nome',
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
