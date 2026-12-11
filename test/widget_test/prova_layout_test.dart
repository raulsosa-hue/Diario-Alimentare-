import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:mi_ascolto/main.dart';
import 'package:mi_ascolto/widgets/diary/diary_form_common.dart';

void main() {
  testWidgets('small home keeps real logo central and controls in their own row', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(DiarioApp(initialLocale: const Locale('es'), onLocaleChanged: (_) async {}));
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    final brand = tester.getRect(find.byKey(const Key('home_brand')));
    final globe = tester.getRect(find.byTooltip('Idioma de la aplicación'));
    expect(brand.center.dx, closeTo(160, 1));
    expect(globe.bottom, lessThanOrEqualTo(brand.top));
    expect(tester.takeException(), isNull);
  });

  testWidgets('phase icons align even with long labels and larger text', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: Scaffold(body: MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(1.7)),
        child: EntryFormStepper(
          currentStep: 1, accentColor: Colors.green, textMuted: Colors.black87,
          onStepTap: (_) {},
          steps: const [
            EntryStepData(label: 'Avant', icon: Icons.face),
            EntryStepData(label: 'Activité physique', icon: Icons.directions_run),
            EntryStepData(label: 'Après', icon: Icons.favorite),
          ],
        ),
      )),
    ));
    final before = tester.getCenter(find.byIcon(Icons.check_rounded)).dy;
    expect(tester.getCenter(find.byIcon(Icons.directions_run)).dy, closeTo(before, 0.1));
    expect(tester.getCenter(find.byIcon(Icons.favorite)).dy, closeTo(before, 0.1));
    expect(tester.takeException(), isNull);
  });
}
