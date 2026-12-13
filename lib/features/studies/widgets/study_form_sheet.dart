import 'package:flutter/material.dart';

import '../models/study_icon_catalog.dart';

class StudyFormData {
  final String title;
  final String description;
  final Color color;
  final IconData icon;

  const StudyFormData({
    required this.title,
    required this.description,
    required this.color,
    required this.icon,
  });
}

class StudyFormSheet extends StatefulWidget {
  final Future<void> Function(StudyFormData data) onSubmit;

  const StudyFormSheet({
    super.key,
    required this.onSubmit,
  });

  @override
  State<StudyFormSheet> createState() => _StudyFormSheetState();
}

class _StudyFormSheetState extends State<StudyFormSheet> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  Color _selectedColor = const Color(0xFF2563EB);
  IconData _selectedIcon = Icons.auto_stories;
  bool _saving = false;

  final List<Color> _colors = const [
    Color(0xFF2563EB),
    Color(0xFF7A4E2D),
    Color(0xFF1B7F4B),
    Color(0xFFB42318),
    Color(0xFF7C3AED),
    Color(0xFFB45309),
    Color(0xFF0F766E),
  ];

  final List<IconData> _icons = StudyIconCatalog.icons;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final title = _titleController.text.trim();
    if (title.isEmpty || _saving) return;

    setState(() => _saving = true);
    await widget.onSubmit(
      StudyFormData(
        title: title,
        description: _descriptionController.text.trim(),
        color: _selectedColor,
        icon: _selectedIcon,
      ),
    );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          18,
          6,
          18,
          18 + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Criar novo estudo',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _titleController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Titulo',
                  hintText: 'A Volta de Jesus',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _descriptionController,
                minLines: 2,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Descricao',
                  hintText: 'Profecias, textos e anotacoes sobre o tema.',
                ),
              ),
              const SizedBox(height: 16),
              Text('Cor',
                  style: Theme.of(context)
                      .textTheme
                      .labelLarge
                      ?.copyWith(fontWeight: FontWeight.w900)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final color in _colors)
                    InkWell(
                      borderRadius: BorderRadius.circular(999),
                      onTap: () => setState(() => _selectedColor = color),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: _selectedColor == color
                                ? cs.onSurface
                                : Colors.transparent,
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Text('Icone',
                  style: Theme.of(context)
                      .textTheme
                      .labelLarge
                      ?.copyWith(fontWeight: FontWeight.w900)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final icon in _icons)
                    InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => setState(() => _selectedIcon = icon),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          color: _selectedIcon == icon
                              ? _selectedColor.withValues(alpha: 0.20)
                              : cs.surfaceContainerHighest
                                  .withValues(alpha: 0.46),
                          border: Border.all(
                            color: _selectedIcon == icon
                                ? _selectedColor
                                : cs.outlineVariant.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Icon(icon, color: _selectedColor),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _saving ? null : _submit,
                  icon: const Icon(Icons.add),
                  label: Text(_saving ? 'Salvando...' : 'Criar estudo'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
