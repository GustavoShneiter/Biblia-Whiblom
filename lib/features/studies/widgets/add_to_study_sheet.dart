import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

import '../controllers/studies_controller.dart';
import '../models/study_icon_catalog.dart';
import '../repositories/studies_repository.dart';
import '../services/studies_storage_service.dart';
import 'study_form_sheet.dart';

class AddToStudySheet extends StatefulWidget {
  final String book;
  final int chapter;
  final int verse;

  const AddToStudySheet({
    super.key,
    required this.book,
    required this.chapter,
    required this.verse,
  });

  @override
  State<AddToStudySheet> createState() => _AddToStudySheetState();
}

class _AddToStudySheetState extends State<AddToStudySheet> {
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
    final cs = Theme.of(context).colorScheme;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 6, 18, 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Adicionar ao estudo',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 8),
            Text(
              '${widget.book} ${widget.chapter}:${widget.verse}',
              style: TextStyle(color: cs.outline, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            if (_controller.studies.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 18),
                child: Center(
                  child: Text(
                    'Nenhum estudo criado ainda.',
                    style: TextStyle(
                        color: cs.outline, fontWeight: FontWeight.w700),
                  ),
                ),
              )
            else
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: _controller.studies.length,
                  itemBuilder: (context, index) {
                    final study = _controller.studies[index];
                    final color = Color(study.colorValue);
                    final icon =
                        StudyIconCatalog.fromCodePoint(study.iconCodePoint);

                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        backgroundColor: color.withValues(alpha: 0.16),
                        child: Icon(icon, color: color),
                      ),
                      title: Text(study.title,
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                      subtitle: Text('${study.verseCount} versiculos'),
                      onTap: () => _selectStudy(study.id),
                    );
                  },
                ),
              ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.tonalIcon(
                onPressed: _openCreateStudy,
                icon: const Icon(Icons.add),
                label: const Text('Criar novo estudo'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _selectStudy(String studyId) async {
    final messenger = ScaffoldMessenger.of(context);

    await _controller.addVerseToStudy(
      studyId: studyId,
      book: widget.book,
      chapter: widget.chapter,
      verse: widget.verse,
    );
    if (!mounted) return;
    Navigator.pop(context);
    messenger.showSnackBar(
      const SnackBar(content: Text('Versiculo adicionado ao estudo.')),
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
