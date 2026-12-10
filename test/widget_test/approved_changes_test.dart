import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mi_ascolto/models/emotions.dart';
import 'package:mi_ascolto/models/exercise.dart';
import 'package:mi_ascolto/models/meal.dart';
import 'package:mi_ascolto/pages/add_exercise_page.dart';
import 'package:mi_ascolto/pages/add_meal_page.dart';
import 'package:mi_ascolto/pages/diary_page.dart';
import 'package:mi_ascolto/repository/diary_repository.dart';
import 'package:mi_ascolto/widgets/diary/diary_compact_event_card.dart';
import 'package:mi_ascolto/widgets/emotion_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _TestRepository extends DiaryRepository {
  _TestRepository(this.entries);

  List<DiaryEntry> entries;
  bool deleteSucceeds = true;
  int loads = 0;
  final deleted = <DiaryEntry>[];

  @override
  Future<List<DiaryEntry>> getDiaryEntries() async {
    loads++;
    return List.of(entries);
  }

  @override
  Future<bool> deleteEntry(DiaryEntry entry) async {
    if (!deleteSucceeds) return false;
    deleted.add(entry);
    return entries.remove(entry);
  }
}

void main() {
  testWidgets(
    'Diario conferma, elimina solo la scheda, lascia dettaglio e condivisione',
    (tester) async {
      final day = DateTime(2026, 12, 4);
      final meal = MealDiaryEntry(
        Meal(
          dateTime: day.add(const Duration(hours: 12)),
          mealType: 'Pranzo',
          startTime: '12:00',
          endTime: '12:15',
        ),
      );
      final exercise = ExerciseDiaryEntry(
        Exercise(
          dateTime: day.add(const Duration(hours: 14)),
          exerciseType: 'Camminata',
        ),
      );
      final repository = _TestRepository([meal, exercise]);
      await tester.pumpWidget(
        MaterialApp(home: DiaryPage(repository: repository)),
      );
      await tester.pumpAndSettle();

      final exerciseCard = find.ancestor(
        of: find.text('Camminata'),
        matching: find.byType(DiaryCompactEventCard),
      );
      final exerciseDelete = find.descendant(
        of: exerciseCard,
        matching: find.text('Elimina'),
      );
      final dialog = find.byType(AlertDialog);
      final confirm = find.descendant(
        of: dialog,
        matching: find.text('Elimina'),
      );
      await tester.ensureVisible(exerciseDelete);
      await tester.pumpAndSettle();
      await tester.tap(exerciseDelete);
      await tester.pumpAndSettle();
      expect(find.text('Eliminare questo esercizio?'), findsOneWidget);
      expect(find.text('Dettaglio evento'), findsNothing);
      await tester.tap(find.text('Annulla'));
      await tester.pumpAndSettle();
      expect(repository.deleted, isEmpty);
      expect(repository.loads, 1);

      // A DB refusal leaves the row visible and does not reload the diary.
      repository.deleteSucceeds = false;
      await tester.tap(exerciseDelete);
      await tester.pumpAndSettle();
      await tester.tap(confirm);
      await tester.pumpAndSettle();
      expect(find.text('Impossibile eliminare questo evento.'), findsOneWidget);
      expect(find.text('Camminata'), findsOneWidget);
      expect(repository.loads, 1);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      repository.deleteSucceeds = true;
      await tester.tap(exerciseDelete);
      await tester.pumpAndSettle();
      await tester.tap(confirm);
      await tester.pumpAndSettle();
      expect(repository.deleted, [exercise]);
      expect(repository.loads, 2);
      expect(find.text('Camminata'), findsNothing);
      expect(find.text('Pranzo'), findsOneWidget);
      expect(find.byIcon(Icons.ios_share_rounded), findsOneWidget);
      await tester.ensureVisible(find.text('Pranzo'));
      await tester.tap(find.text('Pranzo'));
      await tester.pumpAndSettle();
      expect(find.text('Dettaglio evento'), findsOneWidget);
    },
  );

  for (final (label, page, draftKey, otherDraftKey) in [
    (
      'pasto',
      const AddMealPage(),
      'add_meal_draft_v1',
      'add_exercise_draft_v1',
    ),
    (
      'esercizio',
      const AddExercisePage(),
      'add_exercise_draft_v1',
      'add_meal_draft_v1',
    ),
  ]) {
    testWidgets('Prima e Dopo ($label) aprono la stessa griglia', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(MaterialApp(home: page));
      await tester.pumpAndSettle();
      final before = find.text('Che emozione sento?');
      await tester.ensureVisible(before);
      await tester.tap(before);
      await tester.pumpAndSettle();
      expect(find.text('Emozioni prima'), findsOneWidget);
      expect(find.byType(FilterChip), findsNWidgets(kEmotions.length));
      await tester.tap(find.textContaining('Ansia'));
      await tester.pumpAndSettle();
      expect(find.text('Ansia'), findsOneWidget);

      final afterStep = find.text('Dopo');
      await tester.ensureVisible(afterStep);
      await tester.tap(afterStep);
      await tester.pumpAndSettle();
      final after = find.text('Che emozione sento adesso?');
      await tester.ensureVisible(after);
      await tester.tap(after);
      await tester.pumpAndSettle();
      expect(find.text('Emozioni dopo'), findsOneWidget);
      expect(find.byType(FilterChip), findsNWidgets(kEmotions.length));
      expect(
        tester
            .widgetList<FilterChip>(find.byType(FilterChip))
            .where((chip) => chip.selected),
        isEmpty,
      );
    });

    testWidgets('Scarta bozza ($label) solo alla fine e isola le altre bozze', (
      tester,
    ) async {
      final draft = jsonEncode({'currentStep': 0, 'thoughtBefore': 'Esempio'});
      final otherDraft = jsonEncode({
        'currentStep': 1,
        'thoughtBefore': 'Da tenere',
      });
      SharedPreferences.setMockInitialValues({
        draftKey: draft,
        otherDraftKey: otherDraft,
      });
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () =>
                    Navigator.of(context)
                        .push(MaterialPageRoute<void>(builder: (_) => page)),
                child: const Text('Apri esempio'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Apri esempio'));
      await tester.pumpAndSettle();
      expect(find.text('Scarta bozza'), findsNothing);
      await tester.tap(find.text('Dopo'));
      await tester.pumpAndSettle();
      expect(find.text('Salva'), findsOneWidget);
      expect(find.text('Salva e continua dopo'), findsOneWidget);
      expect(find.text('Scarta bozza'), findsOneWidget);
      await tester.tap(find.text('Scarta bozza'));
      await tester.pumpAndSettle();
      expect(find.text('Scartare questa bozza?'), findsOneWidget);
      await tester.tap(find.text('Annulla'));
      await tester.pumpAndSettle();
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString(draftKey), draft);

      await tester.tap(find.text('Scarta bozza'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Scarta bozza'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Apri esempio'), findsOneWidget);
      expect(prefs.containsKey(draftKey), isFalse);
      expect(prefs.getString(otherDraftKey), otherDraft);
    });
  }

  testWidgets(
    'Griglia alfabetica preserva tutte le emozioni e il campo libero',
    (tester) async {
      String? selected;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: StatefulBuilder(
                builder: (context, update) => EmotionPicker(
                  selected: selected,
                  onChanged: (value) => update(() => selected = value),
                ),
              ),
            ),
          ),
        ),
      );
      final expected = [
        for (final emotion in kEmotions) '${emotion.emoji}  ${emotion.label}',
      ];
      final alphabetical = List<EmotionItem>.of(kEmotions)
        ..sort((a, b) => a.label.compareTo(b.label));
      final actual = tester
          .widgetList<FilterChip>(find.byType(FilterChip))
          .map((chip) => (chip.label as Text).data)
          .toList();
      expect(actual, unorderedEquals(expected));
      expect(actual, [
        for (final emotion in alphabetical)
          '${emotion.emoji}  ${emotion.label}',
      ]);
      for (final category in [
        'Piacevoli',
        'Affettive profonde',
        'Difficili',
        'Miste o neutre',
        'Altre',
      ]) {
        expect(find.text(category), findsNothing);
      }

      final other = find.text('Altra emozione');
      await tester.ensureVisible(other);
      await tester.tap(other);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '  Senso di sollievo  ');
      await tester.tap(find.text('Aggiungi'));
      await tester.pumpAndSettle();
      expect(selected, 'Senso di sollievo');
      expect(find.text('•  Senso di sollievo'), findsOneWidget);
    },
  );
}
