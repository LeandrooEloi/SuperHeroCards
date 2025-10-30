
import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/models/hero_model.dart';

class DailyCardService {
  static const _kDateKey = 'daily_card_date';
  static const _kHeroIdKey = 'daily_card_hero_id';

  String _dateKey(DateTime dt) {
    final d = DateTime(dt.year, dt.month, dt.day);
    // yyyy-MM-dd para comparar só a data
    return d.toIso8601String().substring(0, 10);
  }

  Future<int?> getSavedHeroIdForToday() async {
    final sp = await SharedPreferences.getInstance();
    final savedDate = sp.getString(_kDateKey);
    final todayKey = _dateKey(DateTime.now());
    if (savedDate == todayKey) {
      return sp.getInt(_kHeroIdKey);
    }
    return null;
  }

  Future<void> saveToday(int heroId) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(_kDateKey, _dateKey(DateTime.now()));
    await sp.setInt(_kHeroIdKey, heroId);
  }

  // Sorteio determinístico por dia (mesmo herói até virar a data)
  Future<int> pickAndSave(List<HeroModel> heroes) async {
    if (heroes.isEmpty) {
      throw Exception('Sem heróis disponíveis');
    }
    final now = DateTime.now();
    final seed = int.parse(
      '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}',
    );
    final rng = Random(seed);
    final picked = heroes[rng.nextInt(heroes.length)];
    await saveToday(picked.id);
    return picked.id;
  }
}
