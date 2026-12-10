import '../models/emotions.dart';
import '../repository/diary_repository.dart';

final _spaces = RegExp(r'\s+');
final _emojiPrefix = RegExp(r'^[\p{Extended_Pictographic}\uFE0F\u200D]+$', unicode: true);

String _alphabeticalKey(String value) => value
    .toLowerCase()
    .replaceAll(RegExp('[àá]'), 'a')
    .replaceAll(RegExp('[èé]'), 'e')
    .replaceAll(RegExp('[ìí]'), 'i')
    .replaceAll(RegExp('[òó]'), 'o')
    .replaceAll(RegExp('[ùú]'), 'u');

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

List<String> _sortedLabels(Map<String, String> labels) => labels.values.toList()
  ..sort((a, b) {
    final order = _alphabeticalKey(a).compareTo(_alphabeticalKey(b));
    return order != 0 ? order : a.toLowerCase().compareTo(b.toLowerCase());
  });

/// Keeps Prima and Dopo independent, with distinct labels within each phase.
WeeklyEmotionLabels annotatedWeeklyEmotions(DiaryWeekGroup week) {
  final beforeLabels = <String, String>{};
  final afterLabels = <String, String>{};
  void add(Map<String, String> labels, String? value) {
    final label = _selectionLabel(value);
    if (label == null) return;
    labels.putIfAbsent(label.toLowerCase(), () => label);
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

  return (before: _sortedLabels(beforeLabels), after: _sortedLabels(afterLabels));
}
