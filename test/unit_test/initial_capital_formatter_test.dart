import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mi_ascolto/utils/initial_capital_formatter.dart';

void main() {
  const formatter = InitialCapitalFormatter();

  test('maiuscola iniziale, resto del testo e cursore invariati', () {
    const text = '  è stato bello. oggi riprovo.';
    const input = TextEditingValue(text: text, selection: TextSelection.collapsed(offset: 10));
    final result = formatter.formatEditUpdate(TextEditingValue.empty, input);
    expect(result.text, '  È stato bello. oggi riprovo.');
    expect(result.selection, input.selection);
  });

  test('non cambia le quantità iniziali, né interferisce con la tastiera', () {
    const number = TextEditingValue(text: '2 fette di pane');
    expect(formatter.formatEditUpdate(TextEditingValue.empty, number), number);
    const composing = TextEditingValue(text: 'e', composing: TextRange(start: 0, end: 1));
    expect(formatter.formatEditUpdate(TextEditingValue.empty, composing), composing);
  });
}
