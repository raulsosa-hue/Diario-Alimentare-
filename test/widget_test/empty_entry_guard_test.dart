import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mi_ascolto/pages/add_meal_page.dart';
import 'package:mi_ascolto/pages/add_exercise_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  for (final (label, form) in [
    ('pasto', const AddMealPage()),
    ('esercizio', const AddExercisePage()),
  ]) {
    testWidgets('$label: default alone never reaches the database', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      await tester.pumpWidget(MaterialApp(home: form));
      await tester.pumpAndSettle();
      for (final action in ['Avanti', 'Avanti', 'Salva']) {
        await tester.tap(find.text(action).hitTestable());
        await tester.pumpAndSettle();
      }
      expect(find.text('Aggiungi qualcosa prima di salvare nel Diario.'), findsOneWidget);
      expect(find.byType(form.runtimeType), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
