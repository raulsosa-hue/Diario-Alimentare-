import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:mi_ascolto/models/exercise.dart';
import 'package:mi_ascolto/models/meal.dart';
import 'package:mi_ascolto/services/pdf_diary_export.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final start = DateTime(2026, 12, 7);
  final breakfast = Meal(
    dateTime: DateTime(2026, 12, 7, 8, 15),
    mealType: 'Colazione',
    startTime: '08:15',
    endTime: '08:30',
    location: 'Casa',
    whatEaten: 'Pane e yogurt',
    emotionBefore: 'Calma',
    emotionalIntensityBefore: 7,
    thoughtBefore: 'PRIVATO Prima del pasto',
    bodySensationsAfter: 'Sazietà',
  );
  final walk = Exercise(
    dateTime: DateTime(2026, 12, 7, 13, 30),
    exerciseType: '🚶‍♂️ Camminata',
    durationMinutes: 40,
    emotionalIntensityBefore: 4,
    thoughtAfter: 'PRIVATO Dopo la camminata',
  );
  final lunch = Meal(
    dateTime: DateTime(2026, 12, 8, 12, 55),
    startTime: '13:00',
    mealType: 'Pranzo',
    whatEaten: 'Verdure e riso',
  );

  Future<void> check(
    String name,
    Future<List<int>> Function() generate,
  ) async {
    final bytes = await generate();
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
    final output = Platform.environment['DIARY_FIXTURES_DIR'];
    if (output != null) File('$output/$name.pdf').writeAsBytesSync(bytes);
  }

  test('diario completo con due giorni e campi facoltativi', () async {
    await check(
        'diario-completo',
        () => generateWeeklyDiaryPdf(
              monday: start,
              meals: [lunch, breakfast],
              exercises: [walk],
            ));
  });

  test('diario completo esporta anche appunti lunghi più di una pagina', () async {
    final long = List.generate(130, (i) => 'Riga ${i + 1} con parole italiane.').join('\n');
    final meal = breakfast.copyWith(thoughtBefore: 'INIZIO APPUNTO\n$long\nFINE APPUNTO');
    await check(
        'nota-lunga-completa',
        () => generateWeeklyDiaryPdf(
              monday: start,
              meals: [meal],
              exercises: [walk],
            ));
  });

  test('il PDF ridotto continua ad accettare soltanto la proiezione prevista', () async {
    await check(
        'alimenti-e-attivita',
        () => generateWeeklyBriefPdf(
              monday: start,
              entries: [
                (
                  dateTime: breakfast.dateTime,
                  kind: BriefPdfKind.food,
                  description: breakfast.whatEaten!,
                  mealType: breakfast.mealType,
                  minutes: null
                ),
                (
                  dateTime: walk.dateTime,
                  kind: BriefPdfKind.activity,
                  description: briefActivityName(walk.exerciseType!),
                  mealType: null,
                  minutes: walk.durationMinutes
                ),
              ],
            ));
  });
}
