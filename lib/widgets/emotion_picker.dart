import 'package:mi_ascolto/app_locale.dart';
import 'package:flutter/material.dart';
import '../utils/initial_capital_formatter.dart';
import '../models/emotions.dart';
import '../styles.dart';
import '../utils/layout_text.dart';

class EmotionPicker extends StatefulWidget {
  const EmotionPicker({
    super.key,
    required this.selected,
    required this.onChanged,
    this.selectedColor = DS.chipSelectedMeal,
    this.accentColor = DS.textPrimary,
    this.softColor = Colors.white,
    this.title,
    this.scrollController,
    this.sheetSubtitle,
    this.sheetHeading,
  });

  final String? selected;
  final ValueChanged<String?> onChanged;
  final Color selectedColor;
  final Color accentColor;
  final Color softColor;
  final String? title;
  final ScrollController? scrollController;
  final String? sheetSubtitle;
  final String? sheetHeading;

  @override
  State<EmotionPicker> createState() => _EmotionPickerState();
}

class _EmotionPickerState extends State<EmotionPicker> {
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
        title: Text(
          context.tr('Altra emozione'),
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        content: TextField(
          textCapitalization: TextCapitalization.sentences,
          inputFormatters: const [InitialCapitalFormatter()],
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(
            hintText: context.tr('Scrivi qui…'),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(18)),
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
            child: Text(context.tr('Annulla')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: widget.accentColor,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: Text(context.tr('Aggiungi')),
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

  String _sortKey(String label) {
    var key = label.toLowerCase();
    for (final (accents, letter) in [
      ('àáâäãå', 'a'),
      ('ç', 'c'),
      ('èéêë', 'e'),
      ('ìíîï', 'i'),
      ('òóôöõ', 'o'),
      ('ùúûü', 'u'),
      ('ýÿ', 'y'),
    ]) {
      key = key.replaceAll(RegExp('[$accents]'), letter);
    }
    return key.replaceAll('ñ', 'n￿').replaceAll('œ', 'oe');
  }

  Widget _choices(BuildContext context) {
    final alphabeticalEmotions = List<EmotionItem>.of(kEmotions)
      ..sort((a, b) {
        final first = context.tr(a.label);
        final second = context.tr(b.label);
        final order = _sortKey(first).compareTo(_sortKey(second));
        return order == 0 ? first.compareTo(second) : order;
      });
    final isCustom = widget.selected != null && !kEmotions.any((e) => e.label == widget.selected);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.82),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: Colors.black.withValues(alpha: 0.08)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          const labelSize = 14.5;
          const style = TextStyle(
            fontSize: labelSize,
            fontWeight: FontWeight.w600,
          );
          var columnMin = 136.0;
          for (final option in alphabeticalEmotions) {
            for (final word in context.tr(option.label).split(RegExp(r'\s+'))) {
              final minWidth = naturalTextWidth(context, word, style) + naturalTextWidth(context, option.emoji, style) + 32;
              if (minWidth > columnMin) columnMin = minWidth;
            }
          }
          final twoColumns = constraints.maxWidth >= 2 * columnMin + DS.chipWrapSpacing;
          final width = twoColumns ? (constraints.maxWidth - DS.chipWrapSpacing) / 2 : constraints.maxWidth;
          return Wrap(
            spacing: DS.chipWrapSpacing,
            runSpacing: DS.chipWrapRunSpacing,
            children: [
              for (final emotion in alphabeticalEmotions)
                SizedBox(
                  width: width,
                  child: EmotionChoiceButton(
                    label: context.tr(emotion.label),
                    emoji: emotion.emoji,
                    selected: widget.selected == emotion.label,
                    accentColor: widget.accentColor,
                    selectedColor: widget.selectedColor,
                    onPressed: () => _toggle(emotion.label),
                  ),
                ),
              if (isCustom)
                SizedBox(
                  width: constraints.maxWidth,
                  child: EmotionChoiceButton(
                    label: widget.selected!,
                    emoji: '•',
                    selected: true,
                    accentColor: widget.accentColor,
                    selectedColor: widget.selectedColor,
                    onPressed: () => _toggle(widget.selected!),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _addButton(BuildContext context) {
    final text = Text(
      context.tr('Altra emozione'),
      textAlign: TextAlign.center,
      softWrap: true,
    );
    final style = OutlinedButton.styleFrom(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      minimumSize: const Size(0, 48),
      foregroundColor: DS.textPrimary,
      backgroundColor: Colors.white,
      side: BorderSide(color: Colors.black.withValues(alpha: 0.10)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      textStyle: const TextStyle(
        fontSize: 15,
        height: 1.1,
        fontWeight: FontWeight.w600,
      ),
    );
    // The label gets the full control width when large text is enabled.
    if (MediaQuery.textScalerOf(context).scale(15) > 20) {
      return OutlinedButton(onPressed: _addCustom, style: style, child: text);
    }
    return OutlinedButton.icon(
      onPressed: _addCustom,
      icon: Icon(Icons.add_rounded, color: widget.accentColor, size: 22),
      label: text,
      style: style,
    );
  }

  Widget _actions(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0xFFFFFCF7),
          border: Border(
            top: BorderSide(color: Colors.black.withValues(alpha: 0.08)),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 8),
          child: Row(
            children: [
              Expanded(
                child: TextButton(
                  onPressed: () => widget.onChanged(null),
                  style: TextButton.styleFrom(
                    minimumSize: const Size(0, 48),
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                    foregroundColor: DS.textPrimary,
                    textStyle: const TextStyle(fontSize: 14, height: 1.1),
                  ),
                  child: Text(
                    context.tr('Non so ancora'),
                    textAlign: TextAlign.center,
                    softWrap: true,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(child: _addButton(context)),
            ],
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final scroll = widget.scrollController;
    if (scroll != null) {
      return LayoutBuilder(
        builder: (context, bounds) {
          final pinActions = bounds.maxHeight >=
              150 *
                  (MediaQuery.textScalerOf(context).scale(14) / 14).clamp(
                    1.0,
                    2.0,
                  );
          return Column(
            children: [
              Expanded(
                child: ListView(
                  controller: scroll,
                  padding: const EdgeInsets.fromLTRB(18, 8, 18, 26),
                  children: [
                    if (widget.sheetHeading != null) ...[
                      Text(
                        widget.sheetHeading!,
                        style: TextStyle(
                          fontSize: 22,
                          height: 1.12,
                          fontWeight: FontWeight.w900,
                          color: DS.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                    if (widget.sheetSubtitle != null) ...[
                      Text(
                        widget.sheetSubtitle!,
                        style: TextStyle(
                          fontSize: 14.5,
                          height: 1.35,
                          color: DS.textPrimary.withValues(alpha: 0.70),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    _choices(context),
                    if (!pinActions) _actions(context),
                  ],
                ),
              ),
              if (pinActions) _actions(context),
            ],
          );
        },
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.title != null) ...[
          Text(widget.title!, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(
            context.tr(
              'Scegli l’emozione che senti più vicina in questo momento.',
            ),
          ),
          const SizedBox(height: 12),
        ],
        _choices(context),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _addButton(context)),
            const SizedBox(width: 8),
            SizedBox(
              width: 52,
              child: OutlinedButton(
                onPressed: widget.selected == null ? null : () => widget.onChanged(null),
                style: OutlinedButton.styleFrom(padding: EdgeInsets.zero),
                child: const Icon(Icons.close_rounded),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Preserves the normal chip appearance while allowing its label to wrap
/// instead of inheriting the single-line fade used by Flutter's FilterChip.
class EmotionChoiceButton extends StatelessWidget {
  const EmotionChoiceButton({
    super.key,
    required this.label,
    required this.emoji,
    required this.selected,
    required this.accentColor,
    required this.selectedColor,
    required this.onPressed,
  });

  final String label;
  final String emoji;
  final bool selected;
  final Color accentColor;
  final Color selectedColor;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
        selected: selected,
        child: OutlinedButton(
          onPressed: onPressed,
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(0, 48),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            foregroundColor: selected ? DS.textPrimary : Colors.black87,
            backgroundColor: selected ? selectedColor : Colors.white,
            side: BorderSide(
              color: selected ? accentColor.withValues(alpha: 0.55) : Colors.black.withValues(alpha: 0.13),
              width: selected ? 1.4 : 1,
            ),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            textStyle: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600),
          ),
          child: LayoutBuilder(builder: (context, constraints) {
            const style = TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600);
            final emojiWidth = naturalTextWidth(context, emoji, style) + 10;
            final fits =
                label.split(RegExp(r'\s+')).every((word) => naturalTextWidth(context, word, style) + emojiWidth <= constraints.maxWidth);
            if (!fits) return Align(alignment: AlignmentDirectional.centerStart, child: Text(label, softWrap: true));
            return Row(children: [
              ExcludeSemantics(child: Text(emoji)),
              const SizedBox(width: 7),
              Expanded(child: Text(label, softWrap: true)),
            ]);
          }),
        ),
      );
}
