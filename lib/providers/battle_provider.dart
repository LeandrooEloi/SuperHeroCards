import 'dart:math';
import 'package:flutter/material.dart';
import '../data/models/hero_model.dart';

class BattleResult {
  final HeroModel me;
  final HeroModel opponent;
  final int myScore;
  final int opponentScore;
  final String outcome; // "win", "lose", "draw"
  const BattleResult({
    required this.me,
    required this.opponent,
    required this.myScore,
    required this.opponentScore,
    required this.outcome,
  });
}

class BattleProvider extends ChangeNotifier {
  final Random _rng = Random();

  int _scoreFromStats(Map<String, dynamic>? stats) {
    final s = (stats?['strength'] ?? 0) as int? ?? int.tryParse('${stats?['strength']}') ?? 0;
    final sp = (stats?['speed'] ?? 0) as int? ?? int.tryParse('${stats?['speed']}') ?? 0;
    final p = (stats?['power'] ?? 0) as int? ?? int.tryParse('${stats?['power']}') ?? 0;
    final c = (stats?['combat'] ?? 0) as int? ?? int.tryParse('${stats?['combat']}') ?? 0;
    // pesos simples
    return (2 * s) + (2 * p) + sp + c + _rng.nextInt(6); // sorte de 0-5
  }

  BattleResult fight(HeroModel me, HeroModel opponent) {
    final myScore = _scoreFromStats(me.powerstats);
    final opponentScore = _scoreFromStats(opponent.powerstats);
    String outcome = 'draw';
    if (myScore > opponentScore) outcome = 'win';
    if (myScore < opponentScore) outcome = 'lose';
    final result = BattleResult(
      me: me,
      opponent: opponent,
      myScore: myScore,
      opponentScore: opponentScore,
      outcome: outcome,
    );
    notifyListeners();
    return result;
  }
}
