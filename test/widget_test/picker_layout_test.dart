import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mi_ascolto/app_locale.dart';
import 'package:mi_ascolto/models/emotions.dart';
import 'package:mi_ascolto/pages/add_meal_page.dart';
import 'package:mi_ascolto/widgets/diary/diary_form_common.dart';
import 'package:mi_ascolto/widgets/emotion_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

void size(WidgetTester tester, double width, double height) {
  tester.view.physicalSize = Size(width, height);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Widget app(Widget home, {String language = 'it', double scale = 1}) => MaterialApp(
      locale: Locale(language),
      supportedLocales: AppLocale.supported,
      localizationsDelegates: const [
        AppLocale.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      ),
      home: home,
    );

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  for (final (language, width, scale, columns) in [
    ('it', 545.0, 1.0, 2),
    ('en', 545.0, 1.0, 2),
    ('es', 320.0, 1.65, 1),
    ('fr', 320.0, 1.85, 1),
  ]) {
    testWidgets('Emotion choices $language: $columns columns and long labels wrap', (tester) async {
      size(tester, width, 640);
      var tapped = '';
      await tester.pumpWidget(app(
        Scaffold(
            body: SingleChildScrollView(
                child: EmotionPicker(
          selected: null,
          onChanged: (value) => tapped = value ?? '',
        ))),
        language: language,
        scale: scale,
      ));
      await tester.pumpAndSettle();

      final options = find.byType(EmotionChoiceButton);
      expect(options, findsNWidgets(kEmotions.length));
      final first = tester.getTopLeft(options.at(0));
      final second = tester.getTopLeft(options.at(1));
      if (columns == 2) {
        expect(first.dy, second.dy);
        expect(second.dx, greaterThan(first.dx));
      } else {
        expect(first.dx, second.dx);
        expect(second.dy, greaterThan(first.dy));
      }
      final canonical = 'Imbarazzo / Vergogna';
      final label = AppLocale(language).text(canonical);
      final text = find.text(label);
      await tester.ensureVisible(text);
      await tester.pumpAndSettle();
      final paragraph = tester.renderObject<RenderParagraph>(text);
      expect(paragraph.didExceedMaxLines, isFalse);
      final boxes = [
        for (final m in RegExp(r'[^\s]+').allMatches(label))
          ...paragraph.getBoxesForSelection(TextSelection(baseOffset: m.start, extentOffset: m.end)),
      ];
      expect(boxes, isNotEmpty);
      expect(boxes.every((box) => box.right <= paragraph.size.width + 0.25), isTrue);
      for (final m in RegExp(r'[^\s]+').allMatches(label)) {
        final wordBoxes = paragraph.getBoxesForSelection(TextSelection(baseOffset: m.start, extentOffset: m.end));
        expect(wordBoxes.map((box) => box.top).toSet(), hasLength(1));
      }
      await tester.tap(text);
      expect(tapped, canonical);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Bottom sheet: fixed actions stay in place and the final choice is reachable', (tester) async {
    size(tester, 320, 570);
    String? selected;
    await tester.pumpWidget(app(
      Scaffold(
          body: Builder(
              builder: (context) => TextButton(
                    onPressed: () => EntryEmotionSheet.show(
                      context: context,
                      title: 'Emozione prima',
                      selected: null,
                      accentColor: Colors.orange,
                      softColor: Colors.white,
                      textDark: Colors.black,
                      textMuted: Colors.black54,
                      onChanged: (value) => selected = value,
                    ),
                    child: const Text('OPEN'),
                  ))),
      language: 'fr',
      scale: 1.85,
    ));
    await tester.tap(find.text('OPEN'));
    await tester.pumpAndSettle();
    final close = find.byTooltip('Fermer');
    final clear = find.text(AppLocale('fr').text('Non so ancora'));
    final custom = find.text(AppLocale('fr').text('Altra emozione'));
    for (final action in [close, clear, custom]) {
      expect(action.hitTestable(), findsOneWidget);
    }
    final clearBefore = tester.getCenter(clear);
    final finalChoice = find.text(AppLocale('fr').text('Vuoto'));
    if (finalChoice.evaluate().isEmpty) {
      await tester.scrollUntilVisible(finalChoice, 115,
          scrollable: find
              .descendant(
                of: find.byType(EmotionPicker),
                matching: find.byType(Scrollable),
              )
              .first);
    }
    await tester.ensureVisible(finalChoice);
    await tester.pumpAndSettle();
    expect(finalChoice.hitTestable(), findsOneWidget);
    expect(tester.getCenter(clear), clearBefore);
    await tester.tap(finalChoice);
    await tester.pumpAndSettle();
    expect(selected, 'Vuoto');
    expect(tester.takeException(), isNull);
  });

  testWidgets('Physical sensations remain editable with keyboard on a small screen', (tester) async {
    size(tester, 330, 640);
    await tester.pumpWidget(app(const AddMealPage()));
    await tester.pumpAndSettle();
    final field = find.byWidgetPredicate((w) => w is TextField && w.decoration?.hintText == 'Che sensazioni fisiche noto?');
    await tester.ensureVisible(field);
    await tester.enterText(field, 'Spalle rilassate e respiro tranquillo');
    tester.view.viewInsets = const FakeViewPadding(bottom: 270);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpAndSettle();
    await tester.ensureVisible(field);
    await tester.pumpAndSettle();
    expect(field.hitTestable(), findsOneWidget);
    expect(tester.widget<TextField>(field).controller?.text, 'Spalle rilassate e respiro tranquillo');
    expect(tester.takeException(), isNull);
  });

  testWidgets('Date and Change stay legible and tappable at large type', (tester) async {
    size(tester, 280, 450);
    var tapped = 0;
    await tester.pumpWidget(app(
      Scaffold(
          body: EntrySetupCard(
        dateTime: DateTime(2026, 12, 11, 9, 23),
        accentColor: Colors.blue,
        softColor: Colors.blue.shade50,
        textDark: Colors.black,
        onDateTap: () => tapped++,
      )),
      language: 'fr',
      scale: 1.8,
    ));
    final change = find.text(const AppLocale('fr').text('Cambia'));
    expect(change.hitTestable(), findsOneWidget);
    expect(find.textContaining('09:23'), findsOneWidget);
    await tester.tap(change);
    expect(tapped, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Meal type sheet can reach its last row on a short screen', (tester) async {
    size(tester, 320, 460);
    await tester.pumpWidget(app(const AddMealPage(), scale: 1.65));
    await tester.pumpAndSettle();
    final mealStep = find.text('Pasto').first;
    await tester.ensureVisible(mealStep);
    await tester.tap(mealStep);
    await tester.pumpAndSettle();
    final picker = find.text('Tipo di pasto');
    await tester.ensureVisible(picker);
    await tester.tap(picker);
    await tester.pumpAndSettle();
    final last = find.text('Spuntino');
    await tester.ensureVisible(last);
    await tester.pumpAndSettle();
    expect(last.hitTestable(), findsOneWidget);
    await tester.tap(last);
    await tester.pumpAndSettle();
    expect(find.text('Spuntino'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
