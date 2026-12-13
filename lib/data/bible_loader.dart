import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;

class BibleData {
  final Map<String, Map<int, Map<int, String>>> books;
  late final List<String> _bookNames = books.keys.toList()..sort();
  final Map<String, List<int>> _chaptersCache = {};
  final Map<String, Map<int, String>> _versesCache = {};

  BibleData(this.books);

  List<String> get bookNames => _bookNames;

  List<int> chaptersOf(String book) {
    return _chaptersCache.putIfAbsent(book, () {
      return (books[book] ?? {}).keys.toList()..sort();
    });
  }

  Map<int, String> versesOf(String book, int chapter) {
    final cacheKey = '$book|$chapter';
    return _versesCache.putIfAbsent(cacheKey, () {
      final ch = books[book]?[chapter] ?? {};
      final keys = ch.keys.toList()..sort();
      return {for (final k in keys) k: ch[k]!};
    });
  }
}

class BibleLoader {
  static final Map<String, Future<BibleData>> _assetCache = {};

  static Future<BibleData> loadFromAssets(String assetPath) async {
    final cached = _assetCache[assetPath];
    if (cached != null) return cached;

    final future = _loadFromAssets(assetPath);
    _assetCache[assetPath] = future;

    try {
      return await future;
    } catch (_) {
      _assetCache.remove(assetPath);
      rethrow;
    }
  }

  static Future<BibleData> _loadFromAssets(String assetPath) async {
    final jsonString = await rootBundle.loadString(assetPath);
    final books = await compute(_parseBibleJson, jsonString);
    return BibleData(books);
  }
}

// Função top-level (necessário pro compute)
Map<String, Map<int, Map<int, String>>> _parseBibleJson(String jsonString) {
  final List<dynamic> raw = jsonDecode(jsonString);

  final Map<String, Map<int, Map<int, String>>> books = {};

  for (final book in raw) {
    final String abbrev = (book['abbrev'] ?? '').toString();
    final List<dynamic> chaptersRaw = (book['chapters'] ?? []) as List<dynamic>;

    final Map<int, Map<int, String>> chapters = {};

    for (int i = 0; i < chaptersRaw.length; i++) {
      final chapterNumber = i + 1;
      final List<dynamic> versesRaw = chaptersRaw[i] as List<dynamic>;

      final Map<int, String> verses = {};
      for (int j = 0; j < versesRaw.length; j++) {
        final verseNumber = j + 1;
        verses[verseNumber] = versesRaw[j].toString();
      }
      chapters[chapterNumber] = verses;
    }

    books[abbrev.toUpperCase()] = chapters;
  }

  return books;
}
