enum StudyExportTarget {
  pdf,
  text,
  share,
}

class StudyExportRequest {
  final String studyId;
  final StudyExportTarget target;
  final DateTime requestedAt;

  const StudyExportRequest({
    required this.studyId,
    required this.target,
    required this.requestedAt,
  });
}
