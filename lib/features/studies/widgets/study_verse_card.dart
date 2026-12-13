import 'package:flutter/material.dart';

import '../../../data/book_names.dart';
import '../models/study_note.dart';
import '../models/study_verse.dart';

class StudyVerseCard extends StatelessWidget {
  final StudyVerse verse;
  final String verseText;
  final StudyNote? note;
  final VoidCallback onEditNote;

  const StudyVerseCard({
    super.key,
    required this.verse,
    required this.verseText,
    required this.note,
    required this.onEditNote,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final reference =
        '${bookNamesPt[verse.book] ?? verse.book} ${verse.chapter}:${verse.verse}';
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        color:
            cs.surfaceContainerHighest.withValues(alpha: isDark ? 0.16 : 0.42),
        border: Border.all(
            color: cs.outlineVariant.withValues(alpha: isDark ? 0.18 : 0.28)),
        boxShadow: [
          BoxShadow(
            blurRadius: 18,
            offset: const Offset(0, 10),
            color: Colors.black.withValues(alpha: isDark ? 0.18 : 0.06),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    reference,
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                ),
                IconButton(
                  tooltip: 'Anotacao do estudo',
                  onPressed: onEditNote,
                  icon: const Icon(Icons.edit_note),
                ),
              ],
            ),
            Text(verseText, style: const TextStyle(height: 1.38)),
            const SizedBox(height: 10),
            if (note != null && note!.text.trim().isNotEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: cs.primary.withValues(alpha: 0.10),
                  border: Border.all(color: cs.primary.withValues(alpha: 0.22)),
                ),
                child: Text(
                  note!.text,
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, height: 1.35),
                ),
              ),
            const SizedBox(height: 8),
            Text(
              'Adicionado em ${_formatDate(verse.addedAt)}',
              style: TextStyle(
                  fontSize: 12, color: cs.outline, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }
}
