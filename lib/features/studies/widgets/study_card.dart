import 'package:flutter/material.dart';

import '../models/study.dart';
import '../models/study_icon_catalog.dart';

class StudyCard extends StatelessWidget {
  final Study study;
  final VoidCallback onTap;

  const StudyCard({
    super.key,
    required this.study,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = Color(study.colorValue);
    final cs = Theme.of(context).colorScheme;
    final icon = StudyIconCatalog.fromCodePoint(study.iconCodePoint);

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            color: cs.surfaceContainerHighest
                .withValues(alpha: isDark ? 0.16 : 0.42),
            border: Border.all(
                color:
                    cs.outlineVariant.withValues(alpha: isDark ? 0.18 : 0.28)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    color: color.withValues(alpha: 0.16),
                    border: Border.all(color: color.withValues(alpha: 0.35)),
                  ),
                  child: Icon(icon, color: color),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        study.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontWeight: FontWeight.w900, fontSize: 16),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${study.verseCount} versiculos  •  ${study.noteCount} anotacoes',
                        style: TextStyle(
                            fontSize: 12,
                            color: cs.outline,
                            fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Atualizado em ${_formatDateTime(study.updatedAt)}',
                        style: TextStyle(fontSize: 12, color: cs.outline),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(Icons.chevron_right, color: cs.outline),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatDateTime(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '$day/$month/${date.year} $hour:$minute';
  }
}
