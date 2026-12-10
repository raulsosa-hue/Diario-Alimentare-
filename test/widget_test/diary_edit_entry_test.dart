import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mi_ascolto/models/exercise.dart';
import 'package:mi_ascolto/models/meal.dart';
import 'package:mi_ascolto/pages/diary_page.dart';
import 'package:mi_ascolto/repository/diary_repository.dart';
import 'package:mi_ascolto/utils/diary_edit_values.dart';
import 'package:mi_ascolto/utils/diary_formatters.dart';
import 'package:mi_ascolto/widgets/diary/diary_compact_event_card.dart';
import 'package:mi_ascolto/widgets/diary/week_expansion_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Repository extends DiaryRepository {
  _Repository(this.entries);
  List<DiaryEntry> entries;
  bool allowSave = true;
  DateTime? moveMealTo;
  int updates = 0;
  @override
  Future<List<DiaryEntry>> getDiaryEntries() async => List.of(entries);

  @override
  Future<bool> updateMeal(Meal meal) async {
    if (!allowSave) return false;
    final index = entries.indexWhere(
      (e) => e is MealDiaryEntry && e.meal.id == meal.id,
    );
    if (index < 0 || meal.id == null) return false;
    entries[index] = MealDiaryEntry(meal.copyWith(dateTime: moveMealTo));
    updates++;
    return true;
  }

  @override
  Future<bool> updateExercise(Exercise exercise) async {
    if (!allowSave) return false;
    final index = entries.indexWhere(
      (e) => e is ExerciseDiaryEntry && e.exercise.id == exercise.id,
    );
    if (index < 0 || exercise.id == null) return false;
    entries[index] = ExerciseDiaryEntry(exercise);
    updates++;
    return true;
  }
}

Meal _meal() => Meal.fromMap({
      'id': 42,
      'date_time': '2026-12-10T08:00:00',
      'meal_type': 'Pranzo',
      'start_time': '08:00',
      'end_time': '',
      'what_eaten': 'Pane e yogurt',
      'emotion_before': '😊  Gioia',
      'emotional_intensity_before': 4,
      'thought_before': 'Test prima',
      'thought_after': 'Test dopo',
      'location': 'A casa',
      'with_whom': 'In famiglia',
    });

Exercise _exercise() => Exercise.fromMap({
      'id': 56,
      'date_time': '2026-12-10T12:00:00',
      'exercise_type': '🚶‍♂️ Camminata',
      'duration_minutes': 35,
      'emotion_before': '😑 Noia',
      'emotional_intensity_before': 2,
      'intention': '✅ Benessere / Energia',
      'outcome': '😐 Uguale',
      'thought_before': 'Pensiero prima',
      'thought_after': 'Pensiero dopo',
    });

Future<void> _tap(WidgetTester t, Finder f) async {
  await t.ensureVisible(f);
  await t.pumpAndSettle();
  await t.tap(f);
  await t.pumpAndSettle();
}

