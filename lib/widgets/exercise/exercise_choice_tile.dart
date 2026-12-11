import 'package:flutter/material.dart';

class ExerciseChoiceTile extends StatelessWidget {
  final String label;
  final String? originalEmoji;
  final bool selected;
  final VoidCallback onTap;
  final Color accentColor;
  final Color textDark;

  const ExerciseChoiceTile({
    super.key,
    required this.label,
    this.originalEmoji,
    required this.selected,
    required this.onTap,
    required this.accentColor,
    required this.textDark,
  });

  @override
  Widget build(BuildContext context) {
    final original = originalEmoji != null;
    return Semantics(
      selected: selected,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 15, vertical: original ? 14 : 10),
          decoration: BoxDecoration(
            color: selected ? Colors.white : Colors.white.withValues(alpha: 0.72),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: selected ? accentColor.withValues(alpha: 0.65) : Colors.black.withValues(alpha: 0.08),
              width: selected ? 1.4 : 1,
            ),
          ),
          child: Row(
            children: [
              ExcludeSemantics(
                child: original
                    ? Text(originalEmoji!, style: const TextStyle(fontSize: 23))
                    : Icon(selected ? Icons.radio_button_checked : Icons.radio_button_unchecked, size: 23, color: textDark),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: original
                        ? FontWeight.w800
                        : selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                    color: textDark,
                  ),
                ),
              ),
              if (original && selected) ExcludeSemantics(child: Icon(Icons.check_circle_rounded, color: accentColor, size: 23)),
            ],
          ),
        ),
      ),
    );
  }
}
