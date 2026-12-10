import 'package:flutter/material.dart';

import '../models/emotions.dart';
import '../models/labeled_emoji.dart';

TimeOfDay? diaryEditTime(String value) {
  final m = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch(value.trim());
  if (m == null) return null;
  final h = int.parse(m[1]!);
  final min = int.parse(m[2]!);
  if (h > 23 || min > 59) return null;
  return TimeOfDay(hour: h, minute: min);
}

DateTime dateWithDiaryTime(DateTime date, TimeOfDay time) =>
    DateTime(date.year, date.month, date.day, time.hour, time.minute);

String? diaryEditText(TextEditingController field, String? original) {
  if (field.text == (original ?? '')) return original;
  final text = field.text.trim();
  return text.isEmpty ? null : text;
}

String? diaryEditEmotion(String? displayedLabel, String? original) =>
    displayedLabel == emotionLabelForEdit(original)
    ? original
    : buildEmotionStorageValue(displayedLabel);

int diaryEditIntensity(
  String? label,
  double intensity,
  String? original,
  int oldIntensity,
) {
  if (label == emotionLabelForEdit(original) &&
      intensity == oldIntensity.clamp(0, 10))
    return oldIntensity;
  return label == null ? 0 : intensity.round();
}

String? diaryOptionLabel(String? stored, List<LabeledEmoji> options) {
  if (stored == null) return null;
  for (final item in options) {
    if (stored == item.label || stored.trim().endsWith(' ${item.label}'))
      return item.label;
  }
  return null;
}
