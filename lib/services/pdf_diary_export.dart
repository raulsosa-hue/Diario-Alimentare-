import 'package:intl/date_symbol_data_local.dart';
import '../app_locale.dart';
import 'dart:typed_data';
import 'dart:ui' show Color;

import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/exercise.dart';
import '../models/meal.dart';
import '../styles.dart';

// Colors — derived from DS constants in styles.dart

PdfColor _toPdf(Color c) => PdfColor.fromInt(c.toARGB32());

final _mealAccent = _toPdf(DS.diaryMealAccent);

final _exerciseAccent = _toPdf(DS.diaryExerciseAccent);

final _textPrimary = _toPdf(DS.textPrimary);
final _textDark = _toPdf(DS.textDark);
final _textNd = _toPdf(DS.textNd);

// Text styles (scaled down from DS for denser A4 layout)

// Mirrors DS.diaryCardHeaderText (16pt → 13pt)
final _headerStyle = pw.TextStyle(
  fontSize: 13,
  fontWeight: pw.FontWeight.bold,
  color: _textPrimary,
);

// Mirrors DS.diaryFieldLabel (14pt → 11pt)
final _labelStyle = pw.TextStyle(
  fontSize: 11,
  fontWeight: pw.FontWeight.bold,
  color: _textPrimary,
);

// Mirrors DS.diaryFieldValue (14pt → 11pt)
final _valueStyle = pw.TextStyle(fontSize: 11, color: _textDark);
final _ndStyle = pw.TextStyle(fontSize: 11, color: _textNd);

// Public API
pw.Font? _cachedRegular;
pw.Font? _cachedBold;
List<pw.Font>? _cachedFontFallback;

Future<({pw.Font regular, pw.Font bold, List<pw.Font> fallback})> _loadFonts() async {
  if (_cachedRegular != null && _cachedBold != null && _cachedFontFallback != null) {
    return (
      regular: _cachedRegular!,
      bold: _cachedBold!,
      fallback: _cachedFontFallback!,
    );
  }

  try {
    final regularData = await rootBundle.load(
      'assets/fonts/NotoSans-Regular.ttf',
    );
    final boldData = await rootBundle.load('assets/fonts/NotoSans-Bold.ttf');

    _cachedRegular = pw.Font.ttf(regularData);
    _cachedBold = pw.Font.ttf(boldData);

    final fallback = <pw.Font>[];

    try {
      final emojiData = await rootBundle.load(
        'assets/fonts/NotoEmoji-Regular.ttf',
      );
      fallback.add(pw.Font.ttf(emojiData));
    } catch (_) {
      // Il PDF viene comunque generato anche se il font emoji non è compatibile.
    }

    _cachedFontFallback = fallback;

    return (
      regular: _cachedRegular!,
      bold: _cachedBold!,
      fallback: _cachedFontFallback!,
    );
  } catch (_) {
    // Fallback utile soprattutto nei test o se i font asset hanno problemi.
    _cachedRegular = pw.Font.helvetica();
    _cachedBold = pw.Font.helveticaBold();
    _cachedFontFallback = <pw.Font>[];

    return (
      regular: _cachedRegular!,
      bold: _cachedBold!,
      fallback: _cachedFontFallback!,
    );
  }
}

Future<pw.MemoryImage?> _loadBrandMark() async {
  try {
    final asset = await rootBundle.load('assets/icons/app_icon_foreground.png');
    return pw.MemoryImage(
      asset.buffer.asUint8List(asset.offsetInBytes, asset.lengthInBytes),
    );
  } catch (_) {
    // The title remains readable if the optional image is unavailable.
    return null;
  }
}

pw.Widget _diaryPdfHeader({
  required pw.MemoryImage? mark,
  required String title,
  required DateTime monday,
  required AppLocale locale,
}) =>
    pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 17),
      padding: const pw.EdgeInsets.fromLTRB(14, 11, 14, 11),
      decoration: pw.BoxDecoration(
        color: const PdfColor.fromInt(0xFFEAF4EC),
        borderRadius: pw.BorderRadius.circular(7),
      ),
      child: pw.Row(
        children: [
          if (mark != null) ...[
            pw.Image(mark, width: 35, height: 35, dpi: 144),
            pw.SizedBox(width: 11),
          ],
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text('Mi Ascolto', style: _labelStyle),
                pw.SizedBox(height: 1),
                pw.Text(
                  title,
                  style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold, color: _textPrimary),
                ),
                pw.SizedBox(height: 3),
                pw.Text(_pdfWeekPeriod(monday, locale), style: _valueStyle),
              ],
            ),
          ),
        ],
      ),
    );

