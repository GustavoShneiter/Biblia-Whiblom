import 'study_attachment.dart';
import 'study_note.dart';
import 'study_verse.dart';

class Study {
  final String id;
  final String title;
  final String description;
  final int colorValue;
  final int iconCodePoint;
  final String? iconFontFamily;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<StudyVerse> verses;
  final List<StudyNote> notes;
  final List<StudyAttachment> attachments;

  const Study({
    required this.id,
    required this.title,
    required this.description,
    required this.colorValue,
    required this.iconCodePoint,
    this.iconFontFamily,
    required this.createdAt,
    required this.updatedAt,
    this.verses = const <StudyVerse>[],
    this.notes = const <StudyNote>[],
    this.attachments = const <StudyAttachment>[],
  });

  int get verseCount => verses.length;

  int get noteCount =>
      notes.where((note) => note.text.trim().isNotEmpty).length;

  Study copyWith({
    String? title,
    String? description,
    int? colorValue,
    int? iconCodePoint,
    String? iconFontFamily,
    DateTime? updatedAt,
    List<StudyVerse>? verses,
    List<StudyNote>? notes,
    List<StudyAttachment>? attachments,
  }) {
    return Study(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      colorValue: colorValue ?? this.colorValue,
      iconCodePoint: iconCodePoint ?? this.iconCodePoint,
      iconFontFamily: iconFontFamily ?? this.iconFontFamily,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      verses: verses ?? this.verses,
      notes: notes ?? this.notes,
      attachments: attachments ?? this.attachments,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'colorValue': colorValue,
      'iconCodePoint': iconCodePoint,
      'iconFontFamily': iconFontFamily,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'verses': verses.map((verse) => verse.toMap()).toList(),
      'notes': notes.map((note) => note.toMap()).toList(),
      'attachments':
          attachments.map((attachment) => attachment.toMap()).toList(),
    };
  }

  factory Study.fromMap(Map<dynamic, dynamic> map) {
    final rawVerses = map['verses'];
    final rawNotes = map['notes'];
    final rawAttachments = map['attachments'];

    return Study(
      id: map['id']?.toString() ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      title: map['title']?.toString() ?? 'Estudo sem titulo',
      description: map['description']?.toString() ?? '',
      colorValue: (map['colorValue'] is num)
          ? (map['colorValue'] as num).round()
          : 0xFF7A4E2D,
      iconCodePoint: (map['iconCodePoint'] is num)
          ? (map['iconCodePoint'] as num).round()
          : 0xe80e,
      iconFontFamily: map['iconFontFamily']?.toString(),
      createdAt: DateTime.tryParse(map['createdAt']?.toString() ?? '') ??
          DateTime.now(),
      updatedAt: DateTime.tryParse(map['updatedAt']?.toString() ?? '') ??
          DateTime.now(),
      verses: rawVerses is List
          ? rawVerses
              .whereType<Map>()
              .map((verse) => StudyVerse.fromMap(verse))
              .toList()
          : const <StudyVerse>[],
      notes: rawNotes is List
          ? rawNotes
              .whereType<Map>()
              .map((note) => StudyNote.fromMap(note))
              .toList()
          : const <StudyNote>[],
      attachments: rawAttachments is List
          ? rawAttachments
              .whereType<Map>()
              .map((attachment) => StudyAttachment.fromMap(attachment))
              .toList()
          : const <StudyAttachment>[],
    );
  }
}
