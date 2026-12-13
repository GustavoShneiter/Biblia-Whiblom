import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

import '../../../ui/app_theme.dart';
import '../../../ui/glass.dart';
import '../controllers/forces_controller.dart';
import '../models/force_day_result.dart';
import '../models/force_verse.dart';
import '../services/forces_storage_service.dart';
import '../widgets/force_action_chat.dart';
import '../widgets/force_balance_bar.dart';
import '../widgets/forces_calendar_sheet.dart';
import '../widgets/forces_settings_sheet.dart';

class ForcesPage extends StatefulWidget {
  const ForcesPage({super.key});

  @override
  State<ForcesPage> createState() => _ForcesPageState();
}

class _ForcesPageState extends State<ForcesPage> {
  late final ForcesController _controller;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _controller = ForcesController(
      storage: ForcesStorageService(Hive.box(ForcesStorageService.boxName)),
    );
    _controller.addListener(_onControllerChanged);
    _load();
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerChanged);
    _controller.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    await _controller.load();
    if (!mounted) return;
    setState(() => _loading = false);
    _showPendingVerseIfNeeded();
  }

  void _onControllerChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final settings = Hive.box('settings');
    final themeKey =
        (settings.get(AppTheme.kThemeKey) ?? AppTheme.brownWhite).toString();
    final primary = AppTheme.primaryForKey(themeKey);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background = isDark
        ? BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                primary.withValues(alpha: 0.26),
                const Color(0xFF0B0F19),
                primary.withValues(alpha: 0.16),
              ],
            ),
          )
        : const BoxDecoration(color: Colors.white);
    final lightGlassGradient = [
      Colors.white.withValues(alpha: 0.78),
      primary.withValues(alpha: 0.16),
    ];

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Voltar',
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back),
        ),
        title: const Text('Forças do Dia'),
        actions: [
          IconButton(
            tooltip: 'Configurações',
            onPressed: _openSettings,
            icon: const Icon(Icons.settings),
          ),
          IconButton(
            tooltip: 'Calendário',
            onPressed: _openCalendar,
            icon: const Icon(Icons.calendar_month),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: Container(
        decoration: background,
        child: SafeArea(
          top: false,
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
                  child: Column(
                    children: [
                      GlassCard(
                        blurSigma: isDark ? 16 : 14,
                        useGradient: !isDark,
                        tintOpacity: isDark ? 0.10 : 0.0,
                        gradientColors: isDark ? null : lightGlassGradient,
                        child: ForceBalanceBar(
                          bluePercentage: _controller.bluePercentage,
                          redPercentage: _controller.redPercentage,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Expanded(
                        child: GlassCard(
                          blurSigma: isDark ? 16 : 14,
                          useGradient: !isDark,
                          tintOpacity: isDark ? 0.10 : 0.0,
                          gradientColors: isDark ? null : lightGlassGradient,
                          child: ForceActionChat(
                            actions: _controller.actions,
                            onSend: (text) async {
                              final beforeCount = _controller.actions.length;
                              await _controller.addAction(text);
                              if (!mounted) return;
                              if (_controller.actions.length == beforeCount) {
                                _showTagMessage();
                              }
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }

  void _openCalendar() {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => ForcesCalendarSheet(controller: _controller),
    );
  }

  void _openSettings() {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => const ForcesSettingsSheet(),
    );
  }

  void _showTagMessage() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
          content: Text('Use (bom) ou (ruim) para registrar a ação.')),
    );
  }

  void _showPendingVerseIfNeeded() {
    final verse = _controller.pendingVerse;
    final result = _controller.lastCompletedResult;
    if (verse == null || result == null) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _showVerseDialog(verse, result);
    });
  }

  Future<void> _showVerseDialog(ForceVerse verse, ForceDayResult result) async {
    final title = result.winner == ForceWinner.blue
        ? 'Azul venceu'
        : 'Momento de reflexão';

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(verse.text,
                style: const TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 10),
            Text(verse.reference),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Amém'),
          ),
        ],
      ),
    );

    await _controller.dismissPendingVerse();
  }
}
