import 'force_action.dart';

enum ForceWinner {
  blue,
  red,
}

class ForceDayResult {
  final String dateKey;
  final int bluePercentage;
  final int goodActions;
  final int badActions;
  final ForceWinner winner;
  final List<ForceAction> actions;
  final DateTime savedAt;

  const ForceDayResult({
    required this.dateKey,
    required this.bluePercentage,
    required this.goodActions,
    required this.badActions,
    required this.winner,
    required this.actions,
    required this.savedAt,
  });

  int get redPercentage => 100 - bluePercentage;

  Map<String, dynamic> toMap() {
    return {
      'dateKey': dateKey,
      'bluePercentage': bluePercentage,
      'goodActions': goodActions,
      'badActions': badActions,
      'winner': winner.name,
      'actions': actions.map((action) => action.toMap()).toList(),
      'savedAt': savedAt.toIso8601String(),
    };
  }

  factory ForceDayResult.fromMap(Map<dynamic, dynamic> map) {
    final rawActions = map['actions'];
    final actions = rawActions is List
        ? rawActions
            .whereType<Map>()
            .map((action) => ForceAction.fromMap(action))
            .toList()
        : <ForceAction>[];

    final winnerName = map['winner']?.toString() ?? ForceWinner.red.name;

    return ForceDayResult(
      dateKey: map['dateKey']?.toString() ?? '',
      bluePercentage: (map['bluePercentage'] is num)
          ? (map['bluePercentage'] as num).round()
          : 50,
      goodActions:
          (map['goodActions'] is num) ? (map['goodActions'] as num).round() : 0,
      badActions:
          (map['badActions'] is num) ? (map['badActions'] as num).round() : 0,
      winner: winnerName == ForceWinner.blue.name
          ? ForceWinner.blue
          : ForceWinner.red,
      actions: actions,
      savedAt:
          DateTime.tryParse(map['savedAt']?.toString() ?? '') ?? DateTime.now(),
    );
  }
}
