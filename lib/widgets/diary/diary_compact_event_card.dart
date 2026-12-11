import 'package:mi_ascolto/app_locale.dart';
import 'package:flutter/material.dart';

import '../../models/exercise.dart';
import '../../models/meal.dart';
import '../../repository/diary_repository.dart';
import '../../styles.dart';
import '../../utils/layout_text.dart';
import '../../utils/diary_formatters.dart';
import 'diary_destructive_action.dart';
import 'diary_phase_badge.dart';

class DiaryCompactEventCard extends StatelessWidget {
  final DiaryEntry entry;
  final VoidCallback onTap;
  final VoidCallback? onDelete;
  final VoidCallback? onEdit;
  final bool highlighted;

  const DiaryCompactEventCard({
    super.key,
    required this.entry,
    required this.onTap,
    this.onDelete,
    this.onEdit,
    this.highlighted = false,
  });

  static const Color _mealColor = Color(0xFFF28C28);
  static const Color _exerciseColor = Color(0xFF4F9B65);

  @override
  Widget build(BuildContext context) {
    final accentColor = _accentColor(entry);
    final title = _title(entry, AppLocale.of(context));
    final time = formatDiaryTime(entry.dateTime);
    final lines = _summaryLines(entry, AppLocale.of(context));

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: highlighted ? const Color(0xFFF4FAF3) : Colors.white.withValues(alpha: 0.96),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: highlighted ? const Color(0xFF81A982) : accentColor.withValues(alpha: 0.11),
              width: highlighted ? 1.6 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.025),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(24),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(15, 14, 12, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: accentColor.withValues(alpha: 0.13),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              _icon(entry),
                              color: accentColor,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 10),
                          _SmallLabelBadge(
                            label: context.tr(_entryKind(entry)),
                            color: accentColor,
                          ),
                          const Spacer(),
                          Text(
                            time,
                            style: DS.bodyText.copyWith(
                              color: DS.textPrimary.withValues(alpha: 0.78),
                              fontSize: 15,
                              height: 1,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            Icons.chevron_right_rounded,
                            color: accentColor.withValues(alpha: 0.55),
                            size: 27,
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: DS.bodyText.copyWith(
                          fontWeight: FontWeight.w900,
                          fontSize: 19,
                          height: 1.08,
                          color: DS.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      for (final line in lines)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 7),
                          child: _CompactInfoRow(
                            label: context.tr(line.label),
                            value: line.value,
                            accentColor: _lineColor(line.label, accentColor),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              if (onEdit != null || onDelete != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 10, 2),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Divider(height: 1, color: Color(0xFFE7E6E1)),
                      OverflowBar(
                        alignment: onEdit != null && onDelete != null
                            ? MainAxisAlignment.spaceBetween
                            : onEdit != null
                                ? MainAxisAlignment.start
                                : MainAxisAlignment.end,
                        children: [
                          if (onEdit != null)
                            TextButton.icon(
                              onPressed: onEdit,
                              style: TextButton.styleFrom(
                                foregroundColor: const Color(0xFF315743),
                              ),
                              icon: const Icon(Icons.edit_outlined, size: 18),
                              label: Text(context.tr('Modifica')),
                            ),
                          if (onDelete != null)
                            TextButton.icon(
                              onPressed: onDelete,
                              style: TextButton.styleFrom(
                                foregroundColor: diaryDestructiveColor.withValues(alpha: 0.82),
                              ),
                              icon: const Icon(
                                Icons.delete_outline_rounded,
                                size: 18,
                              ),
                              label: Text(context.tr('Elimina')),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  static Color _lineColor(String label, Color fallbackColor) {
    switch (label.toUpperCase()) {
      case 'PRIMA':
        return DS.diaryBeforeAccent;
      case 'DOPO':
        return DS.diaryAfterAccent;
      case 'CIBO':
      case 'PASTO':
        return _mealColor;
      case 'ESERCIZIO':
        return _exerciseColor;
      default:
        return fallbackColor;
    }
  }
}

class _SmallLabelBadge extends StatelessWidget {
  final String label;
  final Color color;

  const _SmallLabelBadge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.26), width: 1),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: DS.bodyText.copyWith(
          fontSize: 12,
          height: 1,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.7,
          color: color,
        ),
      ),
    );
  }
}

class _CompactInfoRow extends StatelessWidget {
  final String label;
  final String value;
  final Color accentColor;

