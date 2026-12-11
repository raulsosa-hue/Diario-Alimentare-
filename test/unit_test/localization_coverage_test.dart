import 'package:flutter_test/flutter_test.dart';
import 'package:mi_ascolto/app_locale.dart';
import 'package:mi_ascolto/models/emotions.dart';
import 'package:mi_ascolto/models/labeled_emoji.dart';
import 'package:mi_ascolto/models/meal.dart';
import 'package:mi_ascolto/models/mindfulness_suggestions.dart';
import 'package:mi_ascolto/services/mindfulness_notification_service.dart';

void main() {
  test('all built-in choices, reflection prompts and reminder text are translated', () {
    final catalogSources = [
      ...kMealTypes,
      ...kEmotions.map((e) => e.label),
      ...kExerciseTypes.map((e) => e.label),
      ...kExerciseIntentions.map((e) => e.label),
      ...kExerciseOutcomes.map((e) => e.label),
      ...kMindfulnessSuggestions.values.expand((phrases) => phrases),
      ...MindfulnessNotificationService.localeTemplates,
    ];
    for (final source in catalogSources) {
      expect(AppLocale.italian.hasTranslation(source), isTrue, reason: source);
      for (final language in ['en', 'es', 'fr']) {
        expect(AppLocale(language).text(source).trim(), isNotEmpty, reason: '$language: $source');
      }
    }
  });

  test('canonical decorated choices translate but arbitrary text does not', () {
    const locale = AppLocale('fr');
    expect(locale.choice('😊 Gioia', kind: AppChoice.emotion), '😊 Joie');
    expect(locale.choice('Gioia', kind: AppChoice.emotion), 'Gioia');
    expect(locale.choice('😊 Salva', kind: AppChoice.emotion), '😊 Salva');
    expect(locale.choice('😊 Gioia', kind: AppChoice.exercise), '😊 Gioia');
    expect(locale.choice('🚶‍♀️ Camminata', kind: AppChoice.exercise, keepDecoration: false), 'Marche');
    expect(locale.choice('🍰 Camminata', kind: AppChoice.exercise, keepDecoration: false), '🍰 Camminata');
    expect(locale.choice('Camminata', kind: AppChoice.exercise), 'Camminata');
    expect(locale.choice('Uguale', kind: AppChoice.outcome), 'Pareil');
    expect(AppLocale.italian.choice('🚶‍♂️ Camminata', kind: AppChoice.exercise, keepDecoration: false), 'Camminata');
  });

  test('international Spanish copy and accented ordering', () {
    const es = AppLocale('es');
    expect(es.text('Spuntino'), 'Refrigerio');
    expect(es.compareLabels('noche', 'ñandú'), lessThan(0));
    expect(es.compareLabels('ñandú', 'olor'), lessThan(0));
    expect(const AppLocale('fr').compareLabels('Étonnement', 'Honte'), lessThan(0));
  });
}
