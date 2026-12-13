import 'package:flutter/material.dart';
import '../data/bible_loader.dart';
import '../data/book_names.dart';
import 'reader_page.dart';

class BiblePage extends StatefulWidget {
  const BiblePage({super.key});

  @override
  State<BiblePage> createState() => _BiblePageState();
}

class _BiblePageState extends State<BiblePage> {
  BibleData? data;
  String? selectedBook;
  int? selectedChapter;

  bool loading = true;
  String? error;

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
    });

    try {
      final loaded = await BibleLoader.loadFromAssets('assets/biblia/nvi.json');

      final firstBook =
          loaded.bookNames.isNotEmpty ? loaded.bookNames.first : null;

      final firstChapter = firstBook == null
          ? null
          : (loaded.chaptersOf(firstBook).isNotEmpty
              ? loaded.chaptersOf(firstBook).first
              : null);

      setState(() {
        data = loaded;
        selectedBook = firstBook;
        selectedChapter = firstChapter;
        loading = false;
      });
    } catch (e) {
      debugPrint('Erro carregando Bíblia: $e');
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
        appBar: AppBar(title: const Text('Bíblia')),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 42),
              const SizedBox(height: 12),
              const Text(
                'Não consegui carregar o arquivo da Bíblia.',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                error!,
                style: const TextStyle(fontSize: 12),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _load,
                child: const Text('Tentar novamente'),
              ),
            ],
          ),
        ),
      );
    }

    final d = data!;
    final books = d.bookNames;
    final chapters =
        selectedBook == null ? <int>[] : d.chaptersOf(selectedBook!);

    return Scaffold(
      appBar: AppBar(title: const Text('Bíblia')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            DropdownButtonFormField<String>(
              value: selectedBook,
              decoration: const InputDecoration(
                labelText: 'Livro',
                border: OutlineInputBorder(),
              ),
              items: books.map((b) {
                final label = bookNamesPt[b] ?? b;
                return DropdownMenuItem(value: b, child: Text(label));
              }).toList(),
              onChanged: (v) {
                if (v == null) return;
                setState(() {
                  selectedBook = v;
                  final ch = d.chaptersOf(v);
                  selectedChapter = ch.isNotEmpty ? ch.first : null;
                });
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              value: selectedChapter,
              decoration: const InputDecoration(
                labelText: 'Capítulo',
                border: OutlineInputBorder(),
              ),
              items: chapters
                  .map((c) => DropdownMenuItem(value: c, child: Text('$c')))
                  .toList(),
              onChanged: (v) => setState(() => selectedChapter = v),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                icon: const Icon(Icons.menu_book),
                label: const Text('Abrir leitura'),
                onPressed: (selectedBook == null || selectedChapter == null)
                    ? null
                    : () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ReaderPage(
                              data: d,
                              book: selectedBook!,
                              chapter: selectedChapter!,
                            ),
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
