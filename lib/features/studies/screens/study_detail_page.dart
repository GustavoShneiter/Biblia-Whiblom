import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

import '../../../data/bible_loader.dart';
import '../../../data/book_names.dart';
import '../../../ui/app_theme.dart';
import '../../../ui/bible_page.dart';
import '../../../ui/glass.dart';
import '../controllers/study_detail_controller.dart';
import '../models/study_icon_catalog.dart';
import '../models/study_verse.dart';
import '../repositories/studies_repository.dart';
import '../services/studies_storage_service.dart';
import '../widgets/study_verse_card.dart';

class StudyDetailPage extends StatefulWidget {
  final String studyId;

  const StudyDetailPage({
    super.key,
    required this.studyId,
  });

  @override
  State<StudyDetailPage> createState() => _StudyDetailPageState();
}

class _StudyDetailPageState extends State<StudyDetailPage> {
  late final StudyDetailController _controller;
  BibleData? _bibleData;
  bool _loadingBible = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller = StudyDetailController(
      studyId: widget.studyId,
      repository: StudiesRepository(
        storage: StudiesStorageService(Hive.box(StudiesStorageService.boxName)),
      ),
    );
    _controller.addListener(_onChanged);
    _controller.load();
    _loadBible();
  }

  @override
  void dispose() {
    _controller.removeListener(_onChanged);
    _controller.dispose();
    super.dispose();
  }

  Future<void> _loadBible() async {
    try {
      final data = await BibleLoader.loadFromAssets('assets/biblia/nvi.json');
      if (!mounted) return;
      setState(() {
        _bibleData = data;
        _loadingBible = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loadingBible = false;
      });
    }
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final study = _controller.study;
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

    if (_loadingBible) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_error != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Estudo')),
        body: Center(child: Text(_error!)),
      );
    }

    if (study == null || _bibleData == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Estudo')),
        body: const Center(child: Text('Estudo nao encontrado.')),
      );
    }

    final stats = _controller.stats();
    final visibleVerses = _controller.visibleVerses(_verseText);
    final studyColor = Color(study.colorValue);

    return Scaffold(
      appBar: AppBar(
        title: Text(study.title),
        actions: [
          IconButton(
            tooltip: 'Adicionar conteudo',
            onPressed: _openAddContent,
            icon: const Icon(Icons.add),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: Container(
        decoration: background,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
          children: [
            GlassCard(
              blurSigma: isDark ? 16 : 14,
              useGradient: !isDark,
              tintOpacity: isDark ? 0.10 : 0.0,
              gradientColors: isDark ? null : lightGlassGradient,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(17),
                          color: studyColor.withValues(alpha: 0.16),
                          border: Border.all(
                              color: studyColor.withValues(alpha: 0.35)),
                        ),
                        child: Icon(
                          StudyIconCatalog.fromCodePoint(study.iconCodePoint),
                          color: studyColor,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              study.title,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(fontWeight: FontWeight.w900),
                            ),
                            if (study.description.trim().isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                study.description,
                                style: TextStyle(
                                    color:
                                        Theme.of(context).colorScheme.outline,
                                    fontWeight: FontWeight.w700),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _StatChip(
                          label: 'Versiculos',
                          value: stats.verseCount.toString()),
                      _StatChip(
                          label: 'Anotacoes',
                          value: stats.noteCount.toString()),
                      _StatChip(
                          label: 'Criado', value: _formatDate(stats.createdAt)),
                      _StatChip(
                          label: 'Atualizado',
                          value: _formatDate(stats.updatedAt)),
                      _StatChip(label: 'Livro', value: stats.mostUsedBook),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            GlassCard(
              blurSigma: isDark ? 16 : 14,
              useGradient: !isDark,
              tintOpacity: isDark ? 0.10 : 0.0,
              gradientColors: isDark ? null : lightGlassGradient,
              child: Column(
                children: [
                  TextField(
                    onChanged: _controller.updateQuery,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.search),
                      hintText: 'Pesquisar livro, capitulo, texto ou anotacao',
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<StudyVerseSort>(
                    initialValue: _controller.sort,
                    decoration: const InputDecoration(labelText: 'Filtro'),
                    items: const [
                      DropdownMenuItem(
                          value: StudyVerseSort.newest,
                          child: Text('Mais recentes')),
                      DropdownMenuItem(
                          value: StudyVerseSort.oldest,
                          child: Text('Mais antigos')),
                      DropdownMenuItem(
                          value: StudyVerseSort.book, child: Text('Livro')),
                      DropdownMenuItem(
                          value: StudyVerseSort.canonical,
                          child: Text('Ordem canonica')),
                      DropdownMenuItem(
                          value: StudyVerseSort.alphabetical,
                          child: Text('Ordem alfabetica')),
                    ],
                    onChanged: (value) {
                      if (value != null) _controller.updateSort(value);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            if (study.notes.isNotEmpty) ...[
              GlassCard(
                blurSigma: isDark ? 16 : 14,
                useGradient: !isDark,
                tintOpacity: isDark ? 0.10 : 0.0,
                gradientColors: isDark ? null : lightGlassGradient,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Anotacoes',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w900,
                          ),
                    ),
                    const SizedBox(height: 10),
                    for (final note in study.notes.where(
                      (item) => item.text.trim().isNotEmpty,
                    ))
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.edit_note, size: 18, color: studyColor),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                note.text,
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  height: 1.35,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
            ],
            if (visibleVerses.isEmpty)
              GlassCard(
                blurSigma: isDark ? 16 : 14,
                useGradient: !isDark,
                tintOpacity: isDark ? 0.10 : 0.0,
                gradientColors: isDark ? null : lightGlassGradient,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Center(
                    child: Text(
                      study.verses.isEmpty
                          ? 'Nenhum versiculo neste estudo.'
                          : 'Nenhum resultado encontrado.',
                      style: const TextStyle(fontWeight: FontWeight.w900),
                    ),
                  ),
                ),
              )
            else
              for (final verse in visibleVerses)
                StudyVerseCard(
                  verse: verse,
                  verseText: _verseText(verse),
                  note: _controller.noteForVerse(verse),
                  onEditNote: () => _editVerseNote(verse),
                ),
          ],
        ),
      ),
    );
  }

  String _verseText(StudyVerse verse) {
    return _bibleData?.versesOf(verse.book, verse.chapter)[verse.verse] ?? '';
  }

  Future<void> _editVerseNote(StudyVerse verse) async {
    final note = _controller.noteForVerse(verse);
    final textController = TextEditingController(text: note?.text ?? '');
    final reference =
        '${bookNamesPt[verse.book] ?? verse.book} ${verse.chapter}:${verse.verse}';

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(reference),
        content: TextField(
          controller: textController,
          minLines: 4,
          maxLines: 7,
          decoration:
              const InputDecoration(hintText: 'Anotacao deste estudo...'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              await _controller.updateVerseNote(verseId: verse.id, text: '');
              if (mounted) Navigator.pop(context);
            },
            child: const Text('Limpar'),
          ),
          FilledButton(
            onPressed: () async {
              await _controller.updateVerseNote(
                  verseId: verse.id, text: textController.text);
              if (mounted) Navigator.pop(context);
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );

    textController.dispose();
  }

  void _openAddContent() {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 6, 18, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.menu_book),
                title: const Text('Abrir Biblia'),
                subtitle: const Text(
                    'Escolha um versiculo e use Adicionar ao estudo.'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.of(context)
                      .push(
                        MaterialPageRoute(builder: (_) => const BiblePage()),
                      )
                      .then((_) => _controller.load());
                },
              ),
              const ListTile(
                leading: Icon(Icons.ios_share),
                title: Text('Exportacao'),
                subtitle: Text(
                    'PDF, texto e compartilhamento preparados para futura versao.'),
                enabled: false,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '-';
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final String value;

  const _StatChip({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        color: cs.surfaceContainerHighest.withValues(alpha: 0.46),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.28)),
      ),
      child: RichText(
        text: TextSpan(
          style: TextStyle(color: cs.onSurface, fontSize: 12),
          children: [
            TextSpan(
                text: '$label: ',
                style: const TextStyle(fontWeight: FontWeight.w700)),
            TextSpan(
                text: value,
                style: const TextStyle(fontWeight: FontWeight.w900)),
          ],
        ),
      ),
    );
  }
}
