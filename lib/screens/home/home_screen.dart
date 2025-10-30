// lib/screens/home/home_screen.dart
import 'package:flutter/material.dart';

// importe as telas existentes
import '../heroes/heroes_screen.dart';
import '../daily_card/daily_card_screen.dart';
import '../my_cards/my_cards_screen.dart';

// importe a nova tela de batalha local
import '../battle/battle_local_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Widget _menuButton(
      BuildContext context,
      String title,
      VoidCallback onTap,
      IconData icon,
      ) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 48, color: Colors.indigo),
              const SizedBox(height: 8),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('SuperHero Cards')),
      body: GridView.count(
        crossAxisCount: 2,
        padding: const EdgeInsets.all(16),
        children: [
          _menuButton(
            context,
            'Heróis',
                () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const HeroesScreen()),
            ),
            Icons.people_alt,
          ),
          _menuButton(
            context,
            'Card Diário',
                () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const DailyCardScreen()),
            ),
            Icons.star,
          ),
          _menuButton(
            context,
            'Minhas Cartas',
                () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const MyCardsScreen()),
            ),
            Icons.collections,
          ),
          // Botão de batalha local (novo)
          _menuButton(
            context,
            'Batalhar',
                () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const BattleLocalScreen()),
              );
            },
            Icons.sports_martial_arts,
          ),
        ],
      ),
    );
  }
}
