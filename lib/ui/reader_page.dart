import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

import '../data/book_names.dart';
import '../data/bible_loader.dart';
import '../features/studies/widgets/add_to_study_sheet.dart';

class ReaderPage extends StatefulWidget {
  final BibleData data;
  final String book;
  final int chapter;

  const ReaderPage({
    super.key,
    required this.data,
    required this.book,
    required this.chapter,
  });

  @override
  State<ReaderPage> createState() => _ReaderPageState();
}

class _ReaderPageState extends State<ReaderPage> {
  late final Box highlights;
  late final Box favorites;
  late final Box notes;
  late final Box settings;

  late final PageController _pageController;
  int _currentChapter = 1;

  @override
  void initState() {
    super.initState();

    highlights = Hive.box('highlights');
    favorites = Hive.box('favorites');
    notes = Hive.box('notes');
    settings = Hive.box('settings');

    _currentChapter = widget.chapter;
    settings.put('lastBook', widget.book);
    settings.put('lastChapter', widget.chapter);
    _pageController = PageController(initialPage: _currentChapter - 1);
  }

  String _verseKey(int chapter, int verse) => '${widget.book}|$chapter|$verse';
  String _scrollKey(int chapter) => 'scroll|${widget.book}|$chapter';

  double _readScrollOffset(int chapter) {
    final v = settings.get(_scrollKey(chapter));
    if (v == null) return 0.0;
    if (v is num) return v.toDouble();
    return 0.0;
  }

  void _saveScrollOffset(int chapter, double offset) {
    if (offset.isNaN || offset.isInfinite) return;
    settings.put(_scrollKey(chapter), offset);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final chapters = widget.data.chaptersOf(widget.book);
    final immersive = settings.get('immersiveReader') == true;

    return Scaffold(
      body: PageView.builder(
        controller: _pageController,
        itemCount: chapters.length,
        onPageChanged: (index) {
          setState(() => _currentChapter = index + 1);
          settings.put('lastChapter', _currentChapter);
        },
        itemBuilder: (context, index) {
          final chapter = index + 1;
          return _ChapterView(
            data: widget.data,
            book: widget.book,
            chapter: chapter,
            immersive: immersive,
            readScrollOffset: _readScrollOffset,
            saveScrollOffset: _saveScrollOffset,
            verseKey: _verseKey,
            highlights: highlights,
            favorites: favorites,
            notes: notes,
            settings: settings,
            onChanged: () => setState(() {}),
          );
        },
      ),
    );
  }
}

class _ChapterView extends StatefulWidget {
  final BibleData data;
  final String book;
  final int chapter;
  final bool immersive;

  final double Function(int chapter) readScrollOffset;
  final void Function(int chapter, double offset) saveScrollOffset;
  final String Function(int chapter, int verse) verseKey;

  final Box highlights;
  final Box favorites;
  final Box notes;
  final Box settings;

  final VoidCallback onChanged;

  const _ChapterView({
    required this.data,
    required this.book,
    required this.chapter,
    required this.immersive,
    required this.readScrollOffset,
    required this.saveScrollOffset,
    required this.verseKey,
    required this.highlights,
    required this.favorites,
    required this.notes,
    required this.settings,
    required this.onChanged,
  });

  @override
  State<_ChapterView> createState() => _ChapterViewState();
}

class _ChapterViewState extends State<_ChapterView> {
  late final ScrollController _controller;
  Timer? _debounce;
  double _lastOffset = 0;

