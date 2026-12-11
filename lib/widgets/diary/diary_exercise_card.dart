import 'package:mi_ascolto/app_locale.dart';
import 'package:flutter/material.dart';

import '../../models/exercise.dart';
import '../../styles.dart';
import 'diary_card_helpers.dart';

class DiaryExerciseCard extends StatelessWidget {
  final Exercise exercise;
  const DiaryExerciseCard({super.key, required this.exercise});

  @override
  Widget build(BuildContext context) {
    final locale = AppLocale.of(context);
    return diaryCard(
      locale: locale,
      color: DS.diaryExerciseAccent,
      headerColor: DS.diaryExerciseHeader,
      sectionBarColor: DS.diaryExerciseSectionBar,
      headerDateTime: formatDiaryCardDateTime(exercise.dateTime, locale: locale),
      typeLabel: locale.choice(exercise.exerciseType, kind: AppChoice.exercise) ?? locale.text('N/D'),
      bodyFields: [if (exercise.durationMinutes > 0) diaryFieldRow(context.tr('Durata'), '${exercise.durationMinutes} min')],
      primaFields: [
        diaryFieldRow(context.tr('Perché'), locale.choice(exercise.intention, kind: AppChoice.intention, keepDecoration: false)),
        diaryFieldRow(context.tr('Emozione'), locale.choice(exercise.emotionBefore, kind: AppChoice.emotion)),
        if (exercise.emotionalIntensityBefore > 0)
          diaryFieldRow(
            context.tr('Intensità emotiva'),
            '${exercise.emotionalIntensityBefore}/10',
          ),
        if (exercise.emotionBefore != null && exercise.receptionBefore != null)
          diaryFieldRow(context.tr('Accoglienza'), locale.text(exercise.receptionBefore!.label)),
        diaryFieldRow(context.tr('Pensiero'), exercise.thoughtBefore),
      ],
      dopoFields: [
        diaryFieldRow(context.tr('Esito'), locale.choice(exercise.outcome, kind: AppChoice.outcome, keepDecoration: false)),
        diaryFieldRow(context.tr('Sensazioni'), exercise.bodySensationsAfter),
        diaryFieldRow(context.tr('Emozione'), locale.choice(exercise.emotionAfter, kind: AppChoice.emotion)),
        if (exercise.emotionalIntensityAfter > 0)
          diaryFieldRow(
            context.tr('Intensità emotiva'),
            '${exercise.emotionalIntensityAfter}/10',
          ),
        if (exercise.emotionAfter != null && exercise.receptionAfter != null)
          diaryFieldRow(context.tr('Accoglienza'), locale.text(exercise.receptionAfter!.label)),
        diaryFieldRow(context.tr('Pensiero'), exercise.thoughtAfter),
      ],
    );
  }
}
