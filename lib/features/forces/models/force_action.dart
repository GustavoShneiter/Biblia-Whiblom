enum ForceActionType {
  good,
  bad,
}

class ForceAction {
  final String id;
  final String text;
  final ForceActionType type;
  final DateTime createdAt;

  const ForceAction({
    required this.id,
    required this.text,
    required this.type,
    required this.createdAt,
  });

  bool get isGood => type == ForceActionType.good;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'text': text,
      'type': type.name,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory ForceAction.fromMap(Map<dynamic, dynamic> map) {
    final typeName = map['type']?.toString() ?? ForceActionType.bad.name;

    return ForceAction(
      id: map['id']?.toString() ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      text: map['text']?.toString() ?? '',
      type: typeName == ForceActionType.good.name
          ? ForceActionType.good
          : ForceActionType.bad,
      createdAt: DateTime.tryParse(map['createdAt']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}
