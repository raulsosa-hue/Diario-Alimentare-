import 'package:mi_ascolto/app_locale.dart';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/database_helper.dart';
import '../models/emotions.dart';
import '../models/emotion_reception.dart';
import '../widgets/diary/emotion_reception_question.dart';
import '../models/meal.dart';
import '../models/mindfulness_suggestions.dart';
import '../utils/diary_formatters.dart';
import '../utils/diary_edit_values.dart';
import '../widgets/common_buttons.dart';
import '../widgets/diary/diary_form_common.dart';

class AddMealPage extends StatefulWidget {
  const AddMealPage({super.key, this.editing, this.updateEntry});

  final Meal? editing;
  final Future<bool> Function(Meal)? updateEntry;

  @override
  State<AddMealPage> createState() => _AddMealPageState();
}

class _AddMealPageState extends State<AddMealPage> {
  static const String _draftKey = 'add_meal_draft_v1';

  DateTime _dateTime = DateTime.now();

  String _mealType = '';

  final TextEditingController _whereCtrl = TextEditingController();
  final TextEditingController _withWhoCtrl = TextEditingController();
  final TextEditingController _bodyBeforeCtrl = TextEditingController();
  double _intensityBefore = 0;
  String? _emotionsBefore;
  EmotionReception? _receptionBefore;
  final TextEditingController _thoughtBeforeCtrl = TextEditingController();

  late TimeOfDay? _startTime = TimeOfDay.fromDateTime(_dateTime);
  TimeOfDay? _endTime;
  final TextEditingController _whatEatCtrl = TextEditingController();

  final TextEditingController _bodyAfterCtrl = TextEditingController();
  double _intensityAfter = 0;
  String? _emotionsAfter;
  EmotionReception? _receptionAfter;
  final TextEditingController _thoughtAfterCtrl = TextEditingController();

  bool _saving = false;
  bool _mealTypeChosen = false;
  bool _startTimeEntered = false;
  int _currentStep = 0;

  late String _suggestionBeforeMeal;
  late String _suggestionAfterMeal;

  Color get _stepAccent => EntryFormColors.accent(_currentStep);
  Color get _stepSoft => EntryFormColors.soft(_currentStep);
  Color get _stepPanel => EntryFormColors.panel(_currentStep);

  IconData _mealIcon(String meal) {
    switch (meal.toLowerCase()) {
      case 'colazione':
        return Icons.free_breakfast_rounded;
      case 'spuntino':
        return Icons.bakery_dining_rounded;
      case 'pranzo':
        return Icons.lunch_dining_rounded;
      case 'merenda':
        return Icons.local_cafe_rounded;
      case 'cena':
        return Icons.dinner_dining_rounded;
      default:
        return Icons.restaurant_menu_rounded;
    }
  }

  @override
  void initState() {
    super.initState();

    _suggestionBeforeMeal = pickSuggestion(MindfulnessMoment.beforeMeal);
    _suggestionAfterMeal = pickSuggestion(MindfulnessMoment.afterMeal);

    final original = widget.editing;
    if (original == null) {
      _loadDraft();
    } else {
      _dateTime = original.dateTime;
      _mealType = original.mealType;
      _whereCtrl.text = original.location ?? '';
      _withWhoCtrl.text = original.withWhom ?? '';
      _bodyBeforeCtrl.text = original.bodySensationsBefore ?? '';
      _emotionsBefore = emotionLabelForEdit(original.emotionBefore);
      _receptionBefore = original.receptionBefore;
      _intensityBefore = original.emotionalIntensityBefore.clamp(0, 10).toDouble();
      _thoughtBeforeCtrl.text = original.thoughtBefore ?? '';
      _startTime = diaryEditTime(original.startTime);
      _endTime = diaryEditTime(original.endTime);
      _whatEatCtrl.text = original.whatEaten ?? '';
      _bodyAfterCtrl.text = original.bodySensationsAfter ?? '';
      _emotionsAfter = emotionLabelForEdit(original.emotionAfter);
      _receptionAfter = original.receptionAfter;
      _intensityAfter = original.emotionalIntensityAfter.clamp(0, 10).toDouble();
      _thoughtAfterCtrl.text = original.thoughtAfter ?? '';
    }
  }

