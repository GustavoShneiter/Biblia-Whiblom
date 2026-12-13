class StudyVerse {
  final String id;
  final String studyId;
  final String book;
  final int chapter;
  final int verse;
  final String? noteId;
  final DateTime addedAt;

  const StudyVerse({
    required this.id,
    required this.studyId,
    required this.book,
    required this.chapter,
    required this.verse,
    this.noteId,
    required this.addedAt,
  });

  String get referenceKey => '$book|$chapter|$verse';

  StudyVerse copyWith({
    String? noteId,
  }) {
    return StudyVerse(
      id: id,
      studyId: studyId,
      book: book,
      chapter: chapter,
      verse: verse,
      noteId: noteId ?? this.noteId,
      addedAt: addedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'studyId': studyId,
      'book': book,
      'chapter': chapter,
      'verse': verse,
      'noteId': noteId,
      'addedAt': addedAt.toIso8601String(),
    };
  }

  factory StudyVerse.fromMap(Map<dynamic, dynamic> map) {
    return StudyVerse(
      id: map['id']?.toString() ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      studyId: map['studyId']?.toString() ?? '',
      book: map['book']?.toString() ?? '',
      chapter: (map['chapter'] is num) ? (map['chapter'] as num).round() : 1,
      verse: (map['verse'] is num) ? (map['verse'] as num).round() : 1,
      noteId: map['noteId']?.toString(),
      addedAt:
          DateTime.tryParse(map['addedAt']?.toString() ?? '') ?? DateTime.now(),
    );
  }
}
