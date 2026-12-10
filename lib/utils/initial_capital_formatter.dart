import 'package:flutter/services.dart';

/// Capitalizes the first letter if the field begins with one, ignoring spaces.
/// Notes starting with quantities, symbols or emoji keep their original text.
class InitialCapitalFormatter extends TextInputFormatter {
  const InitialCapitalFormatter();

  static final _leadingSpace = RegExp(r'^\s*');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (!newValue.composing.isCollapsed || newValue.text.isEmpty) return newValue;

    final start = _leadingSpace.firstMatch(newValue.text)!.end;
    if (start == newValue.text.length) return newValue;
    final initial = String.fromCharCode(newValue.text.substring(start).runes.first);
    final capital = initial.toUpperCase();
    if (initial == capital) return newValue;

    final end = start + initial.length;
    final delta = capital.length - initial.length;
    int move(int offset) => offset < end ? offset : offset + delta;
    return newValue.copyWith(
      text: newValue.text.replaceRange(start, end, capital),
      selection: newValue.selection.copyWith(
        baseOffset: move(newValue.selection.baseOffset),
        extentOffset: move(newValue.selection.extentOffset),
      ),
      composing: TextRange.empty,
    );
  }
}
