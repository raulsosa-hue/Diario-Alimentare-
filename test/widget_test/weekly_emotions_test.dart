import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mi_ascolto/models/exercise.dart';
import 'package:mi_ascolto/models/meal.dart';
import 'package:mi_ascolto/repository/diary_repository.dart';
import 'package:mi_ascolto/utils/weekly_emotions.dart';
import 'package:mi_ascolto/styles.dart';
import 'package:mi_ascolto/widgets/diary/week_expansion_card.dart';
import 'package:mi_ascolto/widgets/diary/diary_phase_badge.dart';

MealDiaryEntry meal(String date, String? before, String? after) => MealDiaryEntry(Meal.fromMap({
      'date_time': date,
      'meal_type': 'Colazione',
      'start_time': '08:00',
      'end_time': '',
      'emotion_before': before,
      'emotion_after': after,
    }));

ExerciseDiaryEntry exercise(String date, String? before, String? after) => ExerciseDiaryEntry(Exercise.fromMap({
      'date_time': date,
      'exercise_type': 'Camminata',
      'emotion_before': before,
      'emotion_after': after,
    }));

void main() {
  test('returns distinct labels from Prima and Dopo within the given week', () {
    final groups = buildDiaryWeekGroups([
      meal('2026-12-10T08:00:00', '😊  Gioia', 'Gioia'),
      exercise('2026-12-09T08:00:00', '😂 Gioia', '😰 Ansia'),
      meal('2026-12-07T08:00:00', '  Él an  ', 'Non so ancora'),
      exercise('2026-12-08T08:00:00', 'él  an', 'Attesa Gioia'),
      meal('2026-12-06T08:00:00', 'Paura', null),
    ]);
    final first = annotatedWeeklyEmotions(groups.first);
    expect(first.before, ['Él an', 'Gioia']);
    expect(first.after, ['Ansia', 'Attesa Gioia', 'Gioia']);
    final previous = annotatedWeeklyEmotions(groups.last);
    expect(previous.before, ['Paura']);
    expect(previous.after, isEmpty);
  });

  testWidgets('summary is optional and shows only chosen emotions', (tester) async {
    final groups = buildDiaryWeekGroups([
      meal('2026-12-10T08:00:00', '😊 Gioia', '😊 Gioia'),
      exercise('2026-12-09T08:00:00', '😰 Ansia', null),
    ]);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: WeekExpansionCard(
            group: groups.first,
            initiallyExpanded: true,
            isSharing: false,
            onShare: () {},
            onEntryTap: (_) {},
          ),
        ),
      ),
    ));
    final title = find.text('Emozioni annotate');
    expect(title, findsOneWidget);
    expect(find.text('Ansia'), findsNothing);
    await tester.tap(title);
    await tester.pumpAndSettle();
    final panel = find.byType(ExpansionTile);
    final ansia = find.descendant(of: panel, matching: find.text('Ansia'));
    final gioia = find.descendant(of: panel, matching: find.text('Gioia'));
    expect(ansia, findsOneWidget);
    expect(gioia, findsNWidgets(2));
    final before = find.descendant(of: panel, matching: find.text('PRIMA'));
    final after = find.descendant(of: panel, matching: find.text('DOPO'));
    expect(before, findsOneWidget);
    expect(after, findsOneWidget);
    final subtitle = find.text('Prima e dopo i pasti e gli esercizi');
    expect(subtitle, findsOneWidget);
    expect(tester.getTopLeft(subtitle).dy, lessThan(tester.getTopLeft(before).dy));
    final badges = tester
        .widgetList<DiaryPhaseBadge>(
          find.descendant(of: panel, matching: find.byType(DiaryPhaseBadge)),
        )
        .toList();
    expect(badges.map((badge) => badge.label), ['PRIMA', 'DOPO']);
    expect(badges.map((badge) => badge.accent), [DS.diaryBeforeAccent, DS.diaryAfterAccent]);
    expect(tester.widget<Text>(gioia.first).style!.color, DS.textPrimary);
    expect(tester.widget<Text>(gioia.last).style!.color, DS.textPrimary);
    expect(tester.getTopLeft(before).dy, lessThan(tester.getTopLeft(ansia).dy));
    expect(tester.getTopLeft(ansia).dy, lessThan(tester.getTopLeft(gioia.first).dy));
    expect(tester.getTopLeft(gioia.first).dy, lessThan(tester.getTopLeft(after).dy));
    expect(tester.getTopLeft(after).dy, lessThan(tester.getTopLeft(gioia.last).dy));
    expect(find.descendant(of: panel, matching: find.textContaining(RegExp(r'\d'))), findsNothing);
    expect(find.textContaining('Paura'), findsNothing);
    final note = find.text('Sono le emozioni che hai annotato, non un bilancio della settimana.');
    expect(note, findsOneWidget);
    expect(tester.getTopLeft(note).dy, greaterThan(tester.getTopLeft(gioia.last).dy));
    await tester.tap(title);
    await tester.pumpAndSettle();
    expect(find.text('Ansia'), findsNothing);
  });

  testWidgets('a phase without annotations has no heading or zero', (tester) async {
    final group = buildDiaryWeekGroups([
      meal('2026-12-10T08:00:00', 'Non so ancora', 'Gioia'),
    ]).single;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: WeekExpansionCard(
            group: group,
            initiallyExpanded: true,
            isSharing: false,
            onShare: () {},
            onEntryTap: (_) {},
          ),
        ),
      ),
    ));
    await tester.tap(find.text('Emozioni annotate'));
    await tester.pumpAndSettle();
    final panel = find.byType(ExpansionTile);
    expect(find.descendant(of: panel, matching: find.text('PRIMA')), findsNothing);
    expect(find.descendant(of: panel, matching: find.text('DOPO')), findsOneWidget);
  });

  test('large week ignores incomplete and unselected emotions', () {
    final entries = [
      for (var i = 0; i < 1500; ++i)
        if (i.isEven) meal('2026-12-10T08:00:00', '  ', 'Non so ancora') else exercise('2026-12-09T08:00:00', 'Gioia', null),
      meal('2026-12-07T08:00:00', null, 'Serenità'),
      meal('2026-12-13T23:59:59', 'Ansia', null),
      exercise('2026-12-14T00:00:00', 'Paura', 'Paura'),
    ];
    final weeks = buildDiaryWeekGroups(entries);
    expect(weeks, hasLength(2));
    expect(annotatedWeeklyEmotions(weeks.first).before, ['Paura']);
    final selected = annotatedWeeklyEmotions(weeks.last);
    expect(selected.before, ['Ansia', 'Gioia']);
    expect(selected.after, ['Serenità']);
  });

  testWidgets('summary recomputes when entries are deleted', (tester) async {
    final complete = meal('2026-12-10T08:00:00', 'Ansia', 'Gioia');
    final repeated = exercise('2026-12-09T08:00:00', 'Ansia', null);
    final incomplete = meal('2026-12-08T08:00:00', null, 'Non so ancora');
    final mountedEntries = ValueNotifier<List<DiaryEntry>>([
      complete,
      repeated,
      incomplete,
    ]);
    addTearDown(mountedEntries.dispose);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: ValueListenableBuilder<List<DiaryEntry>>(
            valueListenable: mountedEntries,
            builder: (_, entries, child) => WeekExpansionCard(
              group: buildDiaryWeekGroups(entries).single,
              initiallyExpanded: true,
              isSharing: false,
              onShare: () {},
              onEntryTap: (_) {},
            ),
          ),
        ),
      ),
    ));
    final title = find.text('Emozioni annotate');
    final summary = find.byType(ExpansionTile);
    Finder label(String value) => find.descendant(of: summary, matching: find.text(value));
    expect(label('Ansia'), findsNothing);
    await tester.tap(title);
    await tester.pumpAndSettle();
    expect(label('Ansia'), findsOneWidget);
    expect(label('Gioia'), findsOneWidget);

    mountedEntries.value = [repeated, incomplete];
    await tester.pumpAndSettle();
    expect(label('Ansia'), findsOneWidget);
    expect(label('Gioia'), findsNothing);
    expect(label('DOPO'), findsNothing);

    mountedEntries.value = [incomplete];
    await tester.pumpAndSettle();
    expect(title, findsNothing);
  });
}
