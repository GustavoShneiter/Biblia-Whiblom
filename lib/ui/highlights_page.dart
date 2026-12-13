import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

import '../data/bible_loader.dart';
import '../data/book_names.dart';
import 'reader_page.dart';

class HighlightsPage extends StatefulWidget {
  const HighlightsPage({super.key});

  @override
  State<HighlightsPage> createState() => _HighlightsPageState();
}

class _HighlightsPageState extends State<HighlightsPage> {
  BibleData? data;
  bool loading = true;
  String? error;

  late final Box highlights;

  @override
  void initState() {
    super.initState();
    highlights = Hive.box('highlights');
    _load();
  }

  Future<void> _load() async {
    setState(() {
      loading = true;
      error = null;
      data = null;
    });

    try {
      final loaded = await BibleLoader.loadFromAssets('assets/biblia/nvi.json');
      setState(() {
        data = loaded;
        loading = false;
      });
    } catch (e) {
      setState(() {
        error = e.toString();
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (error != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Marcados')),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 42),
                const SizedBox(height: 12),
                const Text(
                  'Nao consegui carregar a Biblia.',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                Text(error!, textAlign: TextAlign.center),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _load,
                  child: const Text('Tentar novamente'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final d = data!;
    final keys = highlights.keys.map((e) => e.toString()).toList();

    if (keys.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Marcados')),
        body: const Center(
          child: Text(
            'Nenhum versiculo marcado ainda.',
            style: TextStyle(fontSize: 16),
          ),
        ),
      );
    }

    keys.sort((a, b) {
      final pa = a.split('|');
      final pb = b.split('|');
      final bookA = pa[0], bookB = pb[0];
      final chA = int.tryParse(pa[1]) ?? 0, chB = int.tryParse(pb[1]) ?? 0;
      final vA = int.tryParse(pa[2]) ?? 0, vB = int.tryParse(pb[2]) ?? 0;

      final c1 = bookA.compareTo(bookB);
      if (c1 != 0) return c1;
      final c2 = chA.compareTo(chB);
      if (c2 != 0) return c2;
      return vA.compareTo(vB);
    });

    return Scaffold(
      appBar: AppBar(title: const Text('Marcados')),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: keys.length,
        itemBuilder: (context, index) {
          final keyStr = keys[index];
          final parts = keyStr.split('|');

          final book = parts[0];
          final chapter = int.parse(parts[1]);
          final verse = int.parse(parts[2]);

          final displayBook = bookNamesPt[book] ?? book;
          final verseText = d.versesOf(book, chapter)[verse] ?? '';

          final int? colorValue = highlights.get(keyStr);
          final color = colorValue == null ? null : Color(colorValue);

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              title: Text('$displayBook $chapter:$verse'),
              subtitle: Text(
                verseText,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: color == null ? null : Icon(Icons.circle, color: color),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ReaderPage(
                      data: d,
                      book: book,
                      chapter: chapter,
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
