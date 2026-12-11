import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mi_ascolto/app_locale.dart';
import 'package:mi_ascolto/models/emotion_reception.dart';
import 'package:mi_ascolto/widgets/diary/emotion_reception_question.dart';

void main() {
  for (final code in ['it', 'en', 'es', 'fr']) {
    testWidgets('$code: neutral choices fit a small screen and can be cleared', (t) async {
      t.view.physicalSize = const Size(320, 570);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      EmotionReception? response;
      await t.pumpWidget(MaterialApp(
        locale: Locale(code),
        supportedLocales: AppLocale.supported,
        localizationsDelegates: const [
          AppLocale.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(1.7)),
          child: child!,
        ),
        home: Scaffold(
            body: SingleChildScrollView(
                child: StatefulBuilder(
          builder: (_, state) => EmotionReceptionQuestion(value: response, onChanged: (v) => state(() => response = v)),
        ))),
      ));
      await t.pumpAndSettle();
      final translation = AppLocale(code);
      expect(find.byIcon(Icons.radio_button_unchecked), findsNothing);
      final open = find.text(translation.text('Aggiungi una riflessione sull’emozione'));
      expect(open, findsOneWidget);
      await t.tap(open);
      await t.pumpAndSettle();
      expect(find.byIcon(Icons.radio_button_unchecked), findsNWidgets(3));
      expect(find.byIcon(Icons.radio_button_checked), findsNothing);
      final info = find.byTooltip(translation.text('Intensità e accoglienza'));
      await t.tap(info);
      await t.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      await t.tap(find.text(translation.text('Chiudi')));
      await t.pumpAndSettle();
      for (final option in EmotionReception.values) {
        expect(translation.hasTranslation(option.label), isTrue);
        expect(find.text(translation.text(option.label)), findsOneWidget);
      }
      final choice = find.text(translation.text(EmotionReception.neither.label));
      await t.ensureVisible(choice);
      await t.tap(choice);
      await t.pumpAndSettle();
      expect(response, EmotionReception.neither);
      final disclosure = find.text(translation.text('Riflessione sull’emozione'));
      await t.ensureVisible(disclosure);
      await t.pumpAndSettle();
      await t.tap(disclosure);
      await t.pumpAndSettle();
      expect(find.byIcon(Icons.radio_button_checked), findsNothing);
      expect(response, EmotionReception.neither);
      await t.tap(disclosure);
      await t.pumpAndSettle();
      expect(find.byIcon(Icons.radio_button_checked), findsOneWidget);
      await t.ensureVisible(choice);
      await t.pumpAndSettle();
      await t.tap(choice);
      await t.pumpAndSettle();
      expect(response, isNull);
      expect(t.takeException(), isNull);
    });
  }
}