/// Generates a PDF for one week of diary entries, returning the raw bytes.
Future<Uint8List> generateWeeklyDiaryPdf({
  required DateTime monday,
  required List<Meal> meals,
  required List<Exercise> exercises,
  AppLocale locale = AppLocale.italian,
}) async {
  await initializeDateFormatting(locale.code);
  final fonts = await _loadFonts();

  final mark = await _loadBrandMark();

  final entries = <_FullEntry>[
    for (final meal in meals) _fullMeal(meal, locale),
    for (final exercise in exercises) _fullExercise(exercise, locale),
  ]..sort((a, b) => a.dateTime.compareTo(b.dateTime));

  final doc = pw.Document();
  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.fromLTRB(44, 37, 44, 38),
      theme: pw.ThemeData.withFont(
        base: fonts.regular,
        bold: fonts.bold,
        fontFallback: fonts.fallback,
      ),
      footer: (context) => pw.Align(
        alignment: pw.Alignment.centerRight,
        child: pw.Text(
          '${context.pageNumber} / ${context.pagesCount}',
          style: pw.TextStyle(fontSize: 10, color: _textNd),
        ),
      ),
      build: (_) => [
        _diaryPdfHeader(mark: mark, title: locale.text('Diario completo'), monday: monday, locale: locale),
        for (var i = 0; i < entries.length; i++)
          _fullEvent(entries[i], locale, showDay: i == 0 || !_sameDay(entries[i - 1].dateTime, entries[i].dateTime)),
        if (entries.isEmpty) pw.Text(locale.text('Nessun evento in questa settimana.'), style: _valueStyle),
      ],
    ),
  );

  return doc.save();
}

/// The reduced export accepts only the projected fields, not diary entries.
enum BriefPdfKind { food, activity }

typedef BriefPdfEntry = ({
  DateTime dateTime,
  BriefPdfKind kind,
  String description,
  String? mealType,
  int? minutes,
});

final _decorativeGlyphs = RegExp(
  r'[\u{1F000}-\u{1FAFF}\u{2600}-\u{27BF}\u200D\uFE0E\uFE0F]',
  unicode: true,
);

String briefActivityName(String raw) => raw.replaceAll(_decorativeGlyphs, '').replaceAll(RegExp(r'\s+'), ' ').trim();

const _briefMonths = [
  'gennaio',
  'febbraio',
  'marzo',
  'aprile',
  'maggio',
  'giugno',
  'luglio',
  'agosto',
  'settembre',
  'ottobre',
  'novembre',
  'dicembre',
];
const _briefWeekdays = [
  'Lunedì',
  'Martedì',
  'Mercoledì',
  'Giovedì',
  'Venerdì',
  'Sabato',
  'Domenica',
];

String _pdfDay(DateTime day, AppLocale locale) =>
    locale.code != 'it' ? locale.date(day) : '${_briefWeekdays[day.weekday - 1]} ${day.day} ${_briefMonths[day.month - 1]}';

String _pdfWeekPeriod(DateTime monday, AppLocale locale) {
  final sunday = DateTime(monday.year, monday.month, monday.day + 6);
  if (locale.code != 'it') {
    final start = locale.date(monday, skeleton: monday.year != sunday.year ? 'yMMMd' : 'MMMd');
    final end = locale.date(sunday, skeleton: 'yMMMd');
    return '$start – $end';
  }
  String short(DateTime d) => '${d.day} ${_briefMonths[d.month - 1]}';
  if (monday.year != sunday.year) {
    return '${short(monday)} ${monday.year} – ${short(sunday)} ${sunday.year}';
  }
  if (monday.month != sunday.month) {
    return '${short(monday)} – ${short(sunday)} ${sunday.year}';
  }
  return '${monday.day}–${short(sunday)} ${sunday.year}';
}

