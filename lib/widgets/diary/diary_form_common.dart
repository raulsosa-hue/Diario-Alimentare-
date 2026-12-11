import 'package:mi_ascolto/app_locale.dart';
import 'package:flutter/material.dart';
import '../../utils/initial_capital_formatter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../utils/diary_formatters.dart';
import '../../utils/layout_text.dart';
import '../app_icon_mark.dart';
import '../common_buttons.dart';
import '../emotion_picker.dart';
import 'diary_destructive_action.dart';

export 'entry_thought_icon.dart';

class EntryFormColors {
  static const Color pageBg = Color(0xFFFCFAF5);

  static const Color textDark = Color(0xFF22312B);
  static const Color textMuted = Color(0xFF505A54);

  static const Color orange = Color(0xFFF28A2E);
  static const Color orangeSoft = Color(0xFFFFF2E5);
  static const Color orangePanel = Color(0xFFF8D4B2);

  static const Color green = Color(0xFF5B9E4D);
  static const Color greenSoft = Color(0xFFF1F8EF);
  static const Color greenPanel = Color(0xFFDDEED7);

  static const Color blue = Color(0xFF5B9BD5);
  static const Color blueSoft = Color(0xFFF0F7FF);
  static const Color bluePanel = Color(0xFFD6E8F8);

  static const Color border = Color(0xFFF0E2C3);

  static Color onAccent(Color background) {
    final luminance = background.computeLuminance();
    if (1.05 / (luminance + 0.05) >= 4.5) return Colors.white;
    final darkContrast = (luminance + 0.05) / (textDark.computeLuminance() + 0.05);
    return darkContrast >= 4.5 ? textDark : Colors.black;
  }

  static Color accent(int step) {
    if (step == 0) return orange;
    if (step == 1) return green;
    return blue;
  }

  static Color soft(int step) {
    if (step == 0) return orangeSoft;
    if (step == 1) return greenSoft;
    return blueSoft;
  }

  static Color panel(int step) {
    if (step == 0) return orangePanel;
    if (step == 1) return greenPanel;
    return bluePanel;
  }
}

class EntryDraftTools {
  const EntryDraftTools._();

  static Future<void> discard(BuildContext context, String draftKey) async {
    final confirm = await confirmDiaryDestructiveAction(
      context,
      title: context.tr('Scartare questa bozza?'),
      message: context.tr(
        'I dati di questa registrazione andranno persi. Il Diario non cambia.',
      ),
      actionLabel: context.tr('Scarta bozza'),
    );
    if (!confirm || !context.mounted) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      if (!context.mounted || ModalRoute.of(context)?.isCurrent != true) return;
      if (prefs.containsKey(draftKey) && !await prefs.remove(draftKey)) {
        throw StateError('Bozza non rimossa');
      }
      if (context.mounted && ModalRoute.of(context)?.isCurrent == true) {
        Navigator.of(context).pop();
      }
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr('Impossibile scartare la bozza.'))),
      );
    }
  }

  static String? readString(Map<String, dynamic> data, String key) {
    final value = data[key];
    return value is String && value.trim().isNotEmpty ? value : null;
  }

  static int readInt(
    Map<String, dynamic> data,
    String key, {
    required int fallback,
    required int min,
    required int max,
  }) {
    final value = data[key];
    final intValue = value is num ? value.toInt() : fallback;

    if (intValue < min) return min;
    if (intValue > max) return max;
    return intValue;
  }

  static double readDouble(
    Map<String, dynamic> data,
    String key, {
    required double fallback,
    required double min,
    required double max,
  }) {
    final value = data[key];
    final doubleValue = value is num ? value.toDouble() : fallback;

    if (doubleValue < min) return min;
    if (doubleValue > max) return max;
    return doubleValue;
  }

  static int? timeToMinutes(TimeOfDay? time) {
    if (time == null) return null;
    return time.hour * 60 + time.minute;
  }

  static TimeOfDay? minutesToTime(dynamic value) {
    if (value is! num) return null;

    final minutes = value.toInt();

    if (minutes < 0 || minutes >= 24 * 60) return null;

    return TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60);
  }
}

