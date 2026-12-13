import 'package:flutter/material.dart';

import '../models/study.dart';
import '../repositories/studies_repository.dart';

class StudiesController extends ChangeNotifier {
  final StudiesRepository repository;

  List<Study> _studies = <Study>[];

  StudiesController({required this.repository});

  List<Study> get studies => List.unmodifiable(_studies);

  void load() {
    _studies = repository.getAll();
    notifyListeners();
  }

  Future<Study> createStudy({
    required String title,
    required String description,
    required Color color,
    required IconData icon,
  }) async {
    final study = await repository.createStudy(
      title: title,
      description: description,
      color: color,
      icon: icon,
    );
    load();
    return study;
  }

  Future<void> addVerseToStudy({
    required String studyId,
    required String book,
    required int chapter,
    required int verse,
  }) async {
    await repository.addVerse(
      studyId: studyId,
      book: book,
      chapter: chapter,
      verse: verse,
    );
    load();
  }
}
