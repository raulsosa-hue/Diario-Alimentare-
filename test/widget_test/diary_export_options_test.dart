import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mi_ascolto/models/exercise.dart';
import 'package:mi_ascolto/models/meal.dart';
import 'package:mi_ascolto/pages/diary_page.dart';
import 'package:mi_ascolto/repository/diary_repository.dart';

class _Repository extends DiaryRepository {
  _Repository(this.entries);
  final List<DiaryEntry> entries;

  @override
  Future<List<DiaryEntry>> getDiaryEntries() async => entries;
}

final _exercise = ExerciseDiaryEntry(
  Exercise(
    dateTime: DateTime(2026, 12, 9, 21),
    exerciseType: '🚶‍♂️ Camminata',
    durationMinutes: 40,
    intention: 'INTENZIONE_PRIVATA',
    outcome: 'ESITO_PRIVATO',
    thoughtAfter: 'PENSIERO_ESERCIZIO',
  ),
);

void main() {
  testWidgets('Condivisione: scelta esplicita, PDF ridotto e PDF completo', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    const channel = MethodChannel('net.nfet.printing');
    final messenger = tester.binding.defaultBinaryMessenger;
    var request = Completer<MethodCall>();
    var shares = 0;
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'sharePdf') {
        shares++;
        request.complete(call);
      }
      return 1;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    final entries = [
      MealDiaryEntry(Meal(
        dateTime: DateTime(2026, 12, 9, 20),
        startTime: '20:00',
        mealType: 'Pranzo',
        whatEaten: '1 vasetto di yogurt',
        thoughtBefore: 'PENSIERO_PRIVATO',
        emotionAfter: 'EMOZIONE_PRIVATA',
        location: 'LUOGO_PRIVATO',
        withWhom: 'PERSONA_PRIVATA',
        bodySensationsBefore: 'CORPO_PRIVATO',
      )),
      MealDiaryEntry(Meal(
        dateTime: DateTime(2026, 12, 8, 8),
        startTime: '08:00',
        mealType: 'Colazione',
        whatEaten: '2 fette di pane',
      )),
      MealDiaryEntry(Meal(
        dateTime: DateTime(2026, 12, 10, 12),
        startTime: '12:00',
        whatEaten: '  ',
        thoughtAfter: 'PASTO_SENZA_CIBO',
      )),
      _exercise,
    ];
    await tester.pumpWidget(MaterialApp(home: DiaryPage(repository: _Repository(entries))));
    await tester.pumpAndSettle();
    final shareButton = find.byIcon(Icons.ios_share_rounded);
    Future<void> open() async {
      await tester.tap(shareButton);
      await tester.pumpAndSettle();
      expect(find.text('Esporta settimana in PDF'), findsOneWidget);
    }

    await open();
    expect(find.text('Alimenti e attività'), findsOneWidget);
    expect(find.text('Diario completo'), findsOneWidget);
    await tester.tap(find.text('Annulla'));
    await tester.pumpAndSettle();
    expect(shares, 0);

    for (final (label, filename) in [
      ('Alimenti e attività', 'alimenti_e_attivita_2026_12_07.pdf'),
      ('Diario completo', 'diario_2026_12_07.pdf'),
    ]) {
      request = Completer<MethodCall>();
      await open();
      final call = await tester.runAsync(() async {
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
        return request.future.timeout(const Duration(seconds: 10));
      });
      expect(call, isNotNull);
      final params = call!.arguments as Map;
      expect(params['name'], filename);
      final bytes = params['doc'] as Uint8List;
      expect(String.fromCharCodes(bytes.take(4)), '%PDF');
      expect(params['emails'], isNull);
      final fixtures = Platform.environment['TEST_PDF_DIR'];
      if (fixtures != null) {
        File('$fixtures/$filename').writeAsBytesSync(bytes);
      }
      await tester.pumpAndSettle();
    }
    expect(shares, 2);
  });

  testWidgets('Un esercizio senza tipo non esporta una durata predefinita', (
    tester,
  ) async {
    await tester
        .pumpWidget(MaterialApp(home: DiaryPage(repository: _Repository([ExerciseDiaryEntry(Exercise(dateTime: DateTime(2026, 12, 9)))]))));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.ios_share_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Alimenti e attività'));
    await tester.pumpAndSettle();
    expect(find.text('Non ci sono alimenti o attività da esportare questa settimana.'), findsOneWidget);
  });
}
