import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

import 'app_theme.dart';
import 'glass.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late final Box settings;

  @override
  void initState() {
    super.initState();
    settings = Hive.box('settings');
  }

  ThemeMode _parseThemeMode(String? v) {
    switch ((v ?? 'system').toLowerCase()) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      case 'system':
      default:
        return ThemeMode.system;
    }
  }

  String _themeModeKey(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.system:
      default:
        return 'system';
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    final fontSize = (settings.get('fontSize') ?? 17).toDouble();
    final lineHeight = (settings.get('lineHeight') ?? 1.5).toDouble();
    final immersive = settings.get('immersiveReader') == true;

    final themeKey =
        (settings.get(AppTheme.kThemeKey) ?? AppTheme.brownWhite).toString();
    final themeMode = _parseThemeMode(settings.get('themeMode')?.toString());
    final installedThemes = List<String>.from(
      settings.get('installedThemes') ?? <String>[],
    );

    final systemDark = Theme.of(context).brightness == Brightness.dark;
    final isCurrentlyDark = themeMode == ThemeMode.dark ||
        (themeMode == ThemeMode.system && systemDark);

    final primary = AppTheme.primaryForKey(themeKey);

    final background = isCurrentlyDark
        ? BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                primary.withOpacity(0.26),
                const Color(0xFF0B0F19),
                primary.withOpacity(0.16),
              ],
            ),
          )
        : const BoxDecoration(color: Colors.white);

    final lightGlassGradient = [
      Colors.white.withOpacity(0.78),
      primary.withOpacity(0.16),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Configurações'),
      ),
      body: Container(
        decoration: background,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
          children: [
            _SectionTitle(
                title: 'Aparência',
                icon: Icons.auto_awesome,
                color: cs.primary),
            const SizedBox(height: 10),
            GlassCard(
              blurSigma: isCurrentlyDark ? 16 : 14,
              useGradient: !isCurrentlyDark,
              tintOpacity: isCurrentlyDark ? 0.10 : 0.0,
              gradientColors: isCurrentlyDark ? null : lightGlassGradient,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Modo', style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      _ModeChip(
                        label: 'Sistema',
                        selected: themeMode == ThemeMode.system,
                        icon: Icons.settings_suggest,
                        onTap: () {
                          settings.put('themeMode', 'system');
                          setState(() {});
                        },
                      ),
                      _ModeChip(
                        label: 'Claro',
                        selected: themeMode == ThemeMode.light,
                        icon: Icons.light_mode,
                        onTap: () {
                          settings.put('themeMode', 'light');
                          setState(() {});
                        },
                      ),
                      _ModeChip(
                        label: 'Escuro',
                        selected: themeMode == ThemeMode.dark,
                        icon: Icons.dark_mode,
                        onTap: () {
                          settings.put('themeMode', 'dark');
                          setState(() {});
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Dica: você também pode alternar pelo botão de lua/sol na Home.',
                    style: TextStyle(
                        fontSize: 12,
                        color: Theme.of(context).colorScheme.outline),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            _SectionTitle(
                title: 'Leitura', icon: Icons.menu_book, color: cs.primary),
            const SizedBox(height: 10),
            GlassCard(
              blurSigma: isCurrentlyDark ? 16 : 14,
              useGradient: !isCurrentlyDark,
              tintOpacity: isCurrentlyDark ? 0.10 : 0.0,
              gradientColors: isCurrentlyDark ? null : lightGlassGradient,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Tamanho da fonte',
                      style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 8),
                  Slider(
                    value: fontSize,
                    min: 14,
                    max: 24,
                    divisions: 10,
                    label: fontSize.toStringAsFixed(0),
                    onChanged: (v) {
                      settings.put('fontSize', v);
                      setState(() {});
                    },
                  ),
                  const SizedBox(height: 8),
                  Text('Altura da linha',
                      style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 8),
                  Slider(
                    value: lineHeight,
                    min: 1.2,
                    max: 2.0,
                    divisions: 8,
                    label: lineHeight.toStringAsFixed(2),
                    onChanged: (v) {
                      settings.put('lineHeight', v);
                      setState(() {});
                    },
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    value: immersive,
                    onChanged: (v) {
                      settings.put('immersiveReader', v);
                      setState(() {});
                    },
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Modo leitura limpa'),
                    subtitle: const Text(
                        'Esconde o header ao rolar e deixa a leitura mais clean.'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            _SectionTitle(
                title: 'Temas',
                icon: Icons.palette_outlined,
                color: cs.primary),
            const SizedBox(height: 10),
            GlassCard(
              blurSigma: isCurrentlyDark ? 16 : 14,
              useGradient: !isCurrentlyDark,
              tintOpacity: isCurrentlyDark ? 0.10 : 0.0,
              gradientColors: isCurrentlyDark ? null : lightGlassGradient,
              child: Column(
                children: [
                  for (final opt in AppTheme.themeOptions()) ...[
                    _ThemeOptionTile(
                      name: opt['name']!,
                      selected: themeKey == opt['key'],
                      swatch: AppTheme.primaryForKey(opt['key']!),
                      onTap: () {
                        settings.put(AppTheme.kThemeKey, opt['key']);
                        settings.put('themeMode', _themeModeKey(themeMode));
                        setState(() {});
                      },
                    ),
                    if (opt != AppTheme.themeOptions().last)
                      Divider(
                          height: 18, color: Theme.of(context).dividerColor),
                  ]
                ],
              ),
            ),
            const SizedBox(height: 18),
            _SectionTitle(
              title: 'Coleção premium',
              icon: Icons.auto_awesome,
              color: cs.primary,
            ),
            const SizedBox(height: 10),
            for (final opt in AppTheme.premiumThemeOptions()) ...[
              _PremiumThemeCard(
                name: opt['name']!,
                subtitle: opt['subtitle']!,
                themeKey: opt['key']!,
                selected: themeKey == opt['key'],
                installed: installedThemes.contains(opt['key']),
                onDownload: () {
                  final next = {...installedThemes, opt['key']!}.toList();
                  settings.put('installedThemes', next);
                  setState(() {});
                },
                onUse: () {
                  settings.put(AppTheme.kThemeKey, opt['key']);
                  settings.put('themeMode', _themeModeKey(themeMode));
                  setState(() {});
                },
              ),
              const SizedBox(height: 12),
            ],
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;

  const _SectionTitle({
    required this.title,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 10),
        Text(title, style: Theme.of(context).textTheme.titleMedium),
      ],
    );
  }
}

class _ModeChip extends StatelessWidget {
  final String label;
  final bool selected;
  final IconData icon;
  final VoidCallback onTap;

  const _ModeChip({
    required this.label,
    required this.selected,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          color: selected
              ? cs.primary.withOpacity(0.14)
              : cs.surfaceContainerHighest.withOpacity(0.30),
          border: Border.all(
            color: selected
                ? cs.primary.withOpacity(0.55)
                : cs.outlineVariant.withOpacity(0.35),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: selected ? cs.primary : cs.outline),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: selected ? cs.primary : cs.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ThemeOptionTile extends StatelessWidget {
  final String name;
  final bool selected;
  final Color swatch;
  final VoidCallback onTap;

  const _ThemeOptionTile({
    required this.name,
    required this.selected,
    required this.swatch,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        child: Row(
          children: [
            Container(
                width: 18,
                height: 18,
                decoration:
                    BoxDecoration(color: swatch, shape: BoxShape.circle)),
            const SizedBox(width: 10),
            Expanded(
              child: Text(name,
                  style: TextStyle(
                      fontWeight: FontWeight.w800, color: cs.onSurface)),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: selected ? cs.primary : Colors.transparent,
                shape: BoxShape.circle,
                border: Border.all(
                    color: selected
                        ? cs.primary
                        : cs.outlineVariant.withOpacity(0.6)),
              ),
              child: selected
                  ? const Icon(Icons.check, size: 14, color: Colors.white)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _PremiumThemeCard extends StatelessWidget {
  final String name;
  final String subtitle;
  final String themeKey;
  final bool selected;
  final bool installed;
  final VoidCallback onDownload;
  final VoidCallback onUse;

  const _PremiumThemeCard({
    required this.name,
    required this.subtitle,
    required this.themeKey,
    required this.selected,
    required this.installed,
    required this.onDownload,
    required this.onUse,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = AppTheme.primaryForKey(themeKey);

    return GlassCard(
      blurSigma: isDark ? 16 : 14,
      useGradient: true,
      tintOpacity: isDark ? 0.11 : 0.06,
      gradientColors: AppTheme.glassGradientForKey(themeKey, theme.brightness),
      child: Row(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [primary.withOpacity(0.9), primary.withOpacity(0.28)],
              ),
              border: Border.all(color: Colors.white.withOpacity(0.38)),
            ),
            child: Icon(
              themeKey == AppTheme.liquidGlass
                  ? Icons.water_drop_outlined
                  : themeKey == AppTheme.premiumGold
                      ? Icons.workspace_premium_outlined
                      : Icons.diamond_outlined,
              color: Colors.white,
              size: 27,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontWeight: FontWeight.w900)),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style:
                      TextStyle(fontSize: 12, color: theme.colorScheme.outline),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (selected)
            Icon(Icons.check_circle_rounded, color: primary)
          else if (installed)
            IconButton(
              tooltip: 'Usar tema',
              onPressed: onUse,
              icon: Icon(Icons.play_circle_fill_rounded, color: primary),
            )
          else
            IconButton(
              tooltip: 'Baixar tema',
              onPressed: onDownload,
              icon: Icon(Icons.download_rounded, color: primary),
            ),
        ],
      ),
    );
  }
}
