import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:mi_ascolto/data/database_helper.dart';
import 'package:mi_ascolto/models/emotion_reception.dart';
import 'package:mi_ascolto/models/meal.dart';
import 'package:mi_ascolto/models/exercise.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  test('upgrading a v1 database only adds optional values', () async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    final folder = await Directory.systemTemp.createTemp('mi_ascolto_v1_fixture');
    addTearDown(() => folder.delete(recursive: true));
    await databaseFactory.setDatabasesPath(folder.path);
    final old = await databaseFactory.openDatabase(
      path.join(folder.path, 'diario_alimentare.db'),
      options: OpenDatabaseOptions(
          version: 1,
          onCreate: (db, version) async {
            for (final table in ['meals', 'exercises']) {
              await db.execute('CREATE TABLE ' +
                  table +
                  ' (id INTEGER PRIMARY KEY, note TEXT, emotion_before TEXT, emotional_intensity_before INTEGER)');
              await db.insert(table, {
                'id': 42,
                'note': 'L’acqua e il caffè',
                'emotion_before': '😊 Gioia',
                'emotional_intensity_before': 7,
              });
            }
          }),
    );
    final oldMeals = (await old.query('meals')).single;
    final oldExercises = (await old.query('exercises')).single;
    await old.close();
    final upgraded = await DatabaseHelper.instance.database;
    expect(await upgraded.getVersion(), 2);
    expect((await upgraded.query('meals')).single, {...oldMeals, 'reception_before': null, 'reception_after': null});
    expect((await upgraded.query('exercises')).single, {...oldExercises, 'reception_before': null, 'reception_after': null});
    await upgraded.close();
  });

  test('optional response round-trips and does not change intensity', () {
    final date = DateTime(2026, 12, 11);
    final meal = Meal(
        dateTime: date, startTime: '', emotionalIntensityBefore: 6, emotionBefore: '😊 Gioia', receptionBefore: EmotionReception.easily);
    final exercise =
        Exercise(dateTime: date, emotionalIntensityAfter: 3, emotionAfter: '😑 Noia', receptionAfter: EmotionReception.difficult);
    final savedMeal = Meal.fromMap(meal.toMap());
    final savedExercise = Exercise.fromMap(exercise.toMap());
    expect(savedMeal.receptionBefore, EmotionReception.easily);
    expect(savedMeal.emotionalIntensityBefore, 6);
    expect(savedMeal.copyWith(receptionBefore: null).receptionBefore, isNull);
    expect(savedExercise.receptionAfter, EmotionReception.difficult);
    expect(savedExercise.emotionalIntensityAfter, 3);
    expect(savedExercise.copyWith(durationMinutes: 5).receptionAfter, EmotionReception.difficult);
  });
}
