enum StudyAttachmentType {
  image,
  pdf,
  link,
  video,
  audio,
}

class StudyAttachment {
  final String id;
  final String studyId;
  final String? verseId;
  final StudyAttachmentType type;
  final String title;
  final String uri;
  final DateTime createdAt;

  const StudyAttachment({
    required this.id,
    required this.studyId,
    this.verseId,
    required this.type,
    required this.title,
    required this.uri,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'studyId': studyId,
      'verseId': verseId,
      'type': type.name,
      'title': title,
      'uri': uri,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory StudyAttachment.fromMap(Map<dynamic, dynamic> map) {
    final typeName = map['type']?.toString() ?? StudyAttachmentType.link.name;

    return StudyAttachment(
      id: map['id']?.toString() ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      studyId: map['studyId']?.toString() ?? '',
      verseId: map['verseId']?.toString(),
      type: StudyAttachmentType.values.firstWhere(
        (type) => type.name == typeName,
        orElse: () => StudyAttachmentType.link,
      ),
      title: map['title']?.toString() ?? '',
      uri: map['uri']?.toString() ?? '',
      createdAt: DateTime.tryParse(map['createdAt']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}
