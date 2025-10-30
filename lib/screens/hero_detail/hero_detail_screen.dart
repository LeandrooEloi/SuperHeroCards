import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../data/models/hero_model.dart';

class HeroDetailScreen extends StatelessWidget {
  final HeroModel hero;
  const HeroDetailScreen({super.key, required this.hero});

  int _asInt(dynamic v) {
    if (v is int) return v.clamp(0, 100);
    if (v is String) return int.tryParse(v) ?? 0;
    return 0;
  }

  Widget _statBlock(String label, int value, Color color) {
    final v = value.clamp(0, 100);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(width: 12),
            Text('$v', style: const TextStyle(fontSize: 16)),
          ],
        ),
        const SizedBox(height: 6),
        // Barra linear sem legenda (não estoura layout)
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            minHeight: 10,
            value: v / 100,
            color: color,
            backgroundColor: Colors.grey.shade300,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final images = hero.images ?? {};
    final imageUrl = images['lg'] ?? images['md'] ?? images['sm'];

    final stats = hero.powerstats ?? {};
    final ap = hero.appearance ?? {};
    final gender = ap['gender'] ?? 'N/D';
    final race = ap['race'] ?? 'N/D';
    final heightList = (ap['height'] is List) ? ap['height'] as List : const [];
    final weightList = (ap['weight'] is List) ? ap['weight'] as List : const [];
    final height = heightList.isNotEmpty ? '${heightList.first}' : 'N/D';
    final weight = weightList.isNotEmpty ? '${weightList.first}' : 'N/D';

    return Scaffold(
      appBar: AppBar(
        title: Text(hero.name ?? 'Detalhes'),
        backgroundColor: Colors.deepPurple,
      ),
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
              hero.name ?? 'Desconhecido',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 16),
            Text('Aparência', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text('Gênero: $gender'),
            Text('Raça: $race'),
            Text('Altura: $height'),
            Text('Peso: $weight'),

            const SizedBox(height: 16),
            Text('Atributos', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),

            _statBlock('Inteligência', _asInt(stats['intelligence']), Colors.indigo),
            const SizedBox(height: 14),
            _statBlock('Força', _asInt(stats['strength']), Colors.red),
            const SizedBox(height: 14),
            _statBlock('Velocidade', _asInt(stats['speed']), Colors.orange),
            const SizedBox(height: 14),
            _statBlock('Durabilidade', _asInt(stats['durability']), Colors.teal),
            const SizedBox(height: 14),
            _statBlock('Poder', _asInt(stats['power']), Colors.purple),
            const SizedBox(height: 14),
            _statBlock('Combate', _asInt(stats['combat']), Colors.green),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
