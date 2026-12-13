import 'dart:math';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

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
    final cs = Theme.of(context).colorScheme;
    final verse = _verses[_verseIndex];
    final photo = _photos[_photoIndex];

    return ClipRRect(
      borderRadius: BorderRadius.circular(26),
      child: Stack(
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final devicePixelRatio = MediaQuery.devicePixelRatioOf(context);
                final cacheWidth =
                    (constraints.maxWidth * devicePixelRatio).round();
                final cacheHeight =
                    (constraints.maxHeight * devicePixelRatio).round();

                return Image.asset(
                  photo,
                  fit: BoxFit.cover,
                  cacheWidth: cacheWidth > 0 ? cacheWidth : null,
                  cacheHeight: cacheHeight > 0 ? cacheHeight : null,
                  errorBuilder: (context, error, stack) {
                    // Fallback premium + mostra o caminho que falhou (ajuda demais no debug)
                    return Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            cs.primary.withValues(alpha: 0.18),
                            cs.tertiary.withValues(alpha: 0.12),
                          ],
                        ),
                      ),
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.image_not_supported_outlined,
                                  size: 34, color: cs.primary),
                              const SizedBox(height: 10),
                              Text(
                                'Imagem não encontrada',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: cs.onSurface),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                photo,
                                textAlign: TextAlign.center,
                                style:
                                    TextStyle(fontSize: 12, color: cs.outline),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),

          // Gradiente pra legibilidade (premium)
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.12),
                    Colors.black.withValues(alpha: 0.62),
                  ],
                ),
              ),
            ),
          ),

          // Conteúdo CENTRALIZADO
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  // Chip centralizado
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.26),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                          color: Colors.white.withValues(alpha: 0.20)),
                    ),
                    child: const Text(
                      'Verso do dia',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  Text(
                    verse['text'] ?? '',
                    textAlign: TextAlign.center,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      height: 1.25,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 8),

                  Text(
                    verse['ref'] ?? '',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.88),
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.2,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
