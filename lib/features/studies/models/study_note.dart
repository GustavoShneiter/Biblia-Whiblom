class StudyNote {
  final String id;
  final String studyId;
  final String? verseId;
  final String text;
  final DateTime createdAt;
  final DateTime updatedAt;

  const StudyNote({
    required this.id,
    required this.studyId,
    this.verseId,
    required this.text,
    required this.createdAt,
    required this.updatedAt,
  });

  StudyNote copyWith({
    String? text,
    DateTime? updatedAt,
  }) {
    return StudyNote(
      id: id,
      studyId: studyId,
      verseId: verseId,
      text: text ?? this.text,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'studyId': studyId,
      'verseId': verseId,
      'text': text,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory StudyNote.fromMap(Map<dynamic, dynamic> map) {
    return StudyNote(
      id: map['id']?.toString() ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      studyId: map['studyId']?.toString() ?? '',
      verseId: map['verseId']?.toString(),
      text: map['text']?.toString() ?? '',
      createdAt: DateTime.tryParse(map['createdAt']?.toString() ?? '') ??
          DateTime.now(),
      updatedAt: DateTime.tryParse(map['updatedAt']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}
