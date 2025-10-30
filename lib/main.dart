import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'screens/home/home_screen.dart';
import 'screens/heroes/heroes_screen.dart';
import 'screens/daily_card/daily_card_screen.dart';
import 'screens/my_cards/my_cards_screen.dart';

import 'providers/hero_provider.dart';
import 'providers/card_provider.dart';
import 'providers/battle_provider.dart';

import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => HeroProvider()),
        ChangeNotifierProvider(create: (_) => CardProvider()),
        ChangeNotifierProvider(create: (_) => BattleProvider()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'SuperHero Cards',
        theme: AppTheme.lightTheme,
        initialRoute: '/',
        routes: {
          '/': (context) => const HomeScreen(),
          '/heroes': (context) => const HeroesScreen(),
          '/daily': (context) => const DailyCardScreen(),
          '/cards': (context) => const MyCardsScreen(),
          // BattleScreen é acessada via MaterialPageRoute com argumento
        },
      ),
    );
  }
}
