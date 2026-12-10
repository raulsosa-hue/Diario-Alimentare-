import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mi_ascolto/pages/add_exercise_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Esercizio compatto: titolo prima dei comandi e passi separati', (tester) async {
    SharedPreferences.setMockInitialValues({
      'add_exercise_draft_v1': '{"selectedExerciseType":"Camminata","durationMinutes":40}',
    });
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: AddExercisePage()));
    await tester.pumpAndSettle();
    expect(find.text('Prima dell’esercizio'), findsOneWidget);
    expect(find.text('Tipo di movimento'), findsNothing);
    await tester.tap(find.text('Avanti'));
    await tester.pumpAndSettle();
    final title = find.text('Che movimento hai fatto e per quanto tempo?');
    final type = find.text('Tipo di movimento');
    final duration = find.text('Durata');
    expect(tester.getTopLeft(title).dy, lessThan(tester.getTopLeft(type).dy));
    expect(tester.getTopLeft(type).dy, lessThan(tester.getTopLeft(duration).dy));
    expect(find.textContaining('Scegli sopra'), findsNothing);
    expect(find.textContaining('Scrivi solo quello'), findsNothing);
    expect(find.text('Suggerimento'), findsNothing);
    final plus = find.byKey(const Key('exercise_duration_plus'));
    final minus = find.byKey(const Key('exercise_duration_minus'));
    expect(tester.getSize(plus).width, greaterThanOrEqualTo(44));
    expect(tester.getSize(minus).width, greaterThanOrEqualTo(44));
    await tester.tap(plus);
    await tester.pumpAndSettle();
    expect(find.text('45 min'), findsOneWidget);
    await tester.tap(minus);
    await tester.pumpAndSettle();
    expect(find.text('40 min'), findsOneWidget);
    await tester.tap(find.text('Avanti'));
    await tester.pumpAndSettle();
    expect(find.text('Dopo l’esercizio'), findsOneWidget);
    expect(find.textContaining('Scrivi solo quello'), findsOneWidget);
    expect(find.text('Tipo di movimento'), findsNothing);
  });
}