  const _CompactInfoRow({
    required this.label,
    required this.value,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: naturalTextWidth(
                context,
                label,
                DS.bodyText.copyWith(
                  fontSize: 11.2,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.45,
                ),
              ) +
              23,
          child: Align(
            alignment: Alignment.centerLeft,
            child: DiaryPhaseBadge(label: label, accent: accentColor),
          ),
        ),
        Expanded(
          child: Text(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: DS.bodyText.copyWith(
              fontSize: 14.5,
              height: 1.25,
              fontWeight: FontWeight.w800,
              color: DS.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}

class _CompactLine {
  final String label;
  final String value;

  _CompactLine(this.label, this.value);
}

List<_CompactLine> _summaryLines(DiaryEntry entry, AppLocale locale) {
  return switch (entry) {
    MealDiaryEntry(meal: final meal) => _mealSummaryLines(meal, locale),
    ExerciseDiaryEntry(exercise: final exercise) => _exerciseSummaryLines(
        exercise,
        locale,
      ),
  };
}

List<_CompactLine> _mealSummaryLines(Meal meal, AppLocale locale) {
  final beforeAfterLines = _beforeAfterPriorityLines(
    emotionBefore: locale.choice(meal.emotionBefore, kind: AppChoice.emotion),
    intensityBefore: meal.emotionalIntensityBefore,
    thoughtBefore: meal.thoughtBefore,
    emotionAfter: locale.choice(meal.emotionAfter, kind: AppChoice.emotion),
    intensityAfter: meal.emotionalIntensityAfter,
    thoughtAfter: meal.thoughtAfter,
  );

  if (beforeAfterLines.isNotEmpty) {
    return beforeAfterLines;
  }

  final food = cleanDiaryValueOrNull(meal.whatEaten);
  if (food != null) {
    return [_CompactLine('CIBO', food)];
  }

  final location = cleanDiaryValueOrNull(meal.location);
  if (location != null) {
    return [_CompactLine('DOVE', location)];
  }

  final withWhom = cleanDiaryValueOrNull(meal.withWhom);
  if (withWhom != null) {
    return [_CompactLine('CON CHI', withWhom)];
  }

  final sensations = cleanDiaryValueOrNull(meal.bodySensationsBefore);
  if (sensations != null) {
    return [_CompactLine('SENSAZIONI', sensations)];
  }

  return [_CompactLine('EVENTO', locale.text('Pasto registrato'))];
}

List<_CompactLine> _exerciseSummaryLines(Exercise exercise, AppLocale locale) {
  final beforeAfterLines = _beforeAfterPriorityLines(
    emotionBefore: locale.choice(
      exercise.emotionBefore,
      kind: AppChoice.emotion,
    ),
    intensityBefore: exercise.emotionalIntensityBefore,
    thoughtBefore: exercise.thoughtBefore,
    emotionAfter: locale.choice(exercise.emotionAfter, kind: AppChoice.emotion),
    intensityAfter: exercise.emotionalIntensityAfter,
    thoughtAfter: exercise.thoughtAfter,
  );

  if (beforeAfterLines.isNotEmpty) {
    return beforeAfterLines;
  }

  final type = cleanDiaryValueOrNull(
    locale.choice(exercise.exerciseType, kind: AppChoice.exercise),
  );
  if (type != null) {
    return [
      _CompactLine('ESERCIZIO', exercise.durationMinutes > 0 ? '$type · ${exercise.durationMinutes} min' : type),
    ];
  }

  final intention = cleanDiaryValueOrNull(
    locale.choice(exercise.intention, kind: AppChoice.intention, keepDecoration: false),
  );
  if (intention != null) {
    return [_CompactLine('PERCHÉ', intention)];
  }

  final outcome = cleanDiaryValueOrNull(
    locale.choice(exercise.outcome, kind: AppChoice.outcome, keepDecoration: false),
  );
  if (outcome != null) {
    return [_CompactLine('ESITO', outcome)];
  }

  final sensations = cleanDiaryValueOrNull(exercise.bodySensationsAfter);
  if (sensations != null) {
    return [_CompactLine('SENSAZIONI', sensations)];
  }

  return [_CompactLine('EVENTO', locale.text('Esercizio registrato'))];
}

List<_CompactLine> _beforeAfterPriorityLines({
  required String? emotionBefore,
  required int? intensityBefore,
  required String? thoughtBefore,
  required String? emotionAfter,
  required int? intensityAfter,
  required String? thoughtAfter,
}) {
  final before = _emotionOrThoughtValue(
    emotion: emotionBefore,
    intensity: intensityBefore,
    thought: thoughtBefore,
  );

  final after = _emotionOrThoughtValue(
    emotion: emotionAfter,
    intensity: intensityAfter,
    thought: thoughtAfter,
  );

  return [
    if (before != null) _CompactLine('PRIMA', before),
    if (after != null) _CompactLine('DOPO', after),
  ];
}

String? _emotionOrThoughtValue({
  required String? emotion,
  required int? intensity,
  required String? thought,
}) {
  final cleanEmotion = cleanDiaryValueOrNull(emotion);

  if (cleanEmotion != null) {
    return _emotionWithIntensity(cleanEmotion, intensity);
  }

  final cleanThought = cleanDiaryValueOrNull(thought);

  if (cleanThought != null) {
    return '“$cleanThought”';
  }

  final hasOnlyIntensity = intensity != null && intensity > 0;

  if (hasOnlyIntensity) {
    return '$intensity/10';
  }

  return null;
}

String _emotionWithIntensity(String emotion, int? intensity) {
  final hasIntensity = intensity != null && intensity > 0;

  if (!hasIntensity) return emotion;

  return '$emotion · $intensity/10';
}

String _title(DiaryEntry entry, AppLocale locale) {
  return switch (entry) {
    MealDiaryEntry(meal: final meal) => locale.text(
        cleanDiaryValueOrNull(meal.mealType) ?? 'Pasto',
      ),
    ExerciseDiaryEntry(exercise: final exercise) => locale.choice(
          cleanDiaryValueOrNull(exercise.exerciseType),
          kind: AppChoice.exercise,
        ) ??
        locale.text('Esercizio'),
  };
}

String _entryKind(DiaryEntry entry) {
  return switch (entry) {
    MealDiaryEntry() => 'PASTO',
    ExerciseDiaryEntry() => 'ESERCIZIO',
  };
}

IconData _icon(DiaryEntry entry) {
  return switch (entry) {
    MealDiaryEntry() => Icons.restaurant_rounded,
    ExerciseDiaryEntry() => Icons.directions_run_rounded,
  };
}

Color _accentColor(DiaryEntry entry) {
  return switch (entry) {
    MealDiaryEntry() => DiaryCompactEventCard._mealColor,
    ExerciseDiaryEntry() => DiaryCompactEventCard._exerciseColor,
  };
}
