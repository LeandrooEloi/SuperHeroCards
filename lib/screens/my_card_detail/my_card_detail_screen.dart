
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import '../../data/models/hero_model.dart';
import '../../providers/card_provider.dart';

class MyCardDetailScreen extends StatelessWidget {
  final HeroModel hero;
  const MyCardDetailScreen({super.key, required this.hero});

  int _asInt(dynamic v) {
    if (v is int) return v.clamp(0, 100);
    if (v is String) return int.tryParse(v) ?? 0;
    return 0;
  }

  Widget _stat(String label, int v, Color color) {
    final value = v.clamp(0, 100);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("$label: $value"),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            minHeight: 8,
            value: value / 100,
            color: color,
            backgroundColor: Colors.grey.shade300,
          ),
        ),
      ],
    );
  }

  void _confirmAbandonar(BuildContext context) {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.question,
      animType: AnimType.scale,
      title: 'Abandonar carta?',
      desc: 'Essa ação removerá a carta da sua coleção.',
      btnCancelOnPress: () {},
      btnOkOnPress: () {
        final cards = context.read<CardProvider>();
        cards.removeCard(hero.id);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${hero.name ?? 'Herói'} removido das cartas')),
        );
        Navigator.pop(context);
      },
    ).show();
  }

  @override
  Widget build(BuildContext context) {
    final imageUrl = hero.images?['lg'] ?? hero.images?['md'] ?? hero.images?['sm'];
    final stats = hero.powerstats ?? {};
    return Scaffold(
      appBar: AppBar(title: const Text('Detalhes da Carta')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (imageUrl != null)
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 360),
                  child: AspectRatio(
                    aspectRatio: 3 / 4,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: CachedNetworkImage(
                        imageUrl: imageUrl,
                        fit: BoxFit.cover,
                        placeholder: (_, __) =>
                        const Center(child: CircularProgressIndicator()),
                        errorWidget: (_, __, ___) =>
                        const Icon(Icons.broken_image, size: 64),
                      ),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 16),
            Text(
              hero.name ?? 'Sem nome',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            Text('Power stats', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            _stat('Inteligência', _asInt(stats['intelligence']), Colors.indigo),
            const SizedBox(height: 10),
            _stat('Força', _asInt(stats['strength']), Colors.red),
            const SizedBox(height: 10),
            _stat('Velocidade', _asInt(stats['speed']), Colors.orange),
            const SizedBox(height: 10),
            _stat('Durabilidade', _asInt(stats['durability']), Colors.teal),
            const SizedBox(height: 10),
            _stat('Poder', _asInt(stats['power']), Colors.purple),
            const SizedBox(height: 10),
            _stat('Combate', _asInt(stats['combat']), Colors.green),
            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _confirmAbandonar(context),
                icon: const Icon(Icons.delete_outline),
                label: const Text('Abandonar'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
