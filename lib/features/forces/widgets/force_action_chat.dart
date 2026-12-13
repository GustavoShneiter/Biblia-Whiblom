import 'package:flutter/material.dart';

import '../models/force_action.dart';

class ForceActionChat extends StatefulWidget {
  final List<ForceAction> actions;
  final Future<void> Function(String text) onSend;

  const ForceActionChat({
    super.key,
    required this.actions,
    required this.onSend,
  });

  @override
  State<ForceActionChat> createState() => _ForceActionChatState();
}

class _ForceActionChatState extends State<ForceActionChat> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    await widget.onSend(text);
    _controller.clear();
  }

  void _quickAction(String text) {
    _controller.text = text;
    _controller.selection =
        TextSelection.collapsed(offset: _controller.text.length);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: widget.actions.isEmpty
              ? Center(
                  child: Text(
                    'Nenhuma ação registrada hoje.',
                    style: TextStyle(
                        color: cs.outline, fontWeight: FontWeight.w700),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.only(top: 8, bottom: 12),
                  itemCount: widget.actions.length,
                  itemBuilder: (context, index) {
                    final action = widget.actions[index];
                    return _ActionBubble(action: action);
                  },
                ),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ActionChip(
              label: const Text('Orei'),
              avatar: const Icon(Icons.self_improvement, size: 18),
              onPressed: () => _quickAction('Orei (bom)'),
            ),
            ActionChip(
              label: const Text('Ajudei'),
              avatar: const Icon(Icons.volunteer_activism, size: 18),
              onPressed: () => _quickAction('Ajudei uma pessoa (bom)'),
            ),
            ActionChip(
              label: const Text('Xinguei'),
              avatar: const Icon(Icons.warning_amber, size: 18),
              onPressed: () => _quickAction('Xinguei (ruim)'),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                minLines: 1,
                maxLines: 3,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _send(),
                decoration: const InputDecoration(
                  hintText: 'Digite uma ação com (bom) ou (ruim)',
                ),
              ),
            ),
            const SizedBox(width: 10),
            IconButton.filled(
              tooltip: 'Enviar',
              onPressed: _send,
              icon: const Icon(Icons.send),
            ),
          ],
        ),
      ],
    );
  }
}

class _ActionBubble extends StatelessWidget {
  final ForceAction action;

  const _ActionBubble({required this.action});

  @override
  Widget build(BuildContext context) {
    final isGood = action.isGood;
    final cs = Theme.of(context).colorScheme;
    final bubbleColor = isGood
        ? const Color(0xFF2563EB).withValues(
            alpha:
                Theme.of(context).brightness == Brightness.dark ? 0.34 : 0.16)
        : const Color(0xFFDC2626).withValues(
            alpha:
                Theme.of(context).brightness == Brightness.dark ? 0.32 : 0.14);
    final borderColor =
        isGood ? const Color(0xFF60A5FA) : const Color(0xFFF87171);

    return Align(
      alignment: isGood ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 300),
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 9),
          decoration: BoxDecoration(
            color: bubbleColor,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(18),
              topRight: const Radius.circular(18),
              bottomLeft: Radius.circular(isGood ? 18 : 4),
              bottomRight: Radius.circular(isGood ? 4 : 18),
            ),
            border: Border.all(color: borderColor.withValues(alpha: 0.35)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                action.text,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              Text(
                '${action.createdAt.hour.toString().padLeft(2, '0')}:${action.createdAt.minute.toString().padLeft(2, '0')}',
                style: TextStyle(
                    fontSize: 11,
                    color: cs.outline,
                    fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
