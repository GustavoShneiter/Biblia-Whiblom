import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'app_theme.dart';
import 'theme_art.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});
  @override
  Widget build(BuildContext context) {
    final settings = Hive.box('settings');
    return ValueListenableBuilder(
        valueListenable: settings.listenable(),
        builder: (context, box, _) {
          final selected =
              AppTheme.normalize(settings.get(AppTheme.kThemeKey)?.toString());
          return Scaffold(
              appBar: AppBar(title: const Text('Configurações')),
              body: ListView(padding: const EdgeInsets.all(20), children: [
                Text('Aparência',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 16),
                Wrap(spacing: 8, children: [
                  for (final entry in {
                    'system': 'Sistema',
                    'light': 'Claro',
                    'dark': 'Escuro'
                  }.entries)
                    ChoiceChip(
                        label: Text(entry.value),
                        selected: (settings.get('themeMode') ?? 'system') ==
                            entry.key,
                        onSelected: (_) async {
                          await settings.put('themeMode', entry.key);
                        })
                ]),
                const SizedBox(height: 24),
                Text('Temas', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 12),
                for (final option in AppTheme.themeOptions())
                  Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Semantics(
                          selected: selected == option['key'],
                          child: Card(
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                  side: BorderSide(
                                      color: selected == option['key']
                                          ? Theme.of(context)
                                              .colorScheme
                                              .primary
                                          : Theme.of(context)
                                              .colorScheme
                                              .outlineVariant,
                                      width:
                                          selected == option['key'] ? 2 : 1)),
                              child: InkWell(
                                  borderRadius: BorderRadius.circular(20),
                                  onTap: () async {
                                    await settings.put(
                                        AppTheme.kThemeKey, option['key']);
                                  },
                                  child: Padding(
                                      padding: const EdgeInsets.all(14),
                                      child: Row(children: [
                                        Container(
                                            width: 100,
                                            height: 80,
                                            decoration: BoxDecoration(
                                                color: AppTheme.hero(
                                                    option['key']!),
                                                borderRadius:
                                                    BorderRadius.circular(12)),
                                            child: ThemeArt(
                                                themeKey: option['key'])),
                                        const SizedBox(width: 16),
                                        Expanded(
                                            child: Text(option['name']!,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .titleMedium)),
                                        if (selected == option['key'])
                                          const Icon(Icons.check_circle,
                                              semanticLabel: 'Tema selecionado')
                                      ])))))),
                const SizedBox(height: 16),
                Text('Leitura', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 12),
                const Text('Tamanho da fonte'),
                Slider(
                    value: (settings.get('fontSize') ?? 17).toDouble(),
                    min: 14,
                    max: 24,
                    divisions: 10,
                    label: (settings.get('fontSize') ?? 17).toString(),
                    onChanged: (v) => settings.put('fontSize', v)),
                const Text('Altura da linha'),
                Slider(
                    value: (settings.get('lineHeight') ?? 1.5).toDouble(),
                    min: 1.2,
                    max: 2,
                    divisions: 8,
                    onChanged: (v) => settings.put('lineHeight', v)),
                SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Modo leitura limpa'),
                    subtitle:
                        const Text('Ocultar o cabeçalho ao rolar a leitura.'),
                    value: settings.get('immersiveReader') == true,
                    onChanged: (v) => settings.put('immersiveReader', v)),
              ]));
        });
  }
}
