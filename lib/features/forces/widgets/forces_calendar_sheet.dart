import 'package:flutter/material.dart';

import '../controllers/forces_controller.dart';
import '../models/force_day_result.dart';

class ForcesCalendarSheet extends StatefulWidget {
  final ForcesController controller;

  const ForcesCalendarSheet({
    super.key,
    required this.controller,
  });

  @override
  State<ForcesCalendarSheet> createState() => _ForcesCalendarSheetState();
}

class _ForcesCalendarSheetState extends State<ForcesCalendarSheet> {
  late DateTime _visibleMonth;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _visibleMonth = DateTime(now.year, now.month);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final results = widget.controller.resultsForMonth(_visibleMonth);
    final firstDay = DateTime(_visibleMonth.year, _visibleMonth.month, 1);
    final daysInMonth =
        DateTime(_visibleMonth.year, _visibleMonth.month + 1, 0).day;
    final leadingBlanks = firstDay.weekday % 7;
    final totalCells = leadingBlanks + daysInMonth;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: 'Mes anterior',
                  onPressed: () => setState(() {
                    _visibleMonth =
                        DateTime(_visibleMonth.year, _visibleMonth.month - 1);
                  }),
                  icon: const Icon(Icons.chevron_left),
                ),
                Expanded(
                  child: Text(
                    _monthLabel(_visibleMonth),
                    textAlign: TextAlign.center,
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w900),
                  ),
                ),
                IconButton(
                  tooltip: 'Proximo mes',
                  onPressed: () => setState(() {
                    _visibleMonth =
                        DateTime(_visibleMonth.year, _visibleMonth.month + 1);
                  }),
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
            const SizedBox(height: 10),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: totalCells,
              itemBuilder: (context, index) {
                if (index < leadingBlanks) return const SizedBox.shrink();

                final day = index - leadingBlanks + 1;
                final date =
                    DateTime(_visibleMonth.year, _visibleMonth.month, day);
                final key = ForcesController.formatDateKey(date);
                final result = results[key];

                return InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: result == null
                      ? null
                      : () => _showDayDetails(context, result),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 260),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      color: result == null
                          ? cs.surfaceContainerHighest.withValues(alpha: 0.36)
                          : (result.winner == ForceWinner.blue
                                  ? const Color(0xFF2563EB)
                                  : const Color(0xFFDC2626))
                              .withValues(alpha: 0.82),
                      border: Border.all(
                          color: cs.outlineVariant.withValues(alpha: 0.24)),
                    ),
                    child: Center(
                      child: Text(
                        day.toString(),
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          color: result == null ? cs.onSurface : Colors.white,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showDayDetails(BuildContext context, ForceDayResult result) {
    final winnerLabel = result.winner == ForceWinner.blue ? 'Azul' : 'Vermelho';

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(result.dateKey),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
                'Porcentagem: ${result.bluePercentage}% azul / ${result.redPercentage}% vermelho'),
            const SizedBox(height: 6),
            Text('Ações boas: ${result.goodActions}'),
            Text('Ações ruins: ${result.badActions}'),
            const SizedBox(height: 6),
            Text('Resultado: $winnerLabel',
                style: const TextStyle(fontWeight: FontWeight.w900)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fechar'),
          ),
        ],
      ),
    );
  }

  String _monthLabel(DateTime date) {
    const months = [
      'Janeiro',
      'Fevereiro',
      'Março',
      'Abril',
      'Maio',
      'Junho',
      'Julho',
      'Agosto',
      'Setembro',
      'Outubro',
      'Novembro',
      'Dezembro',
    ];
    return '${months[date.month - 1]} ${date.year}';
  }
}
