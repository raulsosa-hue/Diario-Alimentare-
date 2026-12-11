import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mi_ascolto/main.dart';

void main() {
  testWidgets('globe switches four languages with Italian as the default', (tester) async {
    tester.binding.platformDispatcher.localesTestValue = const [Locale('en')];
    addTearDown(tester.binding.platformDispatcher.clearLocalesTestValue);
    final selections = <String?>[];
    await tester.pumpWidget(DiarioApp(onLocaleChanged: (locale) async {
      selections.add(locale?.languageCode);
    }));
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('PASTO'), findsOneWidget);
    for (final (tooltip, choice, expected) in const [
      ('Lingua dell’app', 'Español', 'COMIDA'),
      ('Idioma de la aplicación', 'Français', 'REPAS'),
      ('Langue de l’application', 'English', 'MEAL'),
      ('App language', 'Italiano', 'PASTO'),
    ]) {
      await tester.tap(find.byTooltip(tooltip));
      await tester.pumpAndSettle();
      await tester.tap(find.text(choice));
      await tester.pumpAndSettle();
      expect(find.text(expected), findsOneWidget);
    }
    expect(selections, ['es', 'fr', 'en', 'it']);
  });
}
