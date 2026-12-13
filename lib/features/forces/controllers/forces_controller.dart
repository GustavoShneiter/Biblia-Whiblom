import 'package:flutter/foundation.dart';

import '../models/force_action.dart';
import '../models/force_day_result.dart';
import '../models/force_verse.dart';
import '../services/forces_storage_service.dart';

class ForcesController extends ChangeNotifier {
  final ForcesStorageService storage;

  String _dateKey = _formatDate(DateTime.now());
  List<ForceAction> _actions = <ForceAction>[];
  ForceDayResult? _lastCompletedResult;
  ForceVerse? _pendingVerse;

  ForcesController({required this.storage});

  String get dateKey => _dateKey;
  List<ForceAction> get actions => List.unmodifiable(_actions);
  int get goodActions => _actions.where((action) => action.isGood).length;
  int get badActions => _actions.length - goodActions;
  int get bluePercentage => _calculateBluePercentage(_actions);
  int get redPercentage => 100 - bluePercentage;
  ForceDayResult? get lastCompletedResult => _lastCompletedResult;
  ForceVerse? get pendingVerse => _pendingVerse;

  Future<void> load() async {
    final todayKey = _formatDate(DateTime.now());
    final storedDate = storage.currentDateKey;

    if (storedDate == null) {
      _dateKey = todayKey;
      _actions = storage.loadCurrentActions();
      await storage.saveCurrentDate(todayKey);
      notifyListeners();
      return;
    }

    if (storedDate != todayKey) {
      final previousActions = storage.loadCurrentActions();
      if (previousActions.isNotEmpty ||
          storage.loadResult(storedDate) == null) {
        _lastCompletedResult = _buildResult(storedDate, previousActions);
        await storage.saveResult(_lastCompletedResult!);

        if (storage.lastShownVerseDate != storedDate) {
          _pendingVerse = ForceVerseCatalog.forResult(
              _lastCompletedResult!.winner, storedDate);
        }
      }

      _dateKey = todayKey;
      _actions = <ForceAction>[];
      await storage.saveCurrentDate(todayKey);
      await storage.clearCurrentActions();
      notifyListeners();
      return;
    }

    _dateKey = todayKey;
    _actions = storage.loadCurrentActions();
    notifyListeners();
  }

  Future<void> addAction(String rawText) async {
    final parsed = parseAction(rawText);
    if (parsed == null) return;

    _actions = <ForceAction>[
      ..._actions,
      ForceAction(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        text: parsed.text,
        type: parsed.type,
        createdAt: DateTime.now(),
      ),
    ];

    await storage.saveCurrentActions(_actions);
    notifyListeners();
  }

  Future<void> dismissPendingVerse() async {
    final result = _lastCompletedResult;
    if (result != null) {
      await storage.saveLastShownVerseDate(result.dateKey);
    }
    _pendingVerse = null;
    notifyListeners();
  }

  ForceDayResult? resultForDate(DateTime date) {
    return storage.loadResult(_formatDate(date));
  }

  Map<String, ForceDayResult> resultsForMonth(DateTime month) {
    return {
      for (final result in storage.loadResultsForMonth(month))
        result.dateKey: result,
    };
  }

  static ForceActionDraft? parseAction(String rawText) {
    final trimmed = rawText.trim();
    if (trimmed.isEmpty) return null;

    final lower = trimmed.toLowerCase();
    ForceActionType? type;
    if (lower.contains('(bom)')) type = ForceActionType.good;
    if (lower.contains('(ruim)')) type = ForceActionType.bad;
    if (type == null) return null;

    final cleanText = trimmed
        .replaceAll(RegExp(r'\s*\((bom|ruim)\)\s*', caseSensitive: false), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    if (cleanText.isEmpty) return null;
    return ForceActionDraft(text: cleanText, type: type);
  }

  static String formatDateKey(DateTime date) => _formatDate(date);

  static int _calculateBluePercentage(List<ForceAction> actions) {
    final delta = actions.fold<int>(
      0,
      (value, action) => value + (action.isGood ? 5 : -5),
    );
    return (50 + delta).clamp(0, 100);
  }

  static ForceDayResult _buildResult(
      String dateKey, List<ForceAction> actions) {
    final bluePercentage = _calculateBluePercentage(actions);
    final goodActions = actions.where((action) => action.isGood).length;
    final badActions = actions.length - goodActions;

    return ForceDayResult(
      dateKey: dateKey,
      bluePercentage: bluePercentage,
      goodActions: goodActions,
      badActions: badActions,
      winner: bluePercentage > 50 ? ForceWinner.blue : ForceWinner.red,
      actions: actions,
      savedAt: DateTime.now(),
    );
  }

  static String _formatDate(DateTime date) {
    return '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}

class ForceActionDraft {
  final String text;
  final ForceActionType type;

  const ForceActionDraft({
    required this.text,
    required this.type,
  });
}
