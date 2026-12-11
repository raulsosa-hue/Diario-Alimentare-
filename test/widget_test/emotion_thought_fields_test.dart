import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mi_ascolto/app_locale.dart';
import 'package:mi_ascolto/pages/add_exercise_page.dart';
import 'package:mi_ascolto/pages/add_meal_page.dart';
import 'package:mi_ascolto/widgets/diary/diary_form_common.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const cases = {
    'it': ('Che pensiero noto?', 'Che pensiero noto adesso?'),
    'en': ('What thought do I notice?', 'What thought do I notice now?'),
    'es': ('¿Qué pensamiento noto?', '¿Qué pensamiento noto ahora?'),
    'fr': (
      'Quelle pensée est-ce que je remarque ?',
      'Quelle pensée est-ce que je remarque maintenant ?',
    ),
  };
  final forms = <String, Widget>{
    'pasto': const AddMealPage(),
    'esercizio': const AddExercisePage(),
  };
  for (final (code, prompts) in cases.entries.map((e) => (e.key, e.value))) {
    for (final form in forms.entries) {
      testWidgets(
        '$code: icone, domande e colori del campo ${form.key} prima e dopo',
        (tester) async {
          SharedPreferences.setMockInitialValues({});
          tester.view.physicalSize = const Size(320, 570);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          await tester.pumpWidget(
            MaterialApp(
              locale: Locale(code),
              supportedLocales: AppLocale.supported,
              localizationsDelegates: const [
                AppLocale.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              home: form.value,
            ),
          );
          await tester.pumpAndSettle();
          final locale = AppLocale(code);
          Color checkFields(String emotion, String thought) {
            final emotionTile = tester.widget<EntrySelectorTile>(
              find.widgetWithText(EntrySelectorTile, locale.text(emotion)),
            );
            final thoughtField = tester.widget<EntrySoftTextField>(
              find.byWidgetPredicate(
                (w) => w is EntrySoftTextField && w.hint == thought,
              ),
            );
            expect(emotionTile.icon, Icons.favorite_border_rounded);
            expect(thoughtField.icon, isNull);
            expect(
              (thoughtField.prefixIcon as EntryThoughtIcon).color,
              thoughtField.accentColor,
            );
            expect(emotionTile.accentColor, thoughtField.accentColor);
            return emotionTile.accentColor;
          }

          final before = checkFields('Che emozione sento?', prompts.$1);
          for (var i = 0; i < 2; i++) {
            await tester.tap(find.text(locale.text('Avanti')));
            await tester.pumpAndSettle();
          }
          final after = checkFields('Che emozione sento adesso?', prompts.$2);
          expect(before, EntryFormColors.orange);
          expect(after, EntryFormColors.blue);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}
