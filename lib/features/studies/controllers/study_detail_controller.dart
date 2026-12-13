import 'package:flutter/foundation.dart';

import '../../../data/book_names.dart';
import '../models/study.dart';
import '../models/study_note.dart';
import '../models/study_verse.dart';
import '../repositories/studies_repository.dart';

enum StudyVerseSort {
  newest,
  oldest,
  book,
  canonical,
  alphabetical,
}

class StudyDetailController extends ChangeNotifier {
  final StudiesRepository repository;
  final String studyId;

  Study? _study;
  String _query = '';
  StudyVerseSort _sort = StudyVerseSort.newest;

  StudyDetailController({
    required this.repository,
    required this.studyId,
  });

  Study? get study => _study;
  String get query => _query;
  StudyVerseSort get sort => _sort;

  void load() {
    _study = repository.getById(studyId);
    notifyListeners();
  }

  void updateQuery(String value) {
    _query = value.trim().toLowerCase();
    notifyListeners();
  }

  void updateSort(StudyVerseSort value) {
    _sort = value;
    notifyListeners();
  }

  List<StudyVerse> visibleVerses(String Function(StudyVerse verse) verseText) {
    final current = _study;
    if (current == null) return const <StudyVerse>[];

    final filtered = current.verses.where((verse) {
      if (_query.isEmpty) return true;

      final note = noteForVerse(verse)?.text.toLowerCase() ?? '';
      final bookName = (bookNamesPt[verse.book] ?? verse.book).toLowerCase();
      final reference =
          '$bookName ${verse.chapter}:${verse.verse}'.toLowerCase();
      final rawReference =
          '${verse.book} ${verse.chapter}:${verse.verse}'.toLowerCase();
      final text = verseText(verse).toLowerCase();

      return bookName.contains(_query) ||
          reference.contains(_query) ||
          rawReference.contains(_query) ||
          text.contains(_query) ||
          note.contains(_query);
    }).toList();

    filtered.sort((a, b) {
      switch (_sort) {
        case StudyVerseSort.newest:
          return b.addedAt.compareTo(a.addedAt);
        case StudyVerseSort.oldest:
          return a.addedAt.compareTo(b.addedAt);
        case StudyVerseSort.book:
          final byBook = (bookNamesPt[a.book] ?? a.book)
              .compareTo(bookNamesPt[b.book] ?? b.book);
          if (byBook != 0) return byBook;
          return _chapterVerseCompare(a, b);
        case StudyVerseSort.canonical:
          final byBook =
              _canonicalIndex(a.book).compareTo(_canonicalIndex(b.book));
          if (byBook != 0) return byBook;
          return _chapterVerseCompare(a, b);
        case StudyVerseSort.alphabetical:
          final byBook = (bookNamesPt[a.book] ?? a.book)
              .compareTo(bookNamesPt[b.book] ?? b.book);
          if (byBook != 0) return byBook;
          return _chapterVerseCompare(a, b);
      }
    });

    return filtered;
  }

  StudyNote? noteForVerse(StudyVerse verse) {
    final noteId = verse.noteId;
    if (noteId == null) return null;
    final notes = _study?.notes.where((note) => note.id == noteId).toList() ??
        const <StudyNote>[];
    return notes.isEmpty ? null : notes.first;
  }

  StudyStats stats() {
    final current = _study;
    if (current == null) return StudyStats.empty();

    final countByBook = <String, int>{};
    for (final verse in current.verses) {
      countByBook[verse.book] = (countByBook[verse.book] ?? 0) + 1;
    }

    String? mostUsedBook;
    int mostUsedCount = 0;
    for (final entry in countByBook.entries) {
      if (entry.value > mostUsedCount) {
        mostUsedBook = entry.key;
        mostUsedCount = entry.value;
      }
    }

    return StudyStats(
      verseCount: current.verseCount,
      noteCount: current.noteCount,
      createdAt: current.createdAt,
      updatedAt: current.updatedAt,
      mostUsedBook: mostUsedBook == null
          ? 'Nenhum'
          : (bookNamesPt[mostUsedBook] ?? mostUsedBook),
    );
  }

  Future<void> updateVerseNote({
    required String verseId,
    required String text,
  }) async {
    _study = await repository.updateVerseNote(
      studyId: studyId,
      verseId: verseId,
      text: text,
    );
    notifyListeners();
  }

  static int _chapterVerseCompare(StudyVerse a, StudyVerse b) {
    final byChapter = a.chapter.compareTo(b.chapter);
    if (byChapter != 0) return byChapter;
    return a.verse.compareTo(b.verse);
  }

  static int _canonicalIndex(String book) {
    final index = bookNamesPt.keys.toList().indexOf(book);
    return index == -1 ? 999 : index;
  }
}

class StudyStats {
  final int verseCount;
  final int noteCount;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String mostUsedBook;

  const StudyStats({
    required this.verseCount,
    required this.noteCount,
    required this.createdAt,
    required this.updatedAt,
    required this.mostUsedBook,
  });

  factory StudyStats.empty() {
    return const StudyStats(
      verseCount: 0,
      noteCount: 0,
      createdAt: null,
      updatedAt: null,
      mostUsedBook: 'Nenhum',
    );
  }
}
