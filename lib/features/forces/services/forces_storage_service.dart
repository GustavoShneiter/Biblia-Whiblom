import 'package:hive/hive.dart';

import '../models/force_action.dart';
import '../models/force_day_result.dart';

class ForcesStorageService {
  static const String boxName = 'daily_forces';
  static const String _currentDateKey = 'current_date';
  static const String _currentActionsKey = 'current_actions';
  static const String _resultPrefix = 'result_';
  static const String _lastShownVerseKey = 'last_shown_verse_date';

  final Box box;

  const ForcesStorageService(this.box);

  String? get currentDateKey => box.get(_currentDateKey)?.toString();

  Future<void> saveCurrentDate(String dateKey) {
    return box.put(_currentDateKey, dateKey);
  }

  List<ForceAction> loadCurrentActions() {
    return _readActions(box.get(_currentActionsKey));
  }

  Future<void> saveCurrentActions(List<ForceAction> actions) {
    return box.put(
        _currentActionsKey, actions.map((action) => action.toMap()).toList());
  }

  Future<void> clearCurrentActions() {
    return box.put(_currentActionsKey, <Map<String, dynamic>>[]);
  }

  ForceDayResult? loadResult(String dateKey) {
    final raw = box.get('$_resultPrefix$dateKey');
    if (raw is Map) return ForceDayResult.fromMap(raw);
    return null;
  }

  Future<void> saveResult(ForceDayResult result) {
    return box.put('$_resultPrefix${result.dateKey}', result.toMap());
  }

  List<ForceDayResult> loadResultsForMonth(DateTime month) {
    final prefix =
        '$_resultPrefix${month.year.toString().padLeft(4, '0')}-${month.month.toString().padLeft(2, '0')}-';
    final results = <ForceDayResult>[];

    for (final key in box.keys) {
      final keyString = key.toString();
      if (!keyString.startsWith(prefix)) continue;

      final raw = box.get(key);
      if (raw is Map) results.add(ForceDayResult.fromMap(raw));
    }

    results.sort((a, b) => a.dateKey.compareTo(b.dateKey));
    return results;
  }

  String? get lastShownVerseDate => box.get(_lastShownVerseKey)?.toString();

  Future<void> saveLastShownVerseDate(String dateKey) {
    return box.put(_lastShownVerseKey, dateKey);
  }

  List<ForceAction> _readActions(dynamic raw) {
    if (raw is! List) return <ForceAction>[];

    return raw
        .whereType<Map>()
        .map((action) => ForceAction.fromMap(action))
        .where((action) => action.text.trim().isNotEmpty)
        .toList();
  }
}
