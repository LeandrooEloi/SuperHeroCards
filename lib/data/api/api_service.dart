
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/hero_model.dart';
import '../cache/cache_service.dart';

class ApiService {
  ApiService({http.Client? client, CacheService? cache})
      : _client = client ?? http.Client(),
        _cache = cache ?? CacheService();

  final http.Client _client;
  final CacheService _cache;

  static const String baseUrl = String.fromEnvironment(
    'BASE_URL',
    defaultValue: 'http://192.168.3.107:3000',
  );

  Future<List<HeroModel>> fetchHeroes({bool forceRefresh = false}) async {
    if (forceRefresh) {
      try {
        final fresh = await _fetchFromNetwork();
        return fresh;
      } catch (_) {
        final cached = await _fetchFromCache();
        if (cached != null) return cached;
        rethrow;
      }
    }

    try {
      final fresh = await _fetchFromNetwork();
      return fresh;
    } catch (_) {
      final cached = await _fetchFromCache();
      if (cached != null) return cached;
      rethrow;
    }
  }

  Future<List<HeroModel>> _fetchFromNetwork() async {
    final uri = Uri.parse('$baseUrl/hero');
    final resp = await _client.get(uri).timeout(const Duration(seconds: 12));
    if (resp.statusCode == 200) {
      await _cache.writeHeroesJson(resp.body);
      final List<dynamic> data = jsonDecode(resp.body);
      return data.map((e) => HeroModel.fromJson(e)).toList();
    }
    throw Exception('HTTP ${resp.statusCode}');
  }

  Future<List<HeroModel>?> _fetchFromCache() async {
    final jsonStr = await _cache.readHeroesJson();
    if (jsonStr == null) return null;
    final List<dynamic> data = jsonDecode(jsonStr);
    return data.map((e) => HeroModel.fromJson(e)).toList();
  }
}
