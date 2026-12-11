import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mi_ascolto/services/app_language_preferences.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('locale choice persists without altering draft/reminder preferences', () async {
    SharedPreferences.setMockInitialValues({
      'add_meal_draft_v2': 'Original note',
      'mindfulness_notifications_enabled': true,
      'mi_ascolto_app_language': 'de',
    });
    final prefs = await SharedPreferences.getInstance();
    final store = AppLanguagePreferences(prefs);
    expect(store.override, isNull);
    await store.save(const Locale('es'));
    await prefs.reload();
    expect(AppLanguagePreferences(prefs).override?.languageCode, 'es');
    await store.save(null);
    await prefs.reload();
    expect(AppLanguagePreferences(prefs).override, isNull);
    expect(prefs.getString('add_meal_draft_v2'), 'Original note');
    expect(prefs.getBool('mindfulness_notifications_enabled'), isTrue);
  });
}