  @override
  void dispose() {
    _whereCtrl.dispose();
    _withWhoCtrl.dispose();
    _bodyBeforeCtrl.dispose();
    _thoughtBeforeCtrl.dispose();
    _whatEatCtrl.dispose();
    _bodyAfterCtrl.dispose();
    _thoughtAfterCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadDraft() async {
    final prefs = await SharedPreferences.getInstance();
    final rawDraft = prefs.getString(_draftKey);

    if (rawDraft == null) return;

    try {
      final decoded = jsonDecode(rawDraft);

      if (decoded is! Map<String, dynamic>) return;
      if (!mounted) return;

      setState(() {
        final dateMillis = decoded['dateTimeMillis'];

        if (dateMillis is num) {
          _dateTime = DateTime.fromMillisecondsSinceEpoch(dateMillis.toInt());
        }

        final savedMealType = EntryDraftTools.readString(decoded, 'mealType');

        _mealTypeChosen = (decoded['mealTypeChosen'] as bool?) ?? (savedMealType != null && kMealTypes.contains(savedMealType));
        _startTimeEntered = (decoded['startTimeEntered'] as bool?) ??
            (decoded['timeEntered'] == true && decoded['endTimeMinutes'] is! num);
        if (_mealTypeChosen && savedMealType != null && kMealTypes.contains(savedMealType)) {
          _mealType = savedMealType;
        }

        _whereCtrl.text = EntryDraftTools.readString(decoded, 'where') ?? '';
        _withWhoCtrl.text = EntryDraftTools.readString(decoded, 'withWho') ?? '';
        _bodyBeforeCtrl.text = EntryDraftTools.readString(decoded, 'bodyBefore') ?? '';

        _intensityBefore = EntryDraftTools.readDouble(
          decoded,
          'intensityBefore',
          fallback: 0,
          min: 0,
          max: 10,
        );

        _emotionsBefore = EntryDraftTools.readString(decoded, 'emotionsBefore');
        _receptionBefore = EmotionReception.parse(decoded['receptionBefore']);

        _thoughtBeforeCtrl.text = EntryDraftTools.readString(decoded, 'thoughtBefore') ?? '';

        _startTime = EntryDraftTools.minutesToTime(decoded['startTimeMinutes']) ?? TimeOfDay.fromDateTime(_dateTime);

        _endTime = EntryDraftTools.minutesToTime(decoded['endTimeMinutes']);

        _whatEatCtrl.text = EntryDraftTools.readString(decoded, 'whatEat') ?? '';

        _bodyAfterCtrl.text = EntryDraftTools.readString(decoded, 'bodyAfter') ?? '';

        _intensityAfter = EntryDraftTools.readDouble(
          decoded,
          'intensityAfter',
          fallback: 0,
          min: 0,
          max: 10,
        );

        _emotionsAfter = EntryDraftTools.readString(decoded, 'emotionsAfter');
        _receptionAfter = EmotionReception.parse(decoded['receptionAfter']);

        _thoughtAfterCtrl.text = EntryDraftTools.readString(decoded, 'thoughtAfter') ?? '';

        _currentStep = EntryDraftTools.readInt(
          decoded,
          'currentStep',
          fallback: 0,
          min: 0,
          max: 2,
        );
      });
    } catch (_) {
      // Preserve an older or unreadable draft rather than deleting user data.
    }
  }

  Future<void> _saveDraftAndExit() async {
    final prefs = await SharedPreferences.getInstance();

    final draft = {
      'mealTypeChosen': _mealTypeChosen,
      'startTimeEntered': _startTimeEntered,
      'dateTimeMillis': _dateTime.millisecondsSinceEpoch,
      'mealType': _mealType,
      'where': _whereCtrl.text.trim(),
      'withWho': _withWhoCtrl.text.trim(),
      'bodyBefore': _bodyBeforeCtrl.text.trim(),
      'intensityBefore': _intensityBefore,
      'emotionsBefore': _emotionsBefore,
      'receptionBefore': _receptionBefore?.storageKey,
      'thoughtBefore': _thoughtBeforeCtrl.text.trim(),
      'startTimeMinutes': EntryDraftTools.timeToMinutes(_startTime),
      'endTimeMinutes': EntryDraftTools.timeToMinutes(_endTime),
      'whatEat': _whatEatCtrl.text.trim(),
      'bodyAfter': _bodyAfterCtrl.text.trim(),
      'intensityAfter': _intensityAfter,
      'emotionsAfter': _emotionsAfter,
      'receptionAfter': _receptionAfter?.storageKey,
      'thoughtAfter': _thoughtAfterCtrl.text.trim(),
      'currentStep': _currentStep,
    };

    final saved = await prefs.setString(_draftKey, jsonEncode(draft));
    if (!mounted) return;
    if (!saved) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('Impossibile salvare la bozza. Riprova.')),
        ),
      );
      return;
    }

    Navigator.of(context).pop();
  }

  Future<void> _clearDraft() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_draftKey);
  }

  Future<void> _pickDateTime() async {
    final picked = await EntryDateTimePicker.pick(
      context: context,
      currentDateTime: _dateTime,
      sheetTitle: context.tr('Data del pasto'),
      accentColor: _stepAccent,
      softColor: _stepSoft,
      textDark: EntryFormColors.textDark,
      textMuted: EntryFormColors.textMuted,
    );

    if (!mounted || picked == null) return;

    setState(() {
      _dateTime = picked;
      _startTime = TimeOfDay.fromDateTime(picked);
    });
  }

  Future<void> _pickStartTime() async {
    final t = await showTimePicker(
      context: context,
      initialTime: _startTime ?? TimeOfDay.now(),
    );

    if (t == null) return;

    setState(() {
      _startTime = t;
      _startTimeEntered = true;
      _dateTime = dateWithDiaryTime(_dateTime, t);
    });
  }

  Future<void> _pickEndTime() async {
    final t = await showTimePicker(
      context: context,
      initialTime: _endTime ?? _startTime ?? TimeOfDay.now(),
    );

    if (t == null) return;

    setState(() {
      _endTime = t;
    });
  }

  void _nextStep() {
    if (_currentStep < 2) {
      setState(() => _currentStep++);
    } else {
      _save();
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
    } else {
      Navigator.of(context).pop();
    }
  }

  bool get _hasMeaningfulContent =>
      _emotionsBefore != null ||
      _emotionsAfter != null ||
      [
        _whereCtrl,
        _withWhoCtrl,
        _bodyBeforeCtrl,
        _thoughtBeforeCtrl,
        _whatEatCtrl,
        _bodyAfterCtrl,
        _thoughtAfterCtrl,
      ].any((c) => c.text.trim().isNotEmpty) ||
      _mealTypeChosen ||
      _startTimeEntered ||
      _endTime != null;

  Future<void> _save() async {
    if (_saving) return;
    if (widget.editing == null && !_hasMeaningfulContent) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.tr('Aggiungi qualcosa prima di salvare nel Diario.'),
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    final meal = Meal(
      dateTime: _dateTime,
      mealType: _mealType,
      location: nullIfEmpty(_whereCtrl),
      withWhom: nullIfEmpty(_withWhoCtrl),
      bodySensationsBefore: nullIfEmpty(_bodyBeforeCtrl),
      emotionalIntensityBefore: _emotionsBefore == null ? 0 : _intensityBefore.round(),
      emotionBefore: buildEmotionStorageValue(_emotionsBefore),
      receptionBefore: _emotionsBefore == null ? null : _receptionBefore,
      thoughtBefore: nullIfEmpty(_thoughtBeforeCtrl),
      startTime: _startTime == null ? '' : formatTimeOfDay(_startTime),
      endTime: _endTime == null ? '' : formatTimeOfDay(_endTime),
      whatEaten: nullIfEmpty(_whatEatCtrl),
      bodySensationsAfter: nullIfEmpty(_bodyAfterCtrl),
      emotionalIntensityAfter: _emotionsAfter == null ? 0 : _intensityAfter.round(),
      emotionAfter: buildEmotionStorageValue(_emotionsAfter),
      receptionAfter: _emotionsAfter == null ? null : _receptionAfter,
      thoughtAfter: nullIfEmpty(_thoughtAfterCtrl),
    );

    setState(() => _saving = true);
    try {
      final original = widget.editing;
      if (original == null) {
        await DatabaseHelper.instance.insertMeal(meal);
        await _clearDraft();
      } else {
        final updated = original.copyWith(
          dateTime: _dateTime,
          mealType: _mealType,
          location: diaryEditText(_whereCtrl, original.location),
          withWhom: diaryEditText(_withWhoCtrl, original.withWhom),
          bodySensationsBefore: diaryEditText(
            _bodyBeforeCtrl,
            original.bodySensationsBefore,
          ),
          emotionBefore: diaryEditEmotion(
            _emotionsBefore,
            original.emotionBefore,
          ),
          receptionBefore: _emotionsBefore == null ? null : _receptionBefore,
          emotionalIntensityBefore: diaryEditIntensity(
            _emotionsBefore,
            _intensityBefore,
            original.emotionBefore,
            original.emotionalIntensityBefore,
          ),
          thoughtBefore: diaryEditText(
            _thoughtBeforeCtrl,
            original.thoughtBefore,
          ),
          startTime: _startTime == diaryEditTime(original.startTime) ? original.startTime : meal.startTime,
          endTime: _endTime == diaryEditTime(original.endTime) ? original.endTime : meal.endTime,
          whatEaten: diaryEditText(_whatEatCtrl, original.whatEaten),
          bodySensationsAfter: diaryEditText(
            _bodyAfterCtrl,
            original.bodySensationsAfter,
          ),
          emotionAfter: diaryEditEmotion(_emotionsAfter, original.emotionAfter),
          receptionAfter: _emotionsAfter == null ? null : _receptionAfter,
          emotionalIntensityAfter: diaryEditIntensity(
            _emotionsAfter,
            _intensityAfter,
            original.emotionAfter,
            original.emotionalIntensityAfter,
          ),
          thoughtAfter: diaryEditText(_thoughtAfterCtrl, original.thoughtAfter),
        );
        final saved =
            widget.updateEntry != null ? await widget.updateEntry!(updated) : await DatabaseHelper.instance.updateMeal(updated) == 1;
        if (!saved) throw StateError('Pasto non aggiornato');
      }
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        showSaveError(context, e);
      }
      return;
    }

    if (mounted) Navigator.of(context).pop(widget.editing == null ? null : true);
  }

  Future<void> _openEmotionSheet({
    required String title,
    required String? selected,
    required ValueChanged<String?> onChanged,
  }) async {
    await EntryEmotionSheet.show(
      context: context,
      title: title,
      selected: selected,
      accentColor: _stepAccent,
      softColor: _stepSoft,
      textDark: EntryFormColors.textDark,
      textMuted: EntryFormColors.textMuted,
      onChanged: onChanged,
    );
  }

  Future<void> _openMealTypeSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return SafeArea(
          top: false,
          child: Container(
            padding: const EdgeInsets.fromLTRB(18, 10, 18, 18),
            decoration: const BoxDecoration(
              color: Color(0xFFFFFCF7),
              borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
            ),
            child: SingleChildScrollView(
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
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: _stepSoft,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(
                          Icons.restaurant_menu_rounded,
                          color: _stepAccent,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          context.tr('Tipo di pasto'),
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: EntryFormColors.textDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  ...kMealTypes.map((meal) {
                    final selected = meal == _mealType;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: InkWell(
                        onTap: () {
                          setState(() {
                            _mealType = meal;
                            _mealTypeChosen = true;
                          });
                          Navigator.of(context).pop();
                        },
                        borderRadius: BorderRadius.circular(22),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 15,
                          ),
                          decoration: BoxDecoration(
                            color: selected ? _stepSoft : Colors.white,
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(
                              color: selected ? _stepAccent.withValues(alpha: 0.45) : Colors.black.withValues(alpha: 0.08),
                              width: selected ? 1.4 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                _mealIcon(meal),
                                color: selected ? _stepAccent : EntryFormColors.textMuted,
                                size: 24,
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Text(
                                  context.tr(meal),
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                    color: selected ? EntryFormColors.textDark : Colors.black87,
                                  ),
                                ),
                              ),
                              if (selected)
                                Icon(
                                  Icons.check_circle_rounded,
                                  color: _stepAccent,
                                  size: 24,
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _setupMealCard() {
    return EntrySetupCard(
      dateTime: _dateTime,
      accentColor: _stepAccent,
      softColor: _stepSoft,
      textDark: EntryFormColors.textDark,
      onDateTap: _pickDateTime,
      children: [
        if (_currentStep == 1) ...[
          const EntryCardDivider(),
          InkWell(
            onTap: _openMealTypeSheet,
            borderRadius: BorderRadius.circular(24),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: _stepSoft,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Icon(
                    _mealIcon(_mealType),
                    color: _stepAccent,
                    size: 27,
                  ),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Text(
                    context.tr(_mealType.isEmpty ? 'Tipo di pasto' : _mealType),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: Colors.black,
                    ),
                  ),
                ),
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: Colors.black.withValues(alpha: 0.60),
                  size: 30,
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _currentStepBody() {
    if (_currentStep == 0) return _beforeStep();
    if (_currentStep == 1) return _mealStep();
    return _afterStep();
  }

  String? _displayEmotion(String? value) {
    if (value == null || !kEmotions.any((emotion) => emotion.label == value)) {
      return value;
    }
    return context.tr(value);
  }

  Widget _beforeStep() {
    return EntryGuidedPanel(
      title: context.tr('Come mi sento prima di mangiare?'),
      subtitle: context.tr('Racconta il momento prima di mangiare.'),
      icon: Icons.self_improvement_rounded,
      accentColor: _stepAccent,
      softColor: _stepSoft,
      panelColor: _stepPanel,
      textDark: EntryFormColors.textDark,
      textMuted: EntryFormColors.textMuted,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          EntrySmallLabel(context.tr('Contesto')),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: EntrySoftTextField(
                  controller: _whereCtrl,
                  hint: context.tr('Dove sono?'),
                  icon: Icons.location_on_outlined,
                  accentColor: _stepAccent,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: EntrySoftTextField(
                  controller: _withWhoCtrl,
                  hint: context.tr('Con chi sono?'),
                  icon: Icons.people_outline_rounded,
                  accentColor: _stepAccent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          EntrySmallLabel(context.tr('Corpo')),
          const SizedBox(height: 10),
          EntrySoftTextField(
            controller: _bodyBeforeCtrl,
            hint: context.tr('Che sensazioni fisiche noto?'),
            icon: Icons.accessibility_new_rounded,
            accentColor: _stepAccent,
          ),
          const SizedBox(height: 18),
          EntrySmallLabel(context.tr('Emozione')),
          const SizedBox(height: 10),
          EntrySelectorTile(
            icon: Icons.favorite_border_rounded,
            title: context.tr('Che emozione sento?'),
            value: _displayEmotion(_emotionsBefore),
            accentColor: _stepAccent,
            textDark: EntryFormColors.textDark,
            onTap: () => _openEmotionSheet(
              title: 'Emozione prima',
              selected: _emotionsBefore,
              onChanged: (v) => setState(() {
                if (_emotionsBefore != v) {
                  _intensityBefore = 0;
                  _receptionBefore = null;
                }
                _emotionsBefore = v;
              }),
            ),
          ),
          if (_emotionsBefore != null) ...[
            const SizedBox(height: 18),
            EntrySliderCard(
              label: context.tr('Quanto è forte quest\u2019emozione'),
              value: _intensityBefore,
              accentColor: _stepAccent,
              textDark: EntryFormColors.textDark,
              onChanged: (v) => setState(() => _intensityBefore = v),
            ),
            const SizedBox(height: 12),
            EmotionReceptionQuestion(
              value: _receptionBefore,
              onChanged: (value) => setState(() => _receptionBefore = value),
            ),
          ],
          const SizedBox(height: 18),
          EntrySmallLabel(context.tr('Pensiero')),
          const SizedBox(height: 10),
          EntrySoftTextField(
            controller: _thoughtBeforeCtrl,
            hint: context.tr('Che pensiero noto?'),
            prefixIcon: EntryThoughtIcon(color: _stepAccent),
            accentColor: _stepAccent,
          ),
        ],
      ),
    );
  }

  Widget _mealStep() {
    return EntryGuidedPanel(
      title: context.tr('Pasto'),
      subtitle: context.tr('Registra il momento del pasto.'),
      icon: Icons.restaurant_rounded,
      accentColor: _stepAccent,
      softColor: _stepSoft,
      panelColor: _stepPanel,
      textDark: EntryFormColors.textDark,
      textMuted: EntryFormColors.textMuted,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          EntrySmallLabel(context.tr('Orario')),
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (context, constraints) {
              final start = EntryTimeBox(
                title: context.tr('Inizio'),
                value: formatTimeOfDay(_startTime),
                onTap: _pickStartTime,
              );
              final end = EntryTimeBox(
                title: context.tr('Fine (facoltativa)'),
                value: formatTimeOfDay(_endTime),
                onTap: _pickEndTime,
              );
              final scaled = MediaQuery.textScalerOf(context).scale(30);
              if (constraints.maxWidth < 220 || scaled > 43) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [start, const SizedBox(height: 10), end],
                );
              }
              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: start),
                    const SizedBox(width: 10),
                    Expanded(child: end),
                  ],
                ),
              );
            },
          ),
          if (_endTime != null)
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                onPressed: () => setState(() => _endTime = null),
                child: Text(context.tr('Rimuovi ora di fine')),
              ),
            ),
          const SizedBox(height: 18),
          EntrySmallLabel(context.tr('Cosa mangio')),
          const SizedBox(height: 10),
          EntrySoftTextField(
            controller: _whatEatCtrl,
            hint: context.tr('Descrivi il pasto...'),
            icon: Icons.edit_note_rounded,
            accentColor: _stepAccent,
          ),
        ],
      ),
    );
  }

  Widget _afterStep() {
    return EntryGuidedPanel(
      title: context.tr('Come mi sento dopo il pasto?'),
      subtitle: context.tr('Osserva come stai dopo aver mangiato.'),
      icon: Icons.favorite_border_rounded,
      accentColor: _stepAccent,
      softColor: _stepSoft,
      panelColor: _stepPanel,
      textDark: EntryFormColors.textDark,
      textMuted: EntryFormColors.textMuted,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          EntrySmallLabel(context.tr('Corpo')),
          const SizedBox(height: 10),
          EntrySoftTextField(
            controller: _bodyAfterCtrl,
            hint: context.tr('Che sensazioni fisiche noto?'),
            icon: Icons.accessibility_new_rounded,
            accentColor: _stepAccent,
          ),
          const SizedBox(height: 18),
          EntrySmallLabel(context.tr('Emozione')),
          const SizedBox(height: 10),
          EntrySelectorTile(
            icon: Icons.favorite_border_rounded,
            title: context.tr('Che emozione sento adesso?'),
            value: _displayEmotion(_emotionsAfter),
            accentColor: _stepAccent,
            textDark: EntryFormColors.textDark,
            onTap: () => _openEmotionSheet(
              title: 'Emozione dopo',
              selected: _emotionsAfter,
              onChanged: (v) => setState(() {
                if (_emotionsAfter != v) {
                  _intensityAfter = 0;
                  _receptionAfter = null;
                }
                _emotionsAfter = v;
              }),
            ),
          ),
          if (_emotionsAfter != null) ...[
            const SizedBox(height: 18),
            EntrySliderCard(
              label: context.tr('Quanto è forte quest\u2019emozione'),
              value: _intensityAfter,
              accentColor: _stepAccent,
              textDark: EntryFormColors.textDark,
              onChanged: (v) => setState(() => _intensityAfter = v),
            ),
            const SizedBox(height: 12),
            EmotionReceptionQuestion(
              value: _receptionAfter,
              onChanged: (value) => setState(() => _receptionAfter = value),
            ),
          ],
          const SizedBox(height: 18),
          EntrySmallLabel(context.tr('Pensiero')),
          const SizedBox(height: 10),
          EntrySoftTextField(
            controller: _thoughtAfterCtrl,
            hint: context.tr('Che pensiero noto adesso?'),
            prefixIcon: EntryThoughtIcon(color: _stepAccent),
            accentColor: _stepAccent,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final horizontalPadding = (width * 0.055).clamp(18.0, 26.0);

    return Scaffold(
      backgroundColor: EntryFormColors.pageBg,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            Positioned(
              top: 60,
              right: -28,
              child: Opacity(
                opacity: 0.12,
                child: Icon(
                  Icons.restaurant_rounded,
                  size: 130,
                  color: _stepAccent,
                ),
              ),
            ),
            SingleChildScrollView(
              key: ValueKey('meal-scroll-$_currentStep'),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.fromLTRB(
                horizontalPadding,
                8,
                horizontalPadding,
                50,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Column(
                    children: [
                      EntryFormHeader(
                        title: widget.editing == null ? context.tr('Nuovo pasto principale') : context.tr('Modifica pasto'),
                        subtitle: context.tr(
                          'Prenditi un momento per ascoltarti',
                        ),
                        accentColor: _stepAccent,
                        titleFontSize: 25,
                        titleFontWeight: FontWeight.w800,
                      ),
                      EntryFormStepper(
                        currentStep: _currentStep,
                        accentColor: _stepAccent,
                        textMuted: EntryFormColors.textMuted,
                        onStepTap: (index) {
                          setState(() => _currentStep = index);
                        },
                        steps: [
                          EntryStepData(
                            label: context.tr('Prima'),
                            icon: Icons.self_improvement_rounded,
                          ),
                          EntryStepData(
                            label: context.tr('Pasto'),
                            icon: Icons.restaurant_rounded,
                          ),
                          EntryStepData(
                            label: context.tr('Dopo'),
                            icon: Icons.favorite_border_rounded,
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      _setupMealCard(),
                      const SizedBox(height: 16),
                      EntrySuggestionCard(
                        suggestion: switch (_currentStep) {
                          0 => _suggestionBeforeMeal,
                          1 => 'Se ti va, nota un sapore o una consistenza.',
                          _ => _suggestionAfterMeal,
                        },
                        accentColor: _stepAccent,
                        softColor: _stepSoft,
                        textDark: EntryFormColors.textDark,
                        textMuted: EntryFormColors.textMuted,
                        borderColor: EntryFormColors.border,
                      ),
                      const SizedBox(height: 16),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        switchInCurve: Curves.easeOut,
                        switchOutCurve: Curves.easeIn,
                        child: KeyedSubtree(
                          key: ValueKey(_currentStep),
                          child: _currentStepBody(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: EntryBottomControls(
        horizontalPadding: horizontalPadding,
        pageBg: EntryFormColors.pageBg,
        accentColor: _stepAccent,
        softColor: _stepSoft,
        textDark: EntryFormColors.textDark,
        isFirstStep: _currentStep == 0,
        isLastStep: _currentStep == 2,
        onBack: _previousStep,
        onNext: _nextStep,
        onCommitEdit: widget.editing == null ? null : _save,
        isSaving: _saving,
        onSaveDraft: _saveDraftAndExit,
        onDiscardDraft: () => EntryDraftTools.discard(context, _draftKey),
      ),
    );
  }
}
