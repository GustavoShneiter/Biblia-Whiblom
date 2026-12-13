import 'package:flutter/material.dart';

import '../models/spiritual_level.dart';

class ForcesSettingsSheet extends StatelessWidget {
  const ForcesSettingsSheet({super.key});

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
              'Configurações',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.balance, color: cs.primary),
              title: const Text('Peso das ações'),
              subtitle: const Text('Boas e ruins valem 5% nesta versão.'),
            ),
            const Divider(),
            Text(
              'Níveis espirituais',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 8),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: SpiritualLevelCatalog.levels.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final level = SpiritualLevelCatalog.levels[index];
                  return Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      color: cs.surfaceContainerHighest.withValues(alpha: 0.42),
                      border: Border.all(
                          color: cs.outlineVariant.withValues(alpha: 0.28)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.military_tech, color: cs.primary),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(level.name,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w900)),
                              const SizedBox(height: 3),
                              Text(
                                level.description,
                                style: TextStyle(
                                    fontSize: 12,
                                    color: cs.outline,
                                    fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          '${level.requiredBlueDays}d',
                          style: TextStyle(
                              fontWeight: FontWeight.w900, color: cs.primary),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
