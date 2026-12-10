import 'package:flutter/material.dart';
import '../utils/initial_capital_formatter.dart';
import '../models/emotions.dart';
import '../styles.dart';

class EmotionPicker extends StatefulWidget {
  const EmotionPicker({
    super.key,
    required this.selected,
    required this.onChanged,
    this.selectedColor = DS.chipSelectedMeal,
    this.accentColor = DS.textPrimary,
    this.softColor = Colors.white,
    this.title,
  });

  final String? selected;
  final ValueChanged<String?> onChanged;
  final Color selectedColor;
  final Color accentColor;
  final Color softColor;
  final String? title;

  @override
  State<EmotionPicker> createState() => _EmotionPickerState();
}

class _EmotionPickerState extends State<EmotionPicker> {
  static final _alphabeticalEmotions = List<EmotionItem>.of(kEmotions)
    ..sort((a, b) => a.label.toLowerCase().compareTo(b.label.toLowerCase()));

  void _toggle(String label) {
    if (widget.selected == label) {
      widget.onChanged(null);
    } else {
      widget.onChanged(label);
    }
  }

  Future<void> _addCustom() async {
    final controller = TextEditingController();

    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFFFFFCF7),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(26),
        ),
        title: const Text(
          'Altra emozione',
          style: TextStyle(
            fontWeight: FontWeight.w900,
          ),
        ),
        content: TextField(
          textCapitalization: TextCapitalization.sentences,
          inputFormatters: const [InitialCapitalFormatter()],
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(
            hintText: 'Scrivi qui…',
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide(
                color: Colors.black.withValues(alpha: 0.10),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide(
                color: widget.accentColor.withValues(alpha: 0.70),
                width: 1.4,
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Annulla'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: widget.accentColor,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: const Text('Aggiungi'),
          ),
        ],
      ),
    );

    if (!mounted) {
      controller.dispose();
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) => controller.dispose());

    final text = result?.trim();
    if (text != null && text.isNotEmpty) {
      widget.onChanged(text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isCustom = widget.selected != null && !kEmotions.any((e) => e.label == widget.selected);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.82),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(
          color: Colors.black.withValues(alpha: 0.08),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.title != null) ...[
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: widget.softColor,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Icon(
                    Icons.mood_rounded,
                    color: widget.accentColor,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    widget.title!,
                    style: const TextStyle(
                      fontSize: 21,
                      height: 1.1,
                      fontWeight: FontWeight.w900,
                      color: DS.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Scegli l’emozione che senti più vicina in questo momento.',
              style: TextStyle(
                fontSize: 14.5,
                height: 1.35,
                fontWeight: FontWeight.w500,
                color: DS.textPrimary.withValues(alpha: 0.70),
              ),
            ),
            const SizedBox(height: 18),
          ],
          LayoutBuilder(
            builder: (context, constraints) {
              final minWidth = 125 * MediaQuery.textScalerOf(context).scale(1);
              final twoColumns = constraints.maxWidth >= 2 * minWidth + DS.chipWrapSpacing;
              final width = twoColumns ? (constraints.maxWidth - DS.chipWrapSpacing) / 2 : constraints.maxWidth;
              return Wrap(
                spacing: DS.chipWrapSpacing,
                runSpacing: DS.chipWrapRunSpacing,
                children: [
                  for (final emotion in _alphabeticalEmotions)
                    SizedBox(
                      width: width,
                      child: _emotionChip(label: emotion.label, emoji: emotion.emoji),
                    ),
                  if (isCustom)
                    SizedBox(
                      width: constraints.maxWidth,
                      child: _emotionChip(label: widget.selected!, emoji: '•'),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _addCustom,
                  icon: Icon(
                    Icons.add_rounded,
                    color: widget.accentColor,
                    size: 22,
                  ),
                  label: const Text('Altra emozione'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    foregroundColor: DS.textPrimary,
                    backgroundColor: Colors.white,
                    side: BorderSide(
                      color: Colors.black.withValues(alpha: 0.10),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(DS.radiusPill),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                height: 50,
                width: 54,
                child: OutlinedButton(
                  onPressed: widget.selected == null ? null : () => widget.onChanged(null),
                  style: OutlinedButton.styleFrom(
                    padding: EdgeInsets.zero,
                    backgroundColor: Colors.white,
                    disabledForegroundColor: Colors.black.withValues(alpha: 0.18),
                    side: BorderSide(
                      color: Colors.black.withValues(alpha: 0.10),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(DS.radiusPill),
                    ),
                  ),
                  child: const Icon(Icons.close_rounded),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _emotionChip({
    required String label,
    required String emoji,
  }) {
    final selected = widget.selected == label;

    return FilterChip(
      label: Text(
        '$emoji  $label',
        style: TextStyle(
          fontSize: 14.5,
          fontWeight: FontWeight.w800,
          color: selected ? DS.textPrimary : Colors.black87,
        ),
      ),
      selected: selected,
      onSelected: (_) => _toggle(label),
      showCheckmark: false,
      selectedColor: widget.selectedColor,
      backgroundColor: Colors.white,
      side: BorderSide(
        color: selected ? widget.accentColor.withValues(alpha: 0.55) : Colors.black.withValues(alpha: 0.13),
        width: selected ? 1.4 : 1,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(DS.radiusPill),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 9,
      ),
    );
  }
}
