
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../providers/hero_provider.dart';
import '../../providers/card_provider.dart';
import '../../data/models/hero_model.dart';
import '../../data/local/daily_card_service.dart';

class DailyCardScreen extends StatefulWidget {
  const DailyCardScreen({super.key});
  @override
  State<DailyCardScreen> createState() => _DailyCardScreenState();
}

class _DailyCardScreenState extends State<DailyCardScreen> {
  final _service = DailyCardService();
  HeroModel? _hero;
  bool _loading = true;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    try {
      final provider = context.read<HeroProvider>();
      final heroes = await provider.fetchHeroes(); // offline-first
      final savedId = await _service.getSavedHeroIdForToday();
      int heroId;
      if (savedId != null) {
        heroId = savedId;
      } else {
        heroId = await _service.pickAndSave(heroes);
      }
      final h = heroes.firstWhere((e) => e.id == heroId, orElse: () => heroes.first);
      if (!mounted) return;
      setState(() {
        _hero = h;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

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

  Future<void> _obter() async {
    final hero = _hero;
    if (hero == null) return;
    final cards = context.read<CardProvider>();
    if (cards.cards.length >= 15) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Limite de 15 cartas atingido')),
      );
      return;
    }
    if (!cards.hasCard(hero.id)) {
      cards.addCard(hero);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${hero.name ?? 'Herói'} adicionado às cartas')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Este herói já está em suas cartas')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Card Diário')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    if (_error != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Card Diário')),
        body: Center(child: Text('Erro: $_error')),
      );
    }

    final hero = _hero!;
    final imageUrl = hero.images?['lg'] ?? hero.images?['md'] ?? hero.images?['sm'];
    final stats = hero.powerstats ?? {};

    return Scaffold(
      appBar: AppBar(title: const Text('Card Diário')),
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
              child: ElevatedButton(
                onPressed: _obter,
                child: const Text('Obter'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
