import 'package:flutter/material.dart';
import '../../app_locale.dart';
import '../../models/emotion_reception.dart';

class EmotionReceptionQuestion extends StatefulWidget {
  const EmotionReceptionQuestion({super.key, required this.value, required this.onChanged});
  final EmotionReception? value;
  final ValueChanged<EmotionReception?> onChanged;

  @override
  State<EmotionReceptionQuestion> createState() => _EmotionReceptionQuestionState();
}

class _EmotionReceptionQuestionState extends State<EmotionReceptionQuestion> {
  static const _muted = Color(0xFF505A54);
  static const _ink = Color(0xFF22312B);
  bool _open = false;

  void _showExplanation() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.tr('Intensità e accoglienza')),
        content: SingleChildScrollView(child: Text(context.tr('L’intensità indica quanto forte senti un’emozione. L’accoglienza riguarda quanto ti è facile fare spazio a ciò che provi, senza doverlo cambiare. Accogliere un’emozione non significa necessariamente apprezzarla. Non c’è una risposta giusta o sbagliata. Puoi anche non rispondere.'))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(context.tr('Chiudi'))),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final value = widget.value;
    final label = context.tr(_open || value != null
        ? 'Riflessione sull’emozione'
        : 'Aggiungi una riflessione sull’emozione');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          expanded: _open,
          button: true,
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => setState(() => _open = !_open),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                child: Row(children: [
                  ExcludeSemantics(child: Icon(_open ? Icons.remove : Icons.add, color: _muted, size: 20)),
                  const SizedBox(width: 11),
                  Expanded(child: Text(label, style: const TextStyle(fontSize: 15, color: _ink, fontWeight: FontWeight.w500))),
                ]),
              ),
            ),
          ),
        ),
        if (_open) ...[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(context.tr('Come accogli questa emozione in questo momento?'),
                      style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w600, color: _ink)),
                ),
              ),
              IconButton(
                tooltip: context.tr('Intensità e accoglienza'),
                icon: const Icon(Icons.info_outline, size: 19, color: _muted),
                onPressed: _showExplanation,
              ),
            ],
          ),
          Text(context.tr('Facoltativo'), style: Theme.of(context).textTheme.bodySmall?.copyWith(color: _muted)),
          const SizedBox(height: 6),
          for (final option in EmotionReception.values)
            Semantics(
              button: true,
              selected: value == option,
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => widget.onChanged(value == option ? null : option),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                    child: Row(children: [
                      ExcludeSemantics(
                        child: Icon(value == option ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                            color: _muted, size: 20),
                      ),
                      const SizedBox(width: 11),
                      Expanded(
                        child: Text(context.tr(option.label),
                            style: const TextStyle(fontSize: 15, height: 1.25, color: _ink, fontWeight: FontWeight.w400)),
                      ),
                    ]),
                  ),
                ),
              ),
            ),
        ],
      ],
    );
  }
}
