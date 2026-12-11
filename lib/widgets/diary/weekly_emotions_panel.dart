import 'package:mi_ascolto/app_locale.dart';
import 'package:flutter/material.dart';

import '../../repository/diary_repository.dart';
import '../../styles.dart';
import '../../utils/weekly_emotions.dart';
import 'diary_phase_badge.dart';

class WeeklyEmotionsPanel extends StatelessWidget {
  const WeeklyEmotionsPanel({super.key, required this.group});

  final DiaryWeekGroup group;

  @override
  Widget build(BuildContext context) {
    final labels = annotatedWeeklyEmotions(group, locale: AppLocale.of(context));
    if (labels.before.isEmpty && labels.after.isEmpty) return const SizedBox.shrink();

    const color = Color(0xFF22312B);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: ExpansionTile(
        dense: true,
        backgroundColor: const Color(0xFFFAF8F4),
        collapsedBackgroundColor: const Color(0xFFFAF8F4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        collapsedShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        textColor: color,
        collapsedTextColor: color,
        iconColor: color,
        collapsedIconColor: color,
        title: Text(
          context.tr('Emozioni annotate'),
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        children: [
          Text(
            context.tr('Prima e dopo i pasti e gli esercizi'),
            style: TextStyle(color: Color(0xFF50645A), fontSize: 13),
          ),
          const SizedBox(height: 8),
          if (labels.before.isNotEmpty) _EmotionPhase(title: context.tr('PRIMA'), labels: labels.before, accent: DS.diaryBeforeAccent),
          if (labels.before.isNotEmpty && labels.after.isNotEmpty) const SizedBox(height: 12),
          if (labels.after.isNotEmpty) _EmotionPhase(title: context.tr('DOPO'), labels: labels.after, accent: DS.diaryAfterAccent),
          const SizedBox(height: 8),
          Text(
            context.tr('Sono le emozioni che hai annotato, non un bilancio della settimana.'),
            style: TextStyle(color: Color(0xFF50645A), fontSize: 13),
          ),
        ],
      ),
    );
  }
}

class _EmotionPhase extends StatelessWidget {
  const _EmotionPhase({required this.title, required this.labels, required this.accent});

  final String title;
  final List<String> labels;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Semantics(
            header: true,
            child: DiaryPhaseBadge(label: title, accent: accent),
          ),
        ),
        const SizedBox(height: 3),
        for (final label in labels)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Text(label, style: const TextStyle(color: DS.textPrimary)),
          ),
      ],
    );
  }
}
