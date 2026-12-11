import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mi_ascolto/models/exercise.dart';
import 'package:mi_ascolto/models/meal.dart';
import 'package:mi_ascolto/services/pdf_diary_export.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final start = DateTime(2026, 12, 7);

  for (final days in [1, 7]) {
    test('esporta i due formati per $days giorni densi', () async {
      final meals = <Meal>[];
      final activities = <Exercise>[];
      final brief = <BriefPdfEntry>[];
      final longThought = List.generate(
        130,
        (i) => 'Riga ${i + 1} di un pensiero lungo per verificare il diario.',
      ).join('\n');
      final longFood = List.generate(
        84,
        (i) => 'Alimento di prova ${i + 1}, con quantità e ingredienti.',
      ).join('\n');
      for (var day = 0; day < days; day++) {
        for (var i = 0; i < (days == 1 ? 12 : 4); i++) {
          final id = 'D${day + 1}E${i + 1}';
          final at = DateTime(2026, 12, 7 + day, 7 + i);
          final food = day == 0 && i == 1 ? 'INIZIOALIMENTI\n$longFood\nFINEALIMENTI' : 'ALIMENTO$id con pane, verdure e yogurt.';
          final before = day == 0 && i == 3 ? 'INIZIOPENSIERO\n$longThought\nFINEPENSIERO' : 'PENSIEROPRIVATO$id prima del pasto.';
          meals.add(Meal(
            dateTime: at,
            mealType: 'Pranzo',
            startTime: '11:47',
            endTime: '12:29',
            whatEaten: food,
            withWhom: 'COMPAGNIAPRIVATA$id',
            location: 'LUOGOPRIVATO$id',
            emotionBefore: 'EMOZIONEPRIVATA$id',
            bodySensationsAfter: 'SENSAZIONEPRIVATA$id',
            thoughtBefore: before,
            thoughtAfter: 'RIFLESSIONEPRIVATA$id',
          ));
          brief.add((dateTime: at, kind: BriefPdfKind.food, description: food, mealType: 'Pranzo', minutes: null));
          final activity = 'Camminata$id';
          final later = at.add(const Duration(minutes: 25));
          activities.add(Exercise(
              dateTime: later, exerciseType: activity, durationMinutes: 45, intention: 'OBIETTIVOPRIVATO$id', outcome: 'ESITOPRIVATO$id'));
          brief.add((dateTime: later, kind: BriefPdfKind.activity, description: activity, mealType: null, minutes: 45));
        }
      }

      Future<void> check(String name, Future<Uint8List> bytesFuture) async {
        final bytes = await bytesFuture;
        final syntax = String.fromCharCodes(bytes);
        expect(syntax, startsWith('%PDF'));
        expect(RegExp(r'/Type\s*/Page\b').allMatches(syntax).length, greaterThan(1));
        final output = Platform.environment['DIARY_FIXTURES_DIR'];
        if (output != null) File('$output/$days-$name.pdf').writeAsBytesSync(bytes);
      }

      await check('completo', generateWeeklyDiaryPdf(monday: start, meals: meals.reversed.toList(), exercises: activities));
      await check('ridotto', generateWeeklyBriefPdf(monday: start, entries: brief.reversed.toList()));
    });
  }
}