// Table rows can flow between pages, but a single row cannot split.
// Keep ordinary notes together and split very long ones without losing text.
Iterable<String> _briefFragments(String text) sync* {
  final runes = text.runes.toList();
  var start = 0;
  while (start < runes.length) {
    var end = start;
    var lines = 0;
    var lastLine = start;
    var lastSpace = start;
    while (end < runes.length && end - start < 240 && lines < 5) {
      final rune = runes[end++];
      if (rune == 10) {
        lines++;
        lastLine = end;
      }
      if (rune == 32 || rune == 10 || rune == 9) lastSpace = end;
    }
    if (end < runes.length) {
      if (lastLine - start >= 80 || lines == 5) {
        end = lastLine;
      } else if (lastSpace - start >= 80) {
        end = lastSpace;
      }
    }
    yield String.fromCharCodes(runes, start, end);
    start = end;
  }
}

pw.Table _briefDayTable(DateTime day, List<BriefPdfEntry> entries, AppLocale locale) {
  const subtleRule = pw.BorderSide(color: PdfColor.fromInt(0xFFDCE5DE), width: .55);
  const dayTint = PdfColor.fromInt(0xFFF0F5F1);
  final rows = [
    for (final entry in entries) ..._briefEntryContents(entry, locale),
  ];
  return pw.Table(
    columnWidths: const {0: pw.FlexColumnWidth()},
    border: pw.TableBorder.symmetric(outside: subtleRule, inside: subtleRule),
    children: [
      // A table row is indivisible: keep the heading with the first entry.
      pw.TableRow(children: [
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            pw.Container(
              padding: const pw.EdgeInsets.fromLTRB(13, 9, 13, 9),
              decoration: const pw.BoxDecoration(
                color: dayTint,
                border: pw.Border(bottom: subtleRule),
              ),
              child: pw.Text(_pdfDay(day, locale), style: _headerStyle),
            ),
            rows.first,
          ],
        ),
      ]),
      for (final row in rows.skip(1)) pw.TableRow(children: [row]),
    ],
  );
}

Iterable<pw.Widget> _briefEntryContents(BriefPdfEntry entry, AppLocale locale) sync* {
  final isFood = entry.kind == BriefPdfKind.food;
  final tone = isFood ? _mealAccent : _exerciseAccent;
  var first = true;
  for (final fragment in _briefFragments(entry.description)) {
    yield pw.Padding(
      padding:
          first ? const pw.EdgeInsets.symmetric(horizontal: 13, vertical: 7) : const pw.EdgeInsets.symmetric(horizontal: 13, vertical: 2),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(
            width: locale.code == 'it' ? 76 : 112,
            child: first
                ? pw.Align(
                    alignment: pw.Alignment.topLeft,
                    child: pw.Container(
                      padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: pw.BoxDecoration(color: tone, borderRadius: pw.BorderRadius.circular(4)),
                      child: pw.Text(isFood ? locale.text(entry.mealType ?? 'Alimenti') : locale.text('Attività'), style: _labelStyle),
                    ),
                  )
                : null,
          ),
          pw.Expanded(
            child: pw.Padding(
              padding: pw.EdgeInsets.only(top: first ? 3 : 0),
              child: pw.Text(fragment, style: _valueStyle),
            ),
          ),
          if (first && !isFood && entry.minutes != null) ...[
            pw.SizedBox(width: 10),
            pw.Container(
              padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: pw.BoxDecoration(color: tone, borderRadius: pw.BorderRadius.circular(4)),
              child: pw.Text('${entry.minutes} min', style: _labelStyle),
            ),
          ],
        ],
      ),
    );
    first = false;
  }
}

