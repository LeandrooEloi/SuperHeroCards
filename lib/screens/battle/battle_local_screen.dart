import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../providers/card_provider.dart';
import '../../data/models/hero_model.dart';

class BattleLocalScreen extends StatefulWidget {
  const BattleLocalScreen({super.key});

  @override
  State<BattleLocalScreen> createState() => _BattleLocalScreenState();
}

class _BattleLocalScreenState extends State<BattleLocalScreen> {
  final _rng = Random();
  late List<HeroModel> _deck;   // fila embaralhada das suas cartas
  int _index = 0;               // posição atual
  String? _pickedAttr;          // atributo escolhido no round
  int _wins = 0;
  int _losses = 0;
  int _draws = 0;

  @override
  void initState() {
    super.initState();
    final cards = context.read<CardProvider>().cards.toList();
    cards.shuffle(_rng); // embaralhamento local [web:422]
    _deck = cards;
  }

  void _pickAttr(String attr) {
    setState(() => _pickedAttr = attr);
  }

  void _nextRound(String result) {

    setState(() {
      if (result == 'win') _wins++;
      if (result == 'lose') _losses++;
      if (result == 'draw') _draws++;
      _pickedAttr = null;
      _index++;
    });
  }

  int _asInt(dynamic v) {
    if (v is int) return v.clamp(0, 100);
    if (v is String) return int.tryParse(v) ?? 0;
    return 0;
  }

  Widget _statPill(String label, int value, String key) {
    final selected = _pickedAttr == key;
    return InkWell(
      onTap: () => _pickAttr(key),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        decoration: BoxDecoration(
          color: selected ? Colors.deepPurple.withOpacity(0.12) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? Colors.deepPurple : Colors.grey.shade300,
          ),
        ),
        child: Row(
          children: [
            Expanded(child: Text('$label: $value')),
            if (selected)
              const Icon(Icons.check_circle, color: Colors.deepPurple),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_deck.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Batalhar')),
        body: const Center(
          child: Text('Você não tem cartas salvas. Obtenha cartas para jogar.'),
        ),
      );
    }

    final finished = _index >= _deck.length;
    if (finished) {
      return Scaffold(
        appBar: AppBar(title: const Text('Batalhar')),
        body: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.emoji_events, size: 72, color: Colors.amber),
                const SizedBox(height: 16),
                Text('Partida finalizada',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 12),
                Text('Vitórias: $_wins  •  Derrotas: $_losses  •  Empates: $_draws'),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () {
                    setState(() {
                      _deck.shuffle(_rng);
                      _index = 0;
                      _wins = 0;
                      _losses = 0;
                      _draws = 0;
                      _pickedAttr = null;
                    });
                  },
                  icon: const Icon(Icons.replay),
                  label: const Text('Jogar novamente'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final hero = _deck[_index];
    final img = hero.images?['md'] ?? hero.images?['sm'];
    final stats = hero.powerstats ?? {};
    final intelligence = _asInt(stats['intelligence']);
    final strength = _asInt(stats['strength']);
    final speed = _asInt(stats['speed']);
    final durability = _asInt(stats['durability']);
    final power = _asInt(stats['power']);
    final combat = _asInt(stats['combat']);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Batalhar'),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Center(child: Text('${_index + 1}/${_deck.length}')),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Carta atual
            if (img != null)
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 360),
                  child: AspectRatio(
                    aspectRatio: 3 / 4,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: CachedNetworkImage(
                        imageUrl: img,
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

            // Escolha do atributo
            Text('Escolha um atributo para comparar',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            _statPill('Inteligência', intelligence, 'intelligence'),
            const SizedBox(height: 8),
            _statPill('Força', strength, 'strength'),
            const SizedBox(height: 8),
            _statPill('Velocidade', speed, 'speed'),
            const SizedBox(height: 8),
            _statPill('Durabilidade', durability, 'durability'),
            const SizedBox(height: 8),
            _statPill('Poder', power, 'power'),
            const SizedBox(height: 8),
            _statPill('Combate', combat, 'combat'),
            const SizedBox(height: 20),


            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _pickedAttr == null ? null : () => _nextRound('win'),
                    child: const Text('Ganhei!'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: _pickedAttr == null ? null : () => _nextRound('lose'),
                    child: const Text('Perdi'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextButton(
                    onPressed: _pickedAttr == null ? null : () => _nextRound('draw'),
                    child: const Text('Empate'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (_pickedAttr == null)
              const Text(
                'Selecione um atributo para habilitar os botões do round.',
                style: TextStyle(color: Colors.grey),
              ),
            const SizedBox(height: 20),

            // Placar parcial
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Chip(
                  avatar: const Icon(Icons.thumb_up, color: Colors.white, size: 18),
                  label: Text('$_wins'),
                  backgroundColor: Colors.green,
                  labelStyle: const TextStyle(color: Colors.white),
                ),
                const SizedBox(width: 8),
                Chip(
                  avatar: const Icon(Icons.sentiment_neutral,
                      color: Colors.white, size: 18),
                  label: Text('$_draws'),
                  backgroundColor: Colors.blueGrey,
                  labelStyle: const TextStyle(color: Colors.white),
                ),
                const SizedBox(width: 8),
                Chip(
                  avatar:
                  const Icon(Icons.thumb_down, color: Colors.white, size: 18),
                  label: Text('$_losses'),
                  backgroundColor: Colors.redAccent,
                  labelStyle: const TextStyle(color: Colors.white),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