  @override
  void initState() {
    super.initState();
    _controller = ScrollController(
      initialScrollOffset: widget.readScrollOffset(widget.chapter),
    );
    _lastOffset = widget.readScrollOffset(widget.chapter);
    _controller.addListener(_onScroll);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    widget.saveScrollOffset(widget.chapter, _lastOffset);
    _controller.removeListener(_onScroll);
    _controller.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_controller.hasClients) _lastOffset = _controller.offset;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 220), () {
      widget.saveScrollOffset(widget.chapter, _lastOffset);
    });
  }

  @override
  Widget build(BuildContext context) {
    final displayBook = bookNamesPt[widget.book] ?? widget.book;
    final headerTitle = '$displayBook ${widget.chapter}';
    final verses = widget.data.versesOf(widget.book, widget.chapter);

    final fontSize = (widget.settings.get('fontSize') ?? 17).toDouble();
    final lineHeight = (widget.settings.get('lineHeight') ?? 1.5).toDouble();
    final cs = Theme.of(context).colorScheme;

    Widget verseTile(int verse, String text) {
      final keyStr = widget.verseKey(widget.chapter, verse);
      final colorValue = widget.highlights.get(keyStr);
      final isFavorite = widget.favorites.get(keyStr) == true;
      final hasNote =
          (widget.notes.get(keyStr)?.toString().trim().isNotEmpty ?? false);

      Color? highlightColor;
      if (colorValue != null) highlightColor = Color(colorValue);

      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onLongPress: () => _openOptions(context, verse, text),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              color: highlightColor?.withOpacity(0.18),
              border: Border.all(
                color: highlightColor != null
                    ? highlightColor.withOpacity(0.45)
                    : Colors.transparent,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      verse.toString(),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: cs.outline,
                      ),
                    ),
                    const Spacer(),
                    if (hasNote)
                      Icon(Icons.edit_note, size: 16, color: cs.primary),
                    if (isFavorite)
                      Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: Icon(Icons.star, size: 16, color: cs.primary),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  text,
                  style: TextStyle(fontSize: fontSize, height: lineHeight),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // NORMAL
    if (!widget.immersive) {
      return Scaffold(
        appBar: AppBar(title: Text(headerTitle)),
        body: ListView(
          controller: _controller,
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
          children:
              verses.entries.map((e) => verseTile(e.key, e.value)).toList(),
        ),
      );
    }

    // LEITURA LIMPA: header some ao rolar
    return Scaffold(
      body: CustomScrollView(
        controller: _controller,
        slivers: [
          SliverAppBar(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            elevation: 0,
            scrolledUnderElevation: 0,
            floating: true,
            snap: true,
            pinned: false,
            leading: IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back),
            ),
            title: Text(headerTitle,
                style: Theme.of(context).textTheme.titleMedium),
            centerTitle: true,
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final entry = verses.entries.elementAt(index);
                  return verseTile(entry.key, entry.value);
                },
                childCount: verses.length,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _openOptions(BuildContext context, int verse, String text) {
    final keyStr = widget.verseKey(widget.chapter, verse);
    final cs = Theme.of(context).colorScheme;

    final colors = <Color>[
      cs.primary,
      cs.tertiary,
      const Color(0xFFFFC107), // amber
      const Color(0xFF4CAF50), // green
      const Color(0xFFE91E63), // pink
      const Color(0xFF9C27B0), // purple
      const Color(0xFF00BCD4), // cyan
    ];

    void setHighlight(Color c) {
      widget.highlights.put(keyStr, c.value);
      Navigator.pop(context);
      widget.onChanged();
      setState(() {});
    }

    void clearHighlight() {
      widget.highlights.delete(keyStr);
      Navigator.pop(context);
      widget.onChanged();
      setState(() {});
    }

    void toggleFavorite() {
      final isFav = widget.favorites.get(keyStr) == true;
      widget.favorites.put(keyStr, !isFav);
      Navigator.pop(context);
      widget.onChanged();
      setState(() {});
    }

    void addToStudy() {
      Navigator.pop(context);
      showModalBottomSheet(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        builder: (_) => AddToStudySheet(
          book: widget.book,
          chapter: widget.chapter,
          verse: verse,
        ),
      );
    }

    Future<void> editNote() async {
      Navigator.pop(context);
      final controller = TextEditingController(
          text: widget.notes.get(keyStr)?.toString() ?? '');

      await showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Nota'),
          content: TextField(
            controller: controller,
            maxLines: 5,
            decoration:
                const InputDecoration(hintText: 'Digite sua anotacao...'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () {
                widget.notes.delete(keyStr);
                Navigator.pop(context);
                widget.onChanged();
                setState(() {});
              },
              child: const Text('Limpar'),
            ),
            FilledButton(
              onPressed: () {
                final v = controller.text.trim();
                if (v.isEmpty) {
                  widget.notes.delete(keyStr);
                } else {
                  widget.notes.put(keyStr, v);
                }
                Navigator.pop(context);
                widget.onChanged();
                setState(() {});
              },
              child: const Text('Salvar'),
            ),
          ],
        ),
      );
    }

    final displayBook = bookNamesPt[widget.book] ?? widget.book;
    final header = '$displayBook ${widget.chapter}:$verse';

    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Wrap(
            runSpacing: 14,
            children: [
              Text(header,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w800)),
              Text(text, maxLines: 4, overflow: TextOverflow.ellipsis),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Marca-texto',
                          style: TextStyle(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          for (final c in colors)
                            InkWell(
                              borderRadius: BorderRadius.circular(999),
                              onTap: () => setHighlight(c),
                              child: Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: c.withOpacity(0.95),
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.black12),
                                ),
                              ),
                            ),
                          InkWell(
                            borderRadius: BorderRadius.circular(999),
                            onTap: clearHighlight,
                            child: Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .outlineVariant),
                              ),
                              child: const Icon(Icons.close, size: 18),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.tonalIcon(
                      onPressed: toggleFavorite,
                      icon: const Icon(Icons.star),
                      label: const Text('Favorito'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.tonalIcon(
                      onPressed: editNote,
                      icon: const Icon(Icons.edit_note),
                      label: const Text('Nota'),
                    ),
                  ),
                ],
              ),
              SizedBox(
                width: double.infinity,
                child: FilledButton.tonalIcon(
                  onPressed: addToStudy,
                  icon: const Icon(Icons.auto_stories),
                  label: const Text('Adicionar ao estudo'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