Future<Uint8List> generateWeeklyBriefPdf({
  required DateTime monday,
  required List<BriefPdfEntry> entries,
  AppLocale locale = AppLocale.italian,
}) async {
  await initializeDateFormatting(locale.code);
  final fonts = await _loadFonts();
  final mark = await _loadBrandMark();
  final notes = entries.where((entry) => entry.description.trim().isNotEmpty).toList()..sort((a, b) => a.dateTime.compareTo(b.dateTime));
  final byDay = <DateTime, List<BriefPdfEntry>>{};
  for (final entry in notes) {
    final dt = entry.dateTime;
    final day = DateTime(dt.year, dt.month, dt.day);
    (byDay[day] ??= []).add(entry);
  }

  final doc = pw.Document();
  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.fromLTRB(44, 37, 44, 38),
      theme: pw.ThemeData.withFont(
        base: fonts.regular,
        bold: fonts.bold,
        fontFallback: fonts.fallback,
      ),
      footer: (context) => pw.Padding(
        padding: const pw.EdgeInsets.only(top: 8),
        child: pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.Text('${context.pageNumber} / ${context.pagesCount}', style: _ndStyle),
        ),
      ),
      build: (_) => [
        _diaryPdfHeader(mark: mark, title: locale.text('Alimenti e attività'), monday: monday, locale: locale),
        if (notes.isEmpty) pw.Text(locale.text('Nessun alimento o attività annotati.')),
        for (final day in byDay.entries) ...[
          _briefDayTable(day.key, day.value, locale),
          pw.SizedBox(height: 12),
        ],
      ],
    ),
  );
  return doc.save();
}

// Presentation of saved entries in the complete PDF only.
typedef _FullField = ({String label, String? value});
typedef _FullEntry = ({
  DateTime dateTime,
  String title,
  String meta,
  PdfColor tone,
  List<_FullField> fields,
  List<_FullField> before,
  List<_FullField> after,
});
typedef _FullLine = ({String? section, String? label, String value});

_FullField _field(String label, String? value) => (label: label, value: value);

String? _present(String? value) => value == null || value.trim().isEmpty ? null : value;

String _clock(DateTime dt) => '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';

bool _sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

_FullField _emotion(String? emotion, int intensity, AppLocale locale) {
  final name = _present(locale.choice(emotion, kind: AppChoice.emotion));
  if (name == null) {
    return _field(locale.text('Intensità emotiva'), intensity > 0 ? '$intensity/10' : null);
  }
  return _field(locale.text('Emozione'), intensity > 0 ? '$name · $intensity/10' : name);
}

_FullEntry _fullMeal(Meal meal, AppLocale locale) {
  final clock = _clock(meal.dateTime);
  final start = _present(meal.startTime);
  final end = _present(meal.endTime);
  final time = start == null ? (end == null ? clock : '$clock · ${locale.text('Fine')}: $end') : (end == null ? start : '$start – $end');
  return (
    dateTime: meal.dateTime,
    title: locale.text(_present(meal.mealType) ?? 'Pasto'),
    meta: time,
    tone: _mealAccent,
    fields: [
      if (start != null && start != clock) _field(locale.text('Voce delle'), clock),
      _field(locale.text('Cosa mangiato'), meal.whatEaten),
      _field(locale.text('Dove'), meal.location),
      _field(locale.text('Con chi'), meal.withWhom),
    ],
    before: [
      _emotion(meal.emotionBefore, meal.emotionalIntensityBefore, locale),
      _field(locale.text('Sensazioni'), meal.bodySensationsBefore),
      _field(locale.text('Pensiero'), meal.thoughtBefore),
    ],
    after: [
      _emotion(meal.emotionAfter, meal.emotionalIntensityAfter, locale),
      _field(locale.text('Sensazioni'), meal.bodySensationsAfter),
      _field(locale.text('Pensiero'), meal.thoughtAfter),
    ],
  );
}

_FullEntry _fullExercise(Exercise exercise, AppLocale locale) => (
      dateTime: exercise.dateTime,
      title: _present(locale.choice(exercise.exerciseType, kind: AppChoice.exercise, keepDecoration: false)) ?? locale.text('Attività'),
      meta: exercise.durationMinutes > 0 ? '${_clock(exercise.dateTime)} · ${exercise.durationMinutes} min' : _clock(exercise.dateTime),
      tone: _exerciseAccent,
      fields: [],
      before: [
        _field(locale.text('Perché'), locale.choice(exercise.intention, kind: AppChoice.intention, keepDecoration: false)),
        _emotion(exercise.emotionBefore, exercise.emotionalIntensityBefore, locale),
        _field(locale.text('Pensiero'), exercise.thoughtBefore),
      ],
      after: [
        _field(locale.text('Esito'), locale.choice(exercise.outcome, kind: AppChoice.outcome, keepDecoration: false)),
        _emotion(exercise.emotionAfter, exercise.emotionalIntensityAfter, locale),
        _field(locale.text('Sensazioni'), exercise.bodySensationsAfter),
        _field(locale.text('Pensiero'), exercise.thoughtAfter),
      ],
    );

