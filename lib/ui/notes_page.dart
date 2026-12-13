import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

import '../data/bible_loader.dart';
import '../data/book_names.dart';
import 'reader_page.dart';
import 'theme_art.dart';

class NotesPage extends StatefulWidget {
  const NotesPage({super.key});

  @override
  State<NotesPage> createState() => _NotesPageState();
}

class _NotesPageState extends State<NotesPage> {
  BibleData? data;
  bool loading = true;
  String? error;

  late final Box notes;

  @override
  void initState() {
    super.initState();
    notes = Hive.box('notes');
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

  List<String> _noteKeys() {
    final keys = notes.keys.map((e) => e.toString()).toList();
    keys.removeWhere((k) {
      final v = notes.get(k);
      return v == null || v.toString().trim().isEmpty;
    });

    keys.sort((a, b) {
      final pa = a.split('|');
      final pb = b.split('|');
      final c1 = pa[0].compareTo(pb[0]);
      if (c1 != 0) return c1;
      final c2 = (int.tryParse(pa[1]) ?? 0).compareTo(int.tryParse(pb[1]) ?? 0);
      if (c2 != 0) return c2;
      return (int.tryParse(pa[2]) ?? 0).compareTo(int.tryParse(pb[2]) ?? 0);
    });

    return keys;
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (error != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Notas')),
        body: Center(child: Text(error!)),
      );
    }

    final d = data!;
    final keys = _noteKeys();

    if (keys.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Notas')),
        body: const ThemeEmpty('Nenhuma nota ainda.'),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Notas')),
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
          final noteText = notes.get(keyStr).toString();

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: const Icon(Icons.edit_note),
              title: Text('$displayBook $chapter:$verse'),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    verseText,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    noteText,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        ReaderPage(data: d, book: book, chapter: chapter),
                  ),
                );
              },
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: () {
                  notes.delete(keyStr);
                  setState(() {});
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
