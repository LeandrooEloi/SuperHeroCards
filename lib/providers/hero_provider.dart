
import 'package:flutter/material.dart';
import '../data/api/api_service.dart';
import '../data/models/hero_model.dart';

class HeroProvider extends ChangeNotifier {
  final ApiService _api = ApiService();
  List<HeroModel> _heroes = [];
  bool _loading = false;
  Object? _error;

  List<HeroModel> get heroes => _heroes;
  bool get isLoading => _loading;
  Object? get lastError => _error;

  Future<List<HeroModel>> fetchHeroes({bool forceRefresh = false}) async {
    if (_heroes.isNotEmpty && !forceRefresh) return _heroes;
    if (_loading) return _heroes;
    _loading = true;
    _error = null;
    try {
      _heroes = await _api.fetchHeroes(forceRefresh: forceRefresh);
      return _heroes;
    } catch (e) {
      _error = e;
      rethrow;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
