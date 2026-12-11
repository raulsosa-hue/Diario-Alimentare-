import 'package:flutter_test/flutter_test.dart';
import 'package:mi_ascolto/app_locale.dart';
import 'package:mi_ascolto/models/emotions.dart';

void main() {
  test('one selected emotion has one stable value across four labels', () {
    const expected = {'it': 'Rabbia', 'en': 'Anger', 'es': 'Ira', 'fr': 'Colère'};
    final stored = buildEmotionStorageValue('Rabbia');
    expect(stored, '😠 Rabbia');
    for (final entry in expected.entries) {
      final code = entry.key;
      final label = AppLocale(code).choice(stored, kind: AppChoice.emotion, keepDecoration: false);
      expect(label, code == 'it' ? 'Rabbia' : entry.value);
      expect(emotionLabelForEdit(stored), 'Rabbia');
      expect(AppLocale(code).choice('In questo momento sento rabbia', kind: AppChoice.emotion), 'In questo momento sento rabbia');
    }
  });
}
