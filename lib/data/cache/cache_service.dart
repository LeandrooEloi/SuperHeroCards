
import 'dart:io';
import 'package:path_provider/path_provider.dart';

class CacheService {
  static const _fileName = 'heroes_cache.json';

  Future<File> _file() async {
    // Documents/Application Support: diretório persistente do app
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/$_fileName');
  }

  Future<void> writeHeroesJson(String json) async {
    final file = await _file();
    await file.writeAsString(json, flush: true);
  }

  Future<String?> readHeroesJson() async {
    try {
      final file = await _file();
      if (await file.exists()) {
        return await file.readAsString();
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<void> clear() async {
    final file = await _file();
    if (await file.exists()) {
      await file.delete();
    }
  }
}
