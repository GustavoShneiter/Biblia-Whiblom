import 'dart:math';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'app_theme.dart';
import 'theme_art.dart';
import '../data/bible_loader.dart';
import 'reader_page.dart';

class DailyVerseCard extends StatefulWidget {
  const DailyVerseCard({super.key});

  @override
  State<DailyVerseCard> createState() => _DailyVerseCardState();
}

class _DailyVerseCardState extends State<DailyVerseCard> {
  late final Box settings;

  final List<Map<String, String>> _verses = const [
    {'ref': 'Salmo 23:1', 'text': 'O Senhor é o meu pastor; nada me faltará.'},
    {
      'ref': 'Provérbios 3:5',
      'text':
          'Confie no Senhor de todo o seu coração e não se apoie em seu próprio entendimento.'
    },
    {
      'ref': 'Filipenses 4:6',
      'text':
          'Não andem ansiosos por coisa alguma, mas em tudo apresentem seus pedidos a Deus.'
    },
    {
      'ref': 'João 3:16',
      'text': 'Porque Deus tanto amou o mundo que deu o seu Filho Unigênito...'
    },
    {
      'ref': 'Isaías 41:10',
      'text':
          'Não temas, porque eu sou contigo; não te assombres, porque eu sou o teu Deus.'
    },
    {
      'ref': 'Mateus 11:28',
      'text':
          'Venham a mim todos os que estão cansados e sobrecarregados, e eu lhes darei descanso.'
    },
  ];

  // ⚠️ Ajuste a extensão se suas imagens forem PNG:
  // Ex: 'assets/daily/1.png'
  final List<String> _photos = const [
    'assets/daily/1.jpg',
    'assets/daily/2.jpg',
    'assets/daily/3.jpg',
    'assets/daily/4.jpg',
  ];

  int _verseIndex = 0;
  int _photoIndex = 0;

  @override
  void initState() {
    super.initState();
    settings = Hive.box('settings');
    _loadOrGenerateDaily();
  }

  void _loadOrGenerateDaily() {
    final now = DateTime.now();
    final todayKey = '${now.year}-${now.month}-${now.day}';

    final savedDay = settings.get('daily_day_key');
    final savedVerse = settings.get('daily_verse_index');
    final savedPhoto = settings.get('daily_photo_index');

    if (savedDay == todayKey &&
        savedVerse is int &&
        savedPhoto is int &&
        savedVerse >= 0 &&
        savedVerse < _verses.length &&
        savedPhoto >= 0 &&
        savedPhoto < _photos.length) {
      _verseIndex = savedVerse;
      _photoIndex = savedPhoto;
      return;
    }

    final rng = Random();
    _verseIndex = rng.nextInt(_verses.length);
    _photoIndex = rng.nextInt(_photos.length);

    settings.put('daily_day_key', todayKey);
    settings.put('daily_verse_index', _verseIndex);
    settings.put('daily_photo_index', _photoIndex);
  }

  @override
  Widget build(BuildContext context) {
    final key = AppTheme.keyOf(context);
    final ink =
        key == AppTheme.adventure ? const Color(0xFFFFF8E8) : AppTheme.ink(key);
    final verse = _verses[_verseIndex];
    if ([AppTheme.classic, AppTheme.editorial, AppTheme.reading]
        .contains(key)) {
      final editorial = key == AppTheme.editorial;
      final fg = editorial
          ? const Color(0xFFFFF6E9)
          : Theme.of(context).colorScheme.onSurface;
      final content = Padding(
          padding: const EdgeInsets.all(16),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Verso do dia',
                style: TextStyle(color: fg, fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            Text(verse['text']!,
                style: TextStyle(
                    color: fg,
                    fontSize: 26,
                    height: 1.25,
                    fontWeight: FontWeight.w700,
                    fontFamily: key == AppTheme.classic ? 'serif' : null)),
            const SizedBox(height: 16),
            Wrap(
                spacing: 12,
                runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(verse['ref']!,
                      style: TextStyle(color: fg, fontWeight: FontWeight.w600)),
                  TextButton.icon(
                      onPressed: () => _readChapter(context),
                      icon: const Icon(Icons.arrow_forward),
                      label: const Text('Ler capítulo'),
                      style: TextButton.styleFrom(foregroundColor: fg)),
                ]),
          ]));
      if (editorial)
        return ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Stack(children: [
              const Positioned.fill(
                  child: ThemeArt(themeKey: AppTheme.classic)),
              Positioned.fill(
                  child:
                      ColoredBox(color: Colors.black.withValues(alpha: .68))),
              content,
            ]));
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (key == AppTheme.classic)
          const ClipRRect(
              borderRadius: BorderRadius.all(Radius.circular(18)),
              child: SizedBox(
                  height: 180, child: ThemeArt(themeKey: AppTheme.classic))),
        Container(
            decoration: BoxDecoration(
                color: key == AppTheme.reading
                    ? Theme.of(context).colorScheme.surfaceContainerHighest
                    : null,
                borderRadius: BorderRadius.circular(20)),
            child: content),
      ]);
    }
    return Container(
        decoration: BoxDecoration(
            color: AppTheme.hero(key), borderRadius: BorderRadius.circular(22)),
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Verso do dia',
              style: TextStyle(
                  color: ink, fontSize: 13, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
            Expanded(
                flex: 6,
                child: Text(verse['text']!,
                    style: TextStyle(
                        color: ink,
                        fontSize: 23,
                        height: 1.2,
                        fontWeight: FontWeight.w800))),
            const SizedBox(width: 8),
            const Expanded(
                flex: 5, child: SizedBox(height: 156, child: ThemeArt())),
          ]),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(
                child: Text(verse['ref']!,
                    style: TextStyle(color: ink, fontWeight: FontWeight.w700))),
            IconButton.filled(
                tooltip: 'Ler capítulo',
                style: IconButton.styleFrom(
                    backgroundColor: key == AppTheme.adventure
                        ? const Color(0xFFFFB55C)
                        : AppTheme.primaryForKey(key),
                    foregroundColor: key == AppTheme.adventure
                        ? AppTheme.ink(key)
                        : Colors.white),
                onPressed: () async {
                  final data = await BibleLoader.loadFromAssets(
                      'assets/biblia/nvi.json');
                  final books = ['sl', 'pv', 'fp', 'jo', 'is', 'mt'];
                  final chapters = [23, 3, 4, 3, 41, 11];
                  if (!context.mounted) return;
                  Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => ReaderPage(
                          data: data,
                          book: books[_verseIndex].toUpperCase(),
                          chapter: chapters[_verseIndex])));
                },
                icon: const Icon(Icons.arrow_forward)),
          ]),
        ]));
  }

  Future<void> _readChapter(BuildContext context) async {
    final data = await BibleLoader.loadFromAssets('assets/biblia/nvi.json');
    final books = ['sl', 'pv', 'fp', 'jo', 'is', 'mt'];
    final chapters = [23, 3, 4, 3, 41, 11];
    if (!context.mounted) return;
    Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => ReaderPage(
            data: data,
            book: books[_verseIndex].toUpperCase(),
            chapter: chapters[_verseIndex])));
  }
}
