import '../app_locale.dart';
import '../models/emotions.dart';
import '../repository/diary_repository.dart';

final _spaces = RegExp(r'\s+');
final _emojiPrefix = RegExp(r'^[\p{Extended_Pictographic}\uFE0F\u200D]+$', unicode: true);

String? _selectionLabel(String? value) {
  final label = value?.trim().replaceAll(_spaces, ' ');
  if (label == null || label.isEmpty) return null;
  final lower = label.toLowerCase();
  if (lower == 'non so ancora') return null;
  for (final emotion in kEmotions) {
    final name = emotion.label.toLowerCase();
    if (lower == name || (lower.endsWith(' $name') && _emojiPrefix.hasMatch(label.substring(0, label.length - name.length - 1)))) {
      return emotion.label;
    }
  }
  return label;
}

typedef WeeklyEmotionLabels = ({List<String> before, List<String> after});

List<String> _sortedLabels(Map<String, String> labels, AppLocale locale) => labels.values.toList()..sort(locale.compareLabels);

/// Keeps Prima and Dopo independent, with distinct labels within each phase.
WeeklyEmotionLabels annotatedWeeklyEmotions(
  DiaryWeekGroup week, {
  AppLocale locale = AppLocale.italian,
}) {
  final beforeLabels = <String, String>{};
  final afterLabels = <String, String>{};
  void add(Map<String, String> labels, String? value) {
    final label = _selectionLabel(value);
    if (label == null) return;
    final localizedChoice = locale.choice(value, kind: AppChoice.emotion, keepDecoration: false);
    // Translate a confirmed persisted choice, not a custom entry that only
    // happens to spell a catalog word.
    final display = localizedChoice != value ? localizedChoice ?? label : label;
    labels.putIfAbsent(display.toLowerCase(), () => display);
  }

  for (final day in week.days) {
    for (final entry in day.entries) {
      final (before, after) = switch (entry) {
        MealDiaryEntry(:final meal) => (meal.emotionBefore, meal.emotionAfter),
        ExerciseDiaryEntry(:final exercise) => (exercise.emotionBefore, exercise.emotionAfter),
      };
      add(beforeLabels, before);
      add(afterLabels, after);
    }
  }

  return (before: _sortedLabels(beforeLabels, locale), after: _sortedLabels(afterLabels, locale));
}