class EntryDateTimePicker {
  const EntryDateTimePicker._();

  static Future<DateTime?> pick({
    required BuildContext context,
    required DateTime currentDateTime,
    required String sheetTitle,
    required Color accentColor,
    required Color softColor,
    required Color textDark,
    required Color textMuted,
  }) async {
    final date = await _pickDateInSheet(
      context: context,
      currentDateTime: currentDateTime,
      sheetTitle: sheetTitle,
      accentColor: accentColor,
      softColor: softColor,
      textDark: textDark,
      textMuted: textMuted,
    );

    if (date == null) return null;
    if (!context.mounted) return null;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(currentDateTime),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: accentColor,
              onPrimary: Colors.white,
              surface: const Color(0xFFFFFCF7),
              onSurface: Colors.black87,
            ),
            timePickerTheme: TimePickerThemeData(
              backgroundColor: const Color(0xFFFFFCF7),
              hourMinuteColor: softColor,
              hourMinuteTextColor: textDark,
              dialHandColor: accentColor,
              dialBackgroundColor: softColor,
              entryModeIconColor: accentColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28),
              ),
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: accentColor,
                textStyle: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if (time == null) return null;

    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }

  static Future<DateTime?> _pickDateInSheet({
    required BuildContext context,
    required DateTime currentDateTime,
    required String sheetTitle,
    required Color accentColor,
    required Color softColor,
    required Color textDark,
    required Color textMuted,
  }) async {
    DateTime tempDate = currentDateTime;

    return showModalBottomSheet<DateTime>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return SafeArea(
              top: false,
              child: Container(
                margin: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                padding: const EdgeInsets.fromLTRB(18, 10, 18, 16),
                decoration: const BoxDecoration(
                  color: Color(0xFFFFFCF7),
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(32),
                    bottom: Radius.circular(32),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 42,
                      height: 5,
                      margin: const EdgeInsets.only(bottom: 18),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                    Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: softColor,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(
                            Icons.calendar_month_rounded,
                            color: accentColor,
                            size: 25,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            sheetTitle,
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: textDark,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: Icon(
                            Icons.close_rounded,
                            color: Colors.black.withValues(alpha: 0.55),
                            size: 28,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: softColor,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: accentColor.withValues(alpha: 0.14),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.event_available_rounded,
                            color: accentColor,
                            size: 22,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              formatPrettyDate(
                                tempDate,
                                locale: AppLocale.of(context),
                              ),
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w900,
                                color: textDark,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Theme(
                      data: Theme.of(context).copyWith(
                        colorScheme: ColorScheme.light(
                          primary: accentColor,
                          onPrimary: Colors.white,
                          surface: const Color(0xFFFFFCF7),
                          onSurface: textDark,
                        ),
                        datePickerTheme: DatePickerThemeData(
                          backgroundColor: const Color(0xFFFFFCF7),
                          surfaceTintColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(28),
                          ),
                          dayStyle: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                          weekdayStyle: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                            color: textMuted.withValues(alpha: 0.85),
                          ),
                          yearStyle: const TextStyle(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      child: CalendarDatePicker(
                        initialDate: tempDate,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2100),
                        onDateChanged: (date) {
                          setModalState(() => tempDate = date);
                        },
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 52,
                            child: OutlinedButton(
                              onPressed: () => Navigator.of(context).pop(),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: textDark,
                                backgroundColor: Colors.white,
                                side: BorderSide(
                                  color: Colors.black.withValues(alpha: 0.10),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                textStyle: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              child: Text(context.tr('Annulla')),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: SizedBox(
                            height: 52,
                            child: ElevatedButton(
                              onPressed: () {
                                Navigator.of(context).pop(tempDate);
                              },
                              style: ElevatedButton.styleFrom(
                                elevation: 0,
                                backgroundColor: accentColor,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                textStyle: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              child: Text(context.tr('Continua')),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class EntryEmotionSheet {
  const EntryEmotionSheet._();

  static Future<void> show({
    required BuildContext context,
    required String title,
    required String? selected,
    required Color accentColor,
    required Color softColor,
    required Color textDark,
    required Color textMuted,
    required ValueChanged<String?> onChanged,
  }) async {
    String subtitleForTitle(String title) {
      final lower = title.toLowerCase();

      if (lower.contains('prima')) {
        return context.tr('Se ti va, scegli l’emozione che senti più vicina.');
      }

      if (lower.contains('dopo')) {
        return context.tr('Se ti va, scegli l’emozione che senti ora.');
      }

      return context.tr('Se ti va, scegli l’emozione che senti adesso.');
    }

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.42),
      builder: (sheetContext) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.72,
          minChildSize: 0.45,
          maxChildSize: 0.92,
          builder: (context, scrollController) {
            final largeText = MediaQuery.textScalerOf(context).scale(22) > 30;
            return SafeArea(
              top: false,
              child: Container(
                decoration: const BoxDecoration(
                  color: Color(0xFFFFFCF7),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
                ),
                child: Column(
                  children: [
                    const SizedBox(height: 10),
                    Container(
                      width: 42,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 18, 12, 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (!largeText)
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: softColor,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Icon(
                                Icons.mood_rounded,
                                color: accentColor,
                                size: 26,
                              ),
                            ),
                          if (!largeText) const SizedBox(width: 12),
                          if (largeText)
                            const Spacer()
                          else
                            Expanded(
                              child: Text(
                                context.tr(title),
                                style: TextStyle(
                                  fontSize: 22,
                                  height: 1.12,
                                  fontWeight: FontWeight.w900,
                                  color: textDark,
                                ),
                              ),
                            ),
                          IconButton(
                            tooltip: context.tr('Chiudi'),
                            onPressed: () => Navigator.of(sheetContext).pop(),
                            icon: Icon(
                              Icons.close_rounded,
                              color: Colors.black.withValues(alpha: 0.55),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: EmotionPicker(
                        selected: selected,
                        selectedColor: accentColor.withValues(alpha: 0.16),
                        accentColor: accentColor,
                        softColor: softColor,
                        scrollController: scrollController,
                        sheetHeading: largeText ? context.tr(title) : null,
                        sheetSubtitle: subtitleForTitle(title),
                        onChanged: (value) {
                          onChanged(value);
                          Navigator.of(sheetContext).pop();
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class EntryFormHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final Color accentColor;
  final double titleFontSize;
  final FontWeight titleFontWeight;

  const EntryFormHeader({
    super.key,
    required this.title,
    required this.subtitle,
    required this.accentColor,
    this.titleFontSize = 27,
    this.titleFontWeight = FontWeight.w900,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 48,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(
                    Icons.arrow_back_rounded,
                    size: 26,
                    color: Colors.black,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 48),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Mi Ascolto',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w600,
                          fontStyle: FontStyle.italic,
                          color: AppIconMark.brandGreen,
                          letterSpacing: 0.2,
                        ),
                      ),
                      const SizedBox(width: 2),
                      AppIconMark(size: 40, color: AppIconMark.brandGreen),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: titleFontSize,
            height: 1.1,
            fontWeight: titleFontWeight,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 7),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 15,
            height: 1.25,
            fontWeight: FontWeight.w500,
            color: EntryFormColors.textMuted,
          ),
        ),
      ],
    );
  }
}

class EntryStepData {
  final String label;
  final IconData icon;

  const EntryStepData({required this.label, required this.icon});
}

class EntryFormStepper extends StatelessWidget {
  final int currentStep;
  final Color accentColor;
  final Color textMuted;
  final List<EntryStepData> steps;
  final ValueChanged<int> onStepTap;

  const EntryFormStepper({
    super.key,
    required this.currentStep,
    required this.accentColor,
    required this.textMuted,
    required this.steps,
    required this.onStepTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 22, 18, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (int i = 0; i < steps.length; i++) ...[
            Expanded(
              flex: 7,
              child: _stepItem(
                index: i,
                label: steps[i].label,
                icon: steps[i].icon,
              ),
            ),
            if (i < steps.length - 1) _stepLine(i),
          ],
        ],
      ),
    );
  }

  Widget _stepLine(int beforeStep) {
    final active = currentStep > beforeStep;

    return Expanded(
      flex: 2,
      child: Container(
        height: 2,
        margin: const EdgeInsets.only(top: 18),
        decoration: BoxDecoration(
          color: active ? accentColor.withValues(alpha: 0.55) : Colors.black.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(99),
        ),
      ),
    );
  }

  Widget _stepItem({
    required int index,
    required String label,
    required IconData icon,
  }) {
    final active = currentStep == index;
    final done = currentStep > index;

    final color = active || done ? accentColor : textMuted;

    return Semantics(
      button: true,
      selected: active,
      child: GestureDetector(
        onTap: () => onStepTap(index),
        behavior: HitTestBehavior.opaque,
        child: Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: active ? accentColor : const Color(0xFFF0ECE3),
                boxShadow: active
                    ? [
                        BoxShadow(
                          color: accentColor.withValues(alpha: 0.24),
                          blurRadius: 14,
                          offset: const Offset(0, 6),
                        ),
                      ]
                    : null,
              ),
              child: Center(
                child: done
                    ? const Icon(
                        Icons.check_rounded,
                        color: EntryFormColors.textDark,
                        size: 21,
                      )
                    : active
                        ? Icon(
                            icon,
                            color: EntryFormColors.onAccent(accentColor),
                            size: 21,
                          )
                        : Icon(icon, color: color, size: 21),
              ),
            ),
            const SizedBox(height: 7),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                fontWeight: active ? FontWeight.w800 : FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class EntrySetupCard extends StatelessWidget {
  final DateTime dateTime;
  final Color accentColor;
  final Color softColor;
  final Color textDark;
  final VoidCallback onDateTap;
  final List<Widget> children;

  const EntrySetupCard({
    super.key,
    required this.dateTime,
    required this.accentColor,
    required this.softColor,
    required this.textDark,
    required this.onDateTap,
    this.children = const [],
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.055),
              blurRadius: 22,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          children: [
            InkWell(
              onTap: onDateTap,
              borderRadius: BorderRadius.circular(24),
              child: LayoutBuilder(
                builder: (context, bounds) {
                  final dateLabel = formatDateTime(
                    dateTime,
                    locale: AppLocale.of(context),
                  );
                  final changeLabel = context.tr('Cambia');
                  final dateStyle = TextStyle(
                    fontSize: 18,
                    height: 1.15,
                    fontWeight: FontWeight.w800,
                    color: textDark,
                  );
                  final changeStyle = TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: accentColor,
                  );
                  double widthOf(String text, TextStyle style) {
                    final painter = TextPainter(
                      text: TextSpan(text: text, style: style),
                      textDirection: Directionality.of(context),
                      textScaler: MediaQuery.textScalerOf(context),
                    )..layout();
                    final width = painter.width;
                    painter.dispose();
                    return width;
                  }

                  final dateWidth = widthOf(dateLabel, dateStyle);
                  final changeWidth = widthOf(changeLabel, changeStyle) + 40;
                  final date = Text(
                    dateLabel,
                    style: dateStyle,
                    softWrap: true,
                  );
                  final calendar = Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: softColor,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Icon(
                      Icons.calendar_month_rounded,
                      color: accentColor,
                      size: 25,
                    ),
                  );
                  final change = Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 13,
                    ),
                    decoration: BoxDecoration(
                      color: softColor,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Text(
                      changeLabel,
                      style: changeStyle,
                      textAlign: TextAlign.center,
                      softWrap: true,
                    ),
                  );
                  final minDate = dateLabel.split(' ').map((word) => widthOf(word, dateStyle)).fold<double>(0, (a, b) => a > b ? a : b);
                  if (bounds.maxWidth >= 86 + minDate + changeWidth) {
                    return Row(
                      children: [
                        calendar,
                        const SizedBox(width: 18),
                        Expanded(child: date),
                        const SizedBox(width: 8),
                        change,
                      ],
                    );
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (bounds.maxWidth >= 68 + dateWidth)
                        Row(
                          children: [
                            calendar,
                            const SizedBox(width: 12),
                            Expanded(child: date),
                          ],
                        )
                      else
                        date,
                      const SizedBox(height: 8),
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: change,
                      ),
                    ],
                  );
                },
              ),
            ),
            ...children,
          ],
        ),
      ),
    );
  }
}

class EntryCardDivider extends StatelessWidget {
  const EntryCardDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 18),
        Container(height: 1, color: Colors.black.withValues(alpha: 0.05)),
        const SizedBox(height: 18),
      ],
    );
  }
}

class EntrySuggestionCard extends StatelessWidget {
  final String suggestion;
  final Color accentColor;
  final Color softColor;
  final Color textDark;
  final Color textMuted;
  final Color? borderColor;

  const EntrySuggestionCard({
    super.key,
    required this.suggestion,
    required this.accentColor,
    required this.softColor,
    required this.textDark,
    required this.textMuted,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: softColor,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: borderColor ?? accentColor.withValues(alpha: 0.16),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.13),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.lightbulb_outline_rounded,
              color: accentColor,
              size: 23,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr('Suggerimento'),
                  style: TextStyle(
                    fontSize: 15,
                    height: 1.15,
                    fontWeight: FontWeight.w800,
                    color: textDark,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  context.tr(suggestion),
                  style: TextStyle(
                    fontSize: 15,
                    height: 1.35,
                    fontWeight: FontWeight.w500,
                    color: textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class EntryGuidedPanel extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accentColor;
  final Color softColor;
  final Color panelColor;
  final Color textDark;
  final Color textMuted;
  final Widget child;
  final bool compact;
  final bool showWritingHint;

  const EntryGuidedPanel({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    required this.softColor,
    required this.panelColor,
    required this.textDark,
    required this.textMuted,
    required this.child,
    this.compact = false,
    this.showWritingHint = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: softColor,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: Colors.white, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: accentColor.withValues(alpha: 0.08),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(
              horizontal: 18,
              vertical: compact ? 12 : 18,
            ),
            decoration: BoxDecoration(
              color: panelColor,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(26),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: compact ? 38 : 62,
                  height: compact ? 38 : 62,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.42),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: textDark, size: compact ? 21 : 25),
                ),
                SizedBox(width: compact ? 12 : 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 22,
                          height: 1.12,
                          fontWeight: FontWeight.w700,
                          color: textDark,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 15,
                          height: 1.25,
                          fontWeight: FontWeight.w600,
                          color: textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.all(compact ? 14 : 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (showWritingHint) ...[
                  Text(
                    context.tr(
                      'Scrivi solo quello che ti va. Puoi lasciare il resto vuoto.',
                    ),
                    style: TextStyle(
                      color: textMuted,
                      height: 1.35,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                child,
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class EntrySmallLabel extends StatelessWidget {
  final String text;

  EntrySmallLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.w600,
        color: EntryFormColors.textDark,
      ),
    );
  }
}

class EntrySoftTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData? icon;
  final Widget? prefixIcon;
  final Color accentColor;

  const EntrySoftTextField({
    super.key,
    required this.controller,
    required this.hint,
    this.icon,
    this.prefixIcon,
    required this.accentColor,
  }) : assert((icon == null) != (prefixIcon == null));

  @override
  Widget build(BuildContext context) {
    return TextField(
      textCapitalization: TextCapitalization.sentences,
      inputFormatters: const [InitialCapitalFormatter()],
      controller: controller,
      minLines: 1,
      autocorrect: true,
      enableSuggestions: true,
      maxLines: 3,
      scrollPadding: const EdgeInsets.all(28),
      style: const TextStyle(
        fontSize: 15.5,
        fontWeight: FontWeight.w400,
        color: Colors.black87,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
          fontSize: 15.5,
          fontWeight: FontWeight.w400,
          color: EntryFormColors.textMuted,
        ),
        prefixIcon: prefixIcon == null
            ? Icon(icon, color: accentColor, size: 22)
            : Center(widthFactor: 1, heightFactor: 1, child: prefixIcon),
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.86),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 15,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(color: Colors.black.withValues(alpha: 0.10)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(color: Colors.black.withValues(alpha: 0.10)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(
            color: accentColor.withValues(alpha: 0.75),
            width: 1.4,
          ),
        ),
      ),
    );
  }
}

class EntrySelectorTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? value;
  final Color accentColor;
  final Color textDark;
  final VoidCallback onTap;

  const EntrySelectorTile({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    required this.accentColor,
    required this.textDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasValue = value != null && value!.trim().isNotEmpty;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        constraints: const BoxConstraints(minHeight: 58),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.86),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.black.withValues(alpha: 0.10)),
        ),
        child: Row(
          children: [
            Icon(icon, color: accentColor, size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                hasValue ? value! : title,
                softWrap: true,
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w800,
                  color: hasValue ? textDark : EntryFormColors.textMuted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class EntrySliderCard extends StatelessWidget {
  final String label;
  final double value;
  final Color accentColor;
  final Color textDark;
  final ValueChanged<double> onChanged;

  const EntrySliderCard({
    super.key,
    required this.label,
    required this.value,
    required this.accentColor,
    required this.textDark,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.70),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.black.withValues(alpha: 0.08)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '$label? (${context.tr('Facoltativo').toLowerCase()})',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: textDark,
                  ),
                ),
              ),
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    value == 0 ? '—' : value.round().toString(),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: textDark,
                    ),
                  ),
                ),
              ),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: accentColor,
              inactiveTrackColor: accentColor.withValues(alpha: 0.16),
              thumbColor: accentColor,
              overlayColor: accentColor.withValues(alpha: 0.12),
            ),
            child: Slider(
              value: value,
              min: 0,
              max: 10,
              divisions: 10,
              semanticFormatterCallback: (v) => v == 0 ? context.tr('Non indicata') : '${v.round()}/10',
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }
}

class EntryTimeBox extends StatelessWidget {
  final String title;
  final String value;
  final VoidCallback onTap;
  final bool hasError;

  const EntryTimeBox({
    super.key,
    required this.title,
    required this.value,
    required this.onTap,
    this.hasError = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: hasError ? const Color(0xFFFFE8E8) : Colors.white.withValues(alpha: 0.86),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: hasError ? Colors.red : Colors.black.withValues(alpha: 0.10),
            width: hasError ? 1.4 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: EntryFormColors.textDark,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w900,
                color: EntryFormColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class EntryBottomControls extends StatelessWidget {
  final double horizontalPadding;
  final Color pageBg;
  final Color accentColor;
  final Color softColor;
  final Color textDark;
  final bool isFirstStep;
  final bool isLastStep;
  final VoidCallback onBack;
  final VoidCallback onNext;
  final VoidCallback onSaveDraft;
  final VoidCallback onDiscardDraft;
  final Future<void> Function()? onCommitEdit;
  final bool isSaving;

  const EntryBottomControls({
    super.key,
    required this.horizontalPadding,
    required this.pageBg,
    required this.accentColor,
    required this.softColor,
    required this.textDark,
    required this.isFirstStep,
    required this.isLastStep,
    required this.onBack,
    required this.onNext,
    required this.onSaveDraft,
    required this.onDiscardDraft,
    this.onCommitEdit,
    this.isSaving = false,
  });

  @override
  Widget build(BuildContext context) {
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    return SafeArea(
      top: false,
      child: Container(
        color: pageBg.withValues(alpha: 0.96),
        padding: EdgeInsets.fromLTRB(
          horizontalPadding,
          10,
          horizontalPadding,
          12,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            LayoutBuilder(builder: (context, bounds) {
              final backLabel = isFirstStep ? context.tr(onCommitEdit == null ? 'Esci' : 'Annulla') : context.tr('Indietro');
              final nextLabel = isLastStep ? context.tr(onCommitEdit == null ? 'Salva' : 'Salva modifiche') : context.tr('Avanti');
              const backStyle = TextStyle(fontSize: 16, fontWeight: FontWeight.w800);
              const nextStyle = TextStyle(fontSize: 17, fontWeight: FontWeight.w900);
              final backWidth = naturalTextWidth(context, backLabel, backStyle) + 32;
              final nextWidth = naturalTextWidth(context, nextLabel, nextStyle) + 32;
              final fits = backWidth + nextWidth + 12 <= bounds.maxWidth;
              final icons = fits && backWidth + nextWidth + 72 <= bounds.maxWidth;
              final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(22));
              final back = OutlinedButton.icon(
                onPressed: onBack,
                icon: icons && !isFirstStep ? const Icon(Icons.arrow_back_ios_new_rounded, size: 18) : null,
                label: Text(backLabel, textAlign: TextAlign.center),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 52),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                  foregroundColor: textDark,
                  side: BorderSide(color: Colors.black.withValues(alpha: 0.10)),
                  backgroundColor: Colors.white.withValues(alpha: 0.72),
                  shape: shape,
                  textStyle: backStyle,
                ),
              );
              final next = ElevatedButton.icon(
                onPressed: isSaving ? null : onNext,
                icon: icons ? Icon(isLastStep ? Icons.save_rounded : Icons.arrow_forward_rounded, size: 18) : null,
                label: Text(nextLabel, textAlign: TextAlign.center),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(0, 52),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                  elevation: 0,
                  backgroundColor: accentColor,
                  foregroundColor: EntryFormColors.onAccent(accentColor),
                  shape: shape,
                  textStyle: nextStyle,
                ),
              );
              if (!fits)
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [back, const SizedBox(height: 4), next],
                );
              final free = bounds.maxWidth - 12;
              final backSlot = (free / 2).clamp(backWidth, free - nextWidth);
              return Row(children: [
                SizedBox(width: backSlot, child: back),
                const SizedBox(width: 12),
                Expanded(child: next),
              ]);
            }),
            if (!keyboardOpen && onCommitEdit != null && !isLastStep) ...[
              const SizedBox(height: 6),
              TextButton.icon(
                onPressed: isSaving ? null : onCommitEdit,
                icon: const Icon(Icons.save_outlined),
                label: Text(context.tr('Salva modifiche')),
                style: TextButton.styleFrom(foregroundColor: textDark),
              ),
            ],
            if (!keyboardOpen && onCommitEdit == null) ...[
              const SizedBox(height: 10),
              ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: 50,
                  minWidth: double.infinity,
                ),
                child: TextButton.icon(
                  onPressed: onSaveDraft,
                  icon: const Icon(Icons.save_outlined),
                  label: Text(context.tr('Salva e continua dopo')),
                  style: TextButton.styleFrom(
                    foregroundColor: accentColor,
                    backgroundColor: softColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(
                        color: accentColor.withValues(alpha: 0.10),
                      ),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
              if (isLastStep) ...[
                const SizedBox(height: 4),
                TextButton.icon(
                  onPressed: onDiscardDraft,
                  icon: const Icon(Icons.delete_outline_rounded, size: 21),
                  label: Text(context.tr('Scarta bozza')),
                  style: TextButton.styleFrom(
                    foregroundColor: diaryDestructiveColor,
                    textStyle: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
