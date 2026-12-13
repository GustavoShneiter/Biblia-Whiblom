import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

import '../../../ui/app_theme.dart';
import '../../../ui/glass.dart';
import '../controllers/studies_controller.dart';
import '../repositories/studies_repository.dart';
import '../services/studies_storage_service.dart';
import '../widgets/study_card.dart';
import '../widgets/study_form_sheet.dart';
import 'study_detail_page.dart';

class StudiesPage extends StatefulWidget {
  const StudiesPage({super.key});

  @override
  State<StudiesPage> createState() => _StudiesPageState();
}

class _StudiesPageState extends State<StudiesPage> {
  late final StudiesController _controller;

  @override
  void initState() {
    super.initState();
    _controller = StudiesController(
      repository: StudiesRepository(
        storage: StudiesStorageService(Hive.box(StudiesStorageService.boxName)),
      ),
    );
    _controller.addListener(_onChanged);
    _controller.load();
  }

  @override
  void dispose() {
    _controller.removeListener(_onChanged);
    _controller.dispose();
    super.dispose();
  }

  void _onChanged() {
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
        title: const Text('Estudos Bíblicos'),
        actions: [
          IconButton(
            tooltip: 'Criar novo estudo',
            onPressed: _openCreateStudy,
            icon: const Icon(Icons.add),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: Container(
        decoration: background,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
          children: [
            GlassCard(
              blurSigma: isDark ? 16 : 14,
              useGradient: !isDark,
              tintOpacity: isDark ? 0.10 : 0.0,
              gradientColors: isDark ? null : lightGlassGradient,
              child: _controller.studies.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.symmetric(vertical: 26),
                      child: Column(
                        children: [
                          Icon(Icons.auto_stories,
                              size: 42,
                              color: Theme.of(context).colorScheme.primary),
                          const SizedBox(height: 12),
                          const Text(
                            'Nenhum estudo criado ainda.',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontWeight: FontWeight.w900),
                          ),
                          const SizedBox(height: 12),
                          FilledButton.icon(
                            onPressed: _openCreateStudy,
                            icon: const Icon(Icons.add),
                            label: const Text('Criar novo estudo'),
                          ),
                        ],
                      ),
                    )
                  : Column(
                      children: [
                        for (final study in _controller.studies)
                          StudyCard(
                            study: study,
                            onTap: () => Navigator.of(context)
                                .push(
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        StudyDetailPage(studyId: study.id),
                                  ),
                                )
                                .then((_) => _controller.load()),
                          ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  void _openCreateStudy() {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => StudyFormSheet(
        onSubmit: (data) async {
          await _controller.createStudy(
            title: data.title,
            description: data.description,
            color: data.color,
            icon: data.icon,
          );
        },
      ),
    );
  }
}