// Keep original line breaks near page boundaries whenever possible.
Iterable<String> _fullFragments(String value) sync* {
  final chars = value.runes.toList();
  var start = 0;
  while (start < chars.length) {
    var end = start;
    var lines = 0;
    var lastLine = start;
    var lastSpace = start;
    while (end < chars.length && end - start < 270 && lines < 4) {
      final char = chars[end++];
      if (char == 10) {
        lines++;
        lastLine = end;
      }
      if (char == 10 || char == 32 || char == 9) lastSpace = end;
    }
    if (end < chars.length) {
      if (lastLine - start >= 80 || lines == 4) {
        end = lastLine;
      } else if (lastSpace - start >= 80) {
        end = lastSpace;
      }
    }
    yield String.fromCharCodes(chars, start, end);
    start = end;
  }
}

// Bound the height of each row so long notes continue on the next page.
Iterable<_FullLine> _fullLines(List<_FullField> fields, {String? section}) sync* {
  for (final field in fields) {
    final value = _present(field.value);
    if (value == null) continue;
    String? label = field.label;
    for (final fragment in _fullFragments(value)) {
      yield (section: section, label: label, value: fragment);
      section = null;
      label = null;
    }
  }
}

pw.Widget _fullLine(_FullLine line) => pw.Padding(
      padding: pw.EdgeInsets.fromLTRB(13, line.label == null ? 0 : 2, 13, line.label == null ? 0 : 2),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          if (line.section != null) ...[
            pw.SizedBox(height: 4),
            pw.Text(line.section!, style: _headerStyle),
            pw.SizedBox(height: 3),
          ],
          pw.RichText(
            text: pw.TextSpan(children: [
              if (line.label != null) pw.TextSpan(text: '${line.label}: ', style: _labelStyle),
              pw.TextSpan(text: line.value, style: _valueStyle),
            ]),
          ),
        ],
      ),
    );

pw.Table _fullEvent(_FullEntry entry, AppLocale locale, {required bool showDay}) {
  final lines = [
    ..._fullLines(entry.fields),
    ..._fullLines(entry.before, section: locale.text('Prima')),
    ..._fullLines(entry.after, section: locale.text('Dopo')),
  ];
  final day = entry.dateTime;
  final titleParts = _fullFragments(entry.title).toList();
  return pw.Table(
    columnWidths: const {0: pw.FlexColumnWidth()},
    children: [
      pw.TableRow(children: [
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            if (showDay)
              pw.Padding(
                padding: const pw.EdgeInsets.fromLTRB(0, 10, 0, 8),
                child: pw.Text(
                  _pdfDay(day, locale),
                  style: _headerStyle,
                ),
              )
            else
              pw.SizedBox(height: 9),
            pw.Container(
              padding: const pw.EdgeInsets.fromLTRB(13, 7, 13, 7),
              color: entry.tone,
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(titleParts.first, style: _headerStyle),
                  pw.SizedBox(height: 2),
                  pw.Text(entry.meta, style: _valueStyle),
                ],
              ),
            ),
            if (titleParts.length == 1 && lines.isNotEmpty) _fullLine(lines.first),
          ],
        ),
      ]),
      for (final part in titleParts.skip(1))
        pw.TableRow(children: [
          pw.Padding(
            padding: const pw.EdgeInsets.symmetric(horizontal: 13, vertical: 3),
            child: pw.Text(part, style: _headerStyle),
          ),
        ]),
      for (final line in lines.skip(titleParts.length == 1 ? 1 : 0)) pw.TableRow(children: [_fullLine(line)]),
    ],
  );
}
