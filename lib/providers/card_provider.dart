import 'package:flutter/material.dart';
import '../data/models/hero_model.dart';

class CardProvider extends ChangeNotifier {
  final Map<int, HeroModel> _cards = {};

  List<HeroModel> get cards => _cards.values.toList(growable: false);
  bool hasCard(int id) => _cards.containsKey(id);

  void addCard(HeroModel hero) {
    _cards[hero.id] = hero;
    notifyListeners();
  }

  void removeCard(int id) {
    _cards.remove(id);
    notifyListeners();
  }

  void clear() {
    _cards.clear();
    notifyListeners();
  }
}
