import 'package:flutter/material.dart';

import '../models/study.dart';
import '../models/study_note.dart';
import '../models/study_verse.dart';
import '../services/studies_storage_service.dart';

class StudiesRepository {
  final StudiesStorageService storage;

  const StudiesRepository({required this.storage});

  List<Study> getAll() => storage.loadStudies();

  Study? getById(String id) => storage.loadStudy(id);

  Future<Study> createStudy({
    required String title,
    required String description,
    required Color color,
    required IconData icon,
  }) async {
    final now = DateTime.now();
    final study = Study(
      id: _newId(),
      title: title.trim(),
      description: description.trim(),
      colorValue: color.toARGB32(),
      iconCodePoint: icon.codePoint,
      iconFontFamily: icon.fontFamily,
      createdAt: now,
      updatedAt: now,
    );

    await storage.saveStudy(study);
    return study;
  }

  Future<void> saveStudy(Study study) {
    return storage.saveStudy(study.copyWith(updatedAt: DateTime.now()));
  }

  Future<Study> addVerse({
    required String studyId,
    required String book,
    required int chapter,
    required int verse,
  }) async {
    final study = getById(studyId);
    if (study == null) throw StateError('Estudo nao encontrado.');

    final alreadyExists = study.verses.any(
      (item) =>
          item.book == book && item.chapter == chapter && item.verse == verse,
    );
    if (alreadyExists) return study;

    final item = StudyVerse(
      id: _newId(),
      studyId: study.id,
      book: book,
      chapter: chapter,
      verse: verse,
      addedAt: DateTime.now(),
    );

    final updated = study.copyWith(
      verses: <StudyVerse>[...study.verses, item],
      updatedAt: DateTime.now(),
    );
    await storage.saveStudy(updated);
    return updated;
  }

  Future<Study> updateVerseNote({
    required String studyId,
    required String verseId,
    required String text,
  }) async {
    final study = getById(studyId);
    if (study == null) throw StateError('Estudo nao encontrado.');

    final verseIndex = study.verses.indexWhere((verse) => verse.id == verseId);
    if (verseIndex == -1) throw StateError('Versiculo nao encontrado.');

    final now = DateTime.now();
    final verses = [...study.verses];
    final notes = [...study.notes];
    final currentNoteId = verses[verseIndex].noteId;

    if (text.trim().isEmpty) {
      notes.removeWhere((note) => note.id == currentNoteId);
      verses[verseIndex] = verses[verseIndex].copyWith(noteId: null);
    } else if (currentNoteId == null) {
      final note = StudyNote(
        id: _newId(),
        studyId: study.id,
        verseId: verseId,
        text: text.trim(),
        createdAt: now,
        updatedAt: now,
      );
      notes.add(note);
      verses[verseIndex] = verses[verseIndex].copyWith(noteId: note.id);
    } else {
      final noteIndex = notes.indexWhere((note) => note.id == currentNoteId);
      if (noteIndex == -1) {
        notes.add(
          StudyNote(
            id: currentNoteId,
            studyId: study.id,
            verseId: verseId,
            text: text.trim(),
            createdAt: now,
            updatedAt: now,
          ),
        );
      } else {
        notes[noteIndex] =
            notes[noteIndex].copyWith(text: text.trim(), updatedAt: now);
      }
    }

    final updated =
        study.copyWith(verses: verses, notes: notes, updatedAt: now);
    await storage.saveStudy(updated);
    return updated;
  }

  static String _newId() => DateTime.now().microsecondsSinceEpoch.toString();
}
