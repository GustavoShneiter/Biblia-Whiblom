import 'package:hive/hive.dart';

import '../models/study.dart';

class StudiesStorageService {
  static const String boxName = 'studies';
  static const String _studyPrefix = 'study_';

  final Box box;

  const StudiesStorageService(this.box);

  List<Study> loadStudies() {
    final studies = <Study>[];

    for (final key in box.keys) {
      final keyString = key.toString();
      if (!keyString.startsWith(_studyPrefix)) continue;

      final raw = box.get(key);
      if (raw is Map) studies.add(Study.fromMap(raw));
    }

    studies.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return studies;
  }

  Study? loadStudy(String id) {
    final raw = box.get('$_studyPrefix$id');
    if (raw is Map) return Study.fromMap(raw);
    return null;
  }

  Future<void> saveStudy(Study study) {
    return box.put('$_studyPrefix${study.id}', study.toMap());
  }
}
