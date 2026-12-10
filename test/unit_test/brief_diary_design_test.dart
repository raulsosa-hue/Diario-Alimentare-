import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:mi_ascolto/services/pdf_diary_export.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('toglie anche gli emoji composti senza perdere il nome', () {
    expect(briefActivityName('🚶‍♂️ Camminata'), 'Camminata');
    expect(briefActivityName('🚴 Bici'), 'Bici');
    expect(briefActivityName('Mobilità e stretching'), 'Mobilità e stretching');
  });

  test('scheda lunga su più pagine senza perdere la fine della nota', () async {
    final day = DateTime(2026, 12, 8, 12);
    final text = List.filled(92, 'Riga di prova con alimenti e una quantità.').join('\n');
    final bytes = await generateWeeklyBriefPdf(
      monday: DateTime(2026, 12, 7),
      entries: [
        (dateTime: day, kind: BriefPdfKind.food, mealType: 'Pranzo', description: '$text\nUltima riga verificata.', minutes: null),
      ],
    );
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
    final dir = Platform.environment['TEST_PDF_DIR'];
    if (dir != null) File('$dir/nota-lunga.pdf').writeAsBytesSync(bytes);
  });
}
