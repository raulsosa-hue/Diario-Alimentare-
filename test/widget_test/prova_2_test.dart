import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mi_ascolto/data/database_helper.dart';
import 'package:mi_ascolto/pages/add_exercise_page.dart';
import 'package:mi_ascolto/pages/add_meal_page.dart';
import 'package:mi_ascolto/pages/home_page.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  for (final (label, page) in [
    ('pasto', const AddMealPage()),
    ('esercizio', const AddExercisePage()),
  ]) {
    testWidgets(
      '$label: emozione facoltativa, Noia, intensità azzerata se saltata',
      (tester) async {
        await tester.pumpWidget(MaterialApp(home: page));
        await tester.pumpAndSettle();
        expect(
          find.textContaining('Scrivi solo quello che ti va'),
          findsOneWidget,
        );
        final before = find.text('Che emozione sento?');
        expect(find.byType(Slider), findsNothing);
        await tapVisible(tester, before);
        expect(find.text('Non so ancora'), findsOneWidget);
        expect(find.textContaining("Fame d'amore"), findsOneWidget);
        final noia = find.textContaining('Noia');
        expect(noia, findsOneWidget);
        await tapVisible(tester, noia);
        final slider = find.byType(Slider);
        expect(slider, findsOneWidget);
        expect(tester.widget<Slider>(slider).value, 0);
        await tapVisible(tester, slider);
        expect(tester.widget<Slider>(slider).value, greaterThan(0));
        await tapVisible(tester, find.text('Noia'));
        await tapVisible(tester, find.text('Non so ancora'));
        expect(find.byType(Slider), findsNothing);
        expect(find.text('Noia'), findsNothing);
        await tapVisible(tester, before);
        await tapVisible(tester, noia);
        expect(tester.widget<Slider>(slider).value, 0);
        await tapVisible(tester, find.text('Dopo'));
        expect(find.byType(Slider), findsNothing);
        expect(find.text('Che emozione sento adesso?'), findsOneWidget);
      },
    );
  }

  testWidgets('Pasto salvato dal terzo passaggio con il solo pensiero', (
    tester,
  ) async {
    sqfliteFfiInit();
    databaseFactory = createDatabaseFactoryFfi(ffiInit: sqfliteFfiInit);
    final db = DatabaseHelper.instance;
    await tester.runAsync(() async {
      final temp = await Directory.systemTemp.createTemp('mi-ascolto-prova2-');
      await databaseFactory.setDatabasesPath(temp.path);
      final sql = await db.database;
      await sql.delete('meals');
    });
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: HomePage()));
    await tester.pumpAndSettle();
    expect(find.text('Un momento per ascoltarti'), findsOneWidget);
    expect(find.text('ESERCIZIO'), findsOneWidget);
    expect(find.text('DIARIO'), findsOneWidget);
    await tapVisible(tester, find.text('PASTO'));
    final thought = find.widgetWithText(
      TextField,
      'Che pensiero noto?',
    );
    await tester.ensureVisible(thought);
    await tester.enterText(thought, 'volevo fermarmi un minuto.');
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Avanti'));
    expect(find.text('Fine (facoltativa)'), findsOneWidget);
    await tapVisible(tester, find.text('Avanti'));
    final save = find.text('Salva');
    await tester.ensureVisible(save);
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await tester.tap(save);
      for (var attempt = 0; attempt < 20; attempt++) {
        if ((await db.getAllMeals()).isNotEmpty) break;
        await Future<void>.delayed(const Duration(milliseconds: 25));
      }
    });
    await tester.pumpAndSettle();
    final rows = await tester.runAsync(db.getAllMeals);
    final meal = rows!.single;
    expect(meal.thoughtBefore, 'Volevo fermarmi un minuto.');
    expect(meal.emotionBefore, isNull);
    expect(meal.emotionalIntensityBefore, 0);
    expect(meal.endTime, isEmpty);
    expect(meal.startTime, matches(RegExp(r'^\d{2}:\d{2}$')));
    expect(meal.mealType, isEmpty);
    expect(find.text('Un momento per ascoltarti'), findsOneWidget);
  });
}
