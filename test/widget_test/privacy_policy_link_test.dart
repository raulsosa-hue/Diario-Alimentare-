import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mi_ascolto/pages/home_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Il link privacy è accessibile dalla Home e apre solo su richiesta', (tester) async {
    SharedPreferences.setMockInitialValues({});
    const channel = MethodChannel('it.raul.diarioAlimentare/privacy');
    final messenger = tester.binding.defaultBinaryMessenger;
    final calls = <String>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call.method);
      return true;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    await tester.pumpWidget(const MaterialApp(home: HomePage()));
    await tester.pumpAndSettle();
    expect(calls, isEmpty);
    final link = find.text('Informativa sulla privacy');
    await tester.ensureVisible(link);
    await tester.pumpAndSettle();
    await tester.tap(link);
    await tester.pumpAndSettle();
    expect(calls, ['openPrivacyPolicy']);
  }, variant: TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.android}));
}
