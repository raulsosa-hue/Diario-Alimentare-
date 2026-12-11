import 'package:mi_ascolto/app_locale.dart';
import 'package:flutter/material.dart';

import '../../models/meal.dart';
import '../../styles.dart';
import 'diary_card_helpers.dart';

class DiaryMealCard extends StatelessWidget {
  final Meal meal;
  const DiaryMealCard({super.key, required this.meal});

  @override
  Widget build(BuildContext context) {
    final locale = AppLocale.of(context);
    return diaryCard(
      locale: locale,
      color: DS.diaryMealAccent,
      headerColor: DS.diaryMealHeader,
      sectionBarColor: DS.diaryMealSectionBar,
      headerDateTime: formatDiaryCardDateTime(meal.dateTime, locale: locale),
      typeLabel: locale.text(meal.mealType.isEmpty ? 'Pasto' : meal.mealType),
      bodyFields: [
        diaryFieldRow(context.tr('Orario'), meal.timeLabel),
        diaryFieldRow(context.tr('Dove'), meal.location),
        diaryFieldRow(context.tr('Con chi'), meal.withWhom),
        diaryFieldRow(context.tr('Cosa mangiato'), meal.whatEaten),
      ],
      primaFields: [
        diaryFieldRow(context.tr('Sensazioni'), meal.bodySensationsBefore),
        if (meal.emotionalIntensityBefore > 0)
          diaryFieldRow(
            context.tr('Intensità emotiva'),
            '${meal.emotionalIntensityBefore}/10',
          ),
        diaryFieldRow(context.tr('Emozione'), locale.choice(meal.emotionBefore, kind: AppChoice.emotion)),
        if (meal.emotionBefore != null && meal.receptionBefore != null)
          diaryFieldRow(context.tr('Accoglienza'), locale.text(meal.receptionBefore!.label)),
        diaryFieldRow(context.tr('Pensiero'), meal.thoughtBefore),
      ],
      dopoFields: [
        diaryFieldRow(context.tr('Sensazioni'), meal.bodySensationsAfter),
        if (meal.emotionalIntensityAfter > 0)
          diaryFieldRow(
            context.tr('Intensità emotiva'),
            '${meal.emotionalIntensityAfter}/10',
          ),
        diaryFieldRow(context.tr('Emozione'), locale.choice(meal.emotionAfter, kind: AppChoice.emotion)),
        if (meal.emotionAfter != null && meal.receptionAfter != null)
          diaryFieldRow(context.tr('Accoglienza'), locale.text(meal.receptionAfter!.label)),
        diaryFieldRow(context.tr('Pensiero'), meal.thoughtAfter),
      ],
    );
  }
}
