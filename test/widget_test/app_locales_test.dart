import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mi_ascolto/app_locale.dart';
import 'package:mi_ascolto/models/meal.dart';
import 'package:mi_ascolto/models/exercise.dart';
import 'package:mi_ascolto/pages/add_meal_page.dart';
import 'package:mi_ascolto/pages/home_page.dart';
import 'package:mi_ascolto/pages/diary_page.dart';
import 'package:mi_ascolto/repository/diary_repository.dart';
import 'package:mi_ascolto/services/pdf_diary_export.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Repository extends DiaryRepository {
  _Repository(this.meal);
  final Meal meal;
  @override
  Future<List<DiaryEntry>> getDiaryEntries() async => [MealDiaryEntry(meal)];
}

Widget _localized(String code, Widget child) => MaterialApp(
      locale: Locale(code),
      supportedLocales: AppLocale.supported,
      localizationsDelegates: const [
        AppLocale.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: child,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final monday = DateTime(2026, 12, 7);
  final meal = Meal(
      dateTime: monday,
      mealType: 'Colazione',
      startTime: '08:00',
      whatEaten: 'Yogurt e miele',
      thoughtBefore: 'TEST_PENSIERO_PRIVATO',
      emotionAfter: '😊 Gioia');
  for (final (code, entry, next, breakfast, complete, brief) in [
    ('it', 'PASTO', 'Avanti', 'Tipo di pasto', 'Diario completo', 'Alimenti e attività'),
    ('en', 'MEAL', 'Next', 'Meal type', 'Full diary', 'Food and activity'),
    ('es', 'COMIDA', 'Siguiente', 'Tipo de comida', 'Diario completo', 'Alimentos y actividad'),
    ('fr', 'REPAS', 'Suivant', 'Type de repas', 'Journal complet', 'Aliments et activités'),
  ]) {
    testWidgets('$code: Home > Pasto e Diario > scelta condivisione', (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(_localized(code, const HomePage()));
      await tester.pumpAndSettle();
      await tester.tap(find.text(entry));
      await tester.pumpAndSettle();
      expect(find.byType(AddMealPage), findsOneWidget);
      await tester.tap(find.text(next));
      await tester.pumpAndSettle();
      expect(find.text(breakfast).hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(Container());
      await tester.pumpAndSettle();
      await tester.pumpWidget(_localized(code, DiaryPage(repository: _Repository(meal))));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.ios_share_rounded));
      await tester.pumpAndSettle();
      expect(find.text(complete), findsOneWidget);
      expect(find.text(brief), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    test('$code: both PDFs render; canonical choices and text persist', () async {
      final original = meal.toMap();
      final locale = AppLocale(code);
      final full = await generateWeeklyDiaryPdf(
        monday: monday,
        meals: [meal],
        exercises: [
          Exercise(dateTime: monday, exerciseType: '🚶‍♂️ Camminata', durationMinutes: 24),
        ],
        locale: locale,
      );
      final reduced = await generateWeeklyBriefPdf(
        monday: monday,
        entries: [
          (dateTime: monday, kind: BriefPdfKind.food, description: meal.whatEaten!, mealType: meal.mealType, minutes: null),
        ],
        locale: locale,
      );
      expect(String.fromCharCodes(full.take(4)), '%PDF');
      expect(String.fromCharCodes(reduced.take(4)), '%PDF');
      expect(meal.toMap(), original);
      final dir = Platform.environment['TEST_PDF_DIR'];
      if (dir != null) {
        File('$dir/full-$code.pdf').writeAsBytesSync(full);
        File('$dir/brief-$code.pdf').writeAsBytesSync(reduced);
      }
    });
  }
  testWidgets('unsupported language falls back to Italian', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(_localized('de', const HomePage()));
    await tester.pumpAndSettle();
    expect(find.text('PASTO'), findsOneWidget);
  });
  test('translated values do not change unadorned manual input', () {
    const locale = AppLocale('en');
    expect(locale.choice('🚶‍♂️ Camminata'), '🚶‍♂️ Walking');
    expect(locale.choice('Camminata'), 'Camminata');
    expect(locale.choice('😊 nota personale'), '😊 nota personale');
  });
}