void main() {
  setUp(
    () => SharedPreferences.setMockInitialValues({
      'add_meal_draft_v1': '{"whatEat":"Bozza da conservare"}',
    }),
  );

  testWidgets(
    'Dal Diario corregge il tipo di pasto senza perdere dati o bozza',
    (t) async {
      final initial = _meal();
      final repo = _Repository([MealDiaryEntry(initial)]);
      await t.pumpWidget(MaterialApp(home: DiaryPage(repository: repo)));
      await t.pumpAndSettle();
      await _tap(t, find.text('Modifica'));
      expect(find.text('Modifica pasto'), findsOneWidget);
      expect(find.text('Salva e continua dopo'), findsNothing);
      expect(find.text('Dopo'), findsOneWidget);
      await _tap(t, find.text('Pasto'));
      await _tap(t, find.text('Pranzo'));
      await _tap(t, find.text('Colazione'));
      await _tap(t, find.text('Salva modifiche'));
      expect(repo.updates, 1);
      expect(repo.entries, hasLength(1));
      expect((repo.entries.single as MealDiaryEntry).meal.toMap(), {
        ...initial.toMap(),
        'meal_type': 'Colazione',
      });
      expect(find.text('Colazione'), findsOneWidget);
      expect(
          find.byWidgetPredicate(
            (w) => w is DiaryCompactEventCard && w.highlighted,
          ),
          findsOneWidget);
      final prefs = await SharedPreferences.getInstance();
      expect(
        prefs.getString('add_meal_draft_v1'),
        contains('Bozza da conservare'),
      );
    },
  );

  testWidgets('Modifica un pensiero già salvato in Dopo nell’esercizio', (
    t,
  ) async {
    final initial = _exercise();
    final repo = _Repository([ExerciseDiaryEntry(initial)]);
    await t.pumpWidget(MaterialApp(home: DiaryPage(repository: repo)));
    await t.pumpAndSettle();
    await _tap(t, find.text('Modifica'));
    expect(find.text('Modifica esercizio'), findsOneWidget);
    await _tap(t, find.text('Dopo'));
    final field = find.byWidgetPredicate(
      (w) => w is EditableText && w.controller.text == 'Pensiero dopo',
    );
    await t.ensureVisible(field);
    await t.enterText(field, 'Nuovo pensiero');
    await t.pumpAndSettle();
    FocusManager.instance.primaryFocus?.unfocus();
    await t.pumpAndSettle();
    await _tap(t, find.text('Salva modifiche'));
    expect(repo.updates, 1);
    expect(repo.entries, hasLength(1));
    expect((repo.entries.single as ExerciseDiaryEntry).exercise.toMap(), {
      ...initial.toMap(),
      'thought_after': 'Nuovo pensiero',
    });
  });

  testWidgets('Annulla non aggiorna e un errore non chiude la modifica', (
    t,
  ) async {
    final repo = _Repository([MealDiaryEntry(_meal())])..allowSave = false;
    await t.pumpWidget(MaterialApp(home: DiaryPage(repository: repo)));
    await t.pumpAndSettle();
    await _tap(t, find.text('Modifica'));
    await _tap(t, find.text('Annulla'));
    expect(repo.updates, 0);
    expect(find.text('Diario'), findsOneWidget);
    await _tap(t, find.text('Modifica'));
    await _tap(t, find.text('Salva modifiche'));
    expect(repo.updates, 0);
    expect(find.text('Modifica pasto'), findsOneWidget);
  });

  for (final (label, day) in [
    ('giorno diverso della stessa settimana', DateTime(2026, 12, 12, 9)),
    ('settimana molto lontana', DateTime(2026, 9, 18, 9)),
  ]) {
    testWidgets('Salva e riapre la voce in un $label', (t) async {
      final current = _meal();
      final otherDays = [
        for (var i = 1; i < 10; i++)
          MealDiaryEntry(Meal(
            dateTime: current.dateTime.subtract(Duration(days: 7 * i)),
            startTime: '10:00',
          )),
      ];
      final repo = _Repository([MealDiaryEntry(current), ...otherDays])..moveMealTo = day;
      await t.pumpWidget(MaterialApp(home: DiaryPage(repository: repo)));
      await t.pumpAndSettle();
      await _tap(t, find.text('Modifica'));
      await _tap(t, find.text('Salva modifiche'));
      final found = find.byWidgetPredicate(
        (w) => w is DiaryCompactEventCard && w.highlighted && w.entry is MealDiaryEntry && (w.entry as MealDiaryEntry).meal.id == 42,
      );
      expect(found, findsOneWidget);
      final destination = find.ancestor(of: found, matching: find.byType(WeekExpansionCard));
      expect(t.widget<WeekExpansionCard>(destination).group.monday, mondayOf(day));
      expect(find.text(formatDiaryFullDay(day)), findsOneWidget);
      final screen = t.getRect(find.byType(Scaffold));
      final row = t.getRect(found);
      expect(screen.contains(row.center), isTrue);
      expect(repo.entries, hasLength(10));
    });
  }

  test('L’orario del pasto non usa l’ora di registrazione', () {
    final ore = diaryEditTime('08:15');
    expect(
      dateWithDiaryTime(DateTime(2026, 12, 10, 10, 15), ore!),
      DateTime(2026, 12, 10, 8, 15),
    );
    expect(diaryEditTime('25:00'), isNull);
  });
}
