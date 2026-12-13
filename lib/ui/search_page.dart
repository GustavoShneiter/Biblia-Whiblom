import 'package:flutter/material.dart';

import '../data/bible_loader.dart';
import '../data/book_names.dart';
import 'reader_page.dart';
import 'theme_art.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  BibleData? data;
  bool loading = true;
  String? error;

  final controller = TextEditingController();
  final List<_SearchHit> results = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      loading = true;
      error = null;
      data = null;
      results.clear();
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

  void _search(String q) {
    results.clear();
    final d = data;
    if (d == null) return;

    final query = q.trim().toLowerCase();
    if (query.isEmpty) {
      setState(() {});
      return;
    }

    for (final book in d.bookNames) {
      for (final chapter in d.chaptersOf(book)) {
        final verses = d.versesOf(book, chapter);
        for (final entry in verses.entries) {
          final v = entry.key;
          final text = entry.value;
          if (text.toLowerCase().contains(query)) {
            results.add(
              _SearchHit(book: book, chapter: chapter, verse: v, text: text),
            );
          }
        }
      }
    }

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (error != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Buscar')),
        body: Center(child: Text(error!)),
      );
    }

    final d = data!;

    return Scaffold(
      appBar: AppBar(title: const Text('Buscar')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: controller,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                labelText: 'Buscar palavra',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: () => _search(controller.text),
                ),
              ),
              onSubmitted: _search,
            ),
            const SizedBox(height: 12),
            Expanded(
              child: results.isEmpty
                  ? ThemeEmpty(controller.text.trim().isEmpty
                      ? 'Digite algo para buscar.'
                      : 'Nenhum resultado. Tente outra palavra.')
                  : ListView.builder(
                      itemCount: results.length,
                      itemBuilder: (context, index) {
                        final r = results[index];
                        final displayBook = bookNamesPt[r.book] ?? r.book;

                        return Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          child: ListTile(
                            title: Text('$displayBook ${r.chapter}:${r.verse}'),
                            subtitle: Text(
                              r.text,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ReaderPage(
                                    data: d,
                                    book: r.book,
                                    chapter: r.chapter,
                                  ),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchHit {
  final String book;
  final int chapter;
  final int verse;
  final String text;

  _SearchHit({
    required this.book,
    required this.chapter,
    required this.verse,
    required this.text,
  });
}
