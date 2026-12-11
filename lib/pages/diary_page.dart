import 'package:mi_ascolto/app_locale.dart';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import '../models/meal.dart';
import 'add_meal_page.dart';
import 'add_exercise_page.dart';
import '../repository/diary_repository.dart';
import '../services/pdf_diary_export.dart';
import '../widgets/app_icon_mark.dart';
import '../widgets/common_buttons.dart';
import '../widgets/diary/diary_destructive_action.dart';
import '../widgets/diary/diary_exercise_card.dart';
import '../widgets/diary/diary_meal_card.dart';
import '../widgets/diary/week_expansion_card.dart';

enum _DiaryExport { brief, complete }

class DiaryPage extends StatefulWidget {
  const DiaryPage({super.key, this.repository});

  final DiaryRepository? repository;

  @override
  State<DiaryPage> createState() => _DiaryPageState();
}

class _DiaryPageState extends State<DiaryPage> {
  late final DiaryRepository _repository = widget.repository ?? DiaryRepository();

  bool _isLoading = true;
  List<DiaryWeekGroup> _weekGroups = [];
  DateTime? _sharingWeek;
  bool _isDeletingEntry = false;
  bool _isEditingEntry = false;
  bool _compactHeader = false;
  DiaryEntry? _focusedEntry;
  int _focusRevision = 0;
  GlobalKey _focusedCardKey = GlobalKey();

  static bool _sameSavedEntry(DiaryEntry a, DiaryEntry b) => switch ((a, b)) {
        (MealDiaryEntry(meal: final first), MealDiaryEntry(meal: final second)) => first.id != null && first.id == second.id,
        (
          ExerciseDiaryEntry(exercise: final first),
          ExerciseDiaryEntry(exercise: final second),
        ) =>
          first.id != null && first.id == second.id,
        _ => false,
      };

  static const Color _pageBg = Color(0xFFFCFAF5);
  static const Color _textDark = Color(0xFF22312B);
  static const Color _textMuted = Color(0xFF6A746E);
  static const Color _green = Color(0xFF5B9E4D);
  static const Color _greenDark = Color(0xFF173D2C);
  static const Color _greenSoft = Color(0xFFF1F8EF);

  Widget _compactDiaryHeader() => SizedBox(
        height: 48,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: IconButton(
                tooltip: context.tr('Indietro'),
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.arrow_back_rounded),
              ),
            ),
            Text(
              context.tr('Diario'),
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w800,
                color: _greenDark,
              ),
            ),
          ],
        ),
      );

  bool _onDiaryScroll(ScrollNotification notification) {
    if (notification.depth != 0 || notification.metrics.axis != Axis.vertical) return false;
    final pixels = notification.metrics.pixels;
    if (!_compactHeader && pixels > 65) {
      setState(() => _compactHeader = true);
    } else if (_compactHeader && pixels < 12) {
      setState(() => _compactHeader = false);
    }
    return false;
  }

  Widget _topHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 14),
      child: Column(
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
                      size: 28,
                      color: Colors.black,
                    ),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 48),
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
                            color: _green,
                            letterSpacing: 0.2,
                          ),
                        ),
                        SizedBox(width: 1),
                        AppIconMark(size: 40, color: AppIconMark.brandGreen),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text(
            context.tr('Diario'),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 25,
              height: 1.05,
              fontWeight: FontWeight.w900,
              color: _greenDark,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            context.tr('Rileggi i tuoi momenti con calma'),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              height: 1.25,
              fontWeight: FontWeight.w600,
              color: _textMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(24, 30, 24, 30),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.045),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: const BoxDecoration(
                  color: _greenSoft,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.menu_book_rounded,
                  color: _green,
                  size: 34,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                context.tr('Nessuna registrazione'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: _textDark,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                context.tr(
                  'Quando salverai un pasto o un esercizio, lo ritroverai qui organizzato per settimane e giorni.',
                ),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  height: 1.35,
                  fontWeight: FontWeight.w500,
                  color: _textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _loadingState() {
    return const Center(child: CircularProgressIndicator(color: _green));
  }

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData({DiaryEntry? reveal}) async {
    try {
      final entries = await _repository.getDiaryEntries();
      final groups = buildDiaryWeekGroups(entries);

      if (!mounted) return;

      DiaryEntry? found;
      final target = reveal ?? _focusedEntry;
      if (target != null) {
        for (final entry in entries) {
          if (_sameSavedEntry(entry, target)) {
            found = entry;
            break;
          }
        }
      }
      final jump = reveal != null && found != null;
      setState(() {
        _weekGroups = groups;
        _isLoading = false;
        _focusedEntry = found;
        if (jump) {
          _focusRevision++;
          _focusedCardKey = GlobalKey();
        }
      });
      if (jump) _showFocusedCard(_focusRevision);
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _shareWeek(DiaryWeekGroup group) async {
    if (_sharingWeek != null) return;

    final choice = await showDialog<_DiaryExport>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(context.tr('Esporta settimana in PDF')),
        children: [
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, _DiaryExport.brief),
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(context.tr('Alimenti e attività')),
              subtitle: Text(
                context.tr(
                  'Cosa hai mangiato e tipo e durata dell’attività. Senza pensieri o emozioni.',
                ),
              ),
            ),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, _DiaryExport.complete),
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(context.tr('Diario completo')),
              subtitle: Text(
                context.tr('Include anche pensieri, emozioni ed esercizi.'),
              ),
            ),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context),
            child: Text(context.tr('Annulla')),
          ),
        ],
      ),
    );
    if (!mounted || choice == null || _sharingWeek != null) return;

    setState(() => _sharingWeek = group.monday);

    try {
      final entries = group.days.expand((day) => day.entries);
      final monday = group.monday;
      final date = '${monday.year}_${twoDigit(monday.month)}_${twoDigit(monday.day)}';
      final locale = AppLocale.of(context);
      final String filename;
      final Uint8List pdf;

      if (choice == _DiaryExport.brief) {
        final summary = <BriefPdfEntry>[];
        for (final entry in entries) {
          switch (entry) {
            case MealDiaryEntry(meal: final meal):
              final note = meal.whatEaten;
              if (note != null && note.trim().isNotEmpty) {
                summary.add((
                  dateTime: meal.dateTime,
                  kind: BriefPdfKind.food,
                  description: note,
                  mealType: kMealTypes.contains(meal.mealType) ? meal.mealType : null,
                  minutes: null,
                ));
              }
            case ExerciseDiaryEntry(exercise: final exercise):
              final type = locale
                      .choice(
                        exercise.exerciseType,
                        kind: AppChoice.exercise,
                        keepDecoration: false,
                      )
                      ?.trim() ??
                  '';
              if (type.isNotEmpty) {
                summary.add((
                  dateTime: exercise.dateTime,
                  kind: BriefPdfKind.activity,
                  description: type,
                  mealType: null,
                  minutes: exercise.durationMinutes > 0 ? exercise.durationMinutes : null,
                ));
              }
          }
        }
        if (summary.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                context.tr(
                  'Non ci sono alimenti o attività da esportare questa settimana.',
                ),
              ),
            ),
          );
          return;
        }
        filename = '${locale.text('alimenti_e_attivita')}_$date.pdf';
        pdf = await generateWeeklyBriefPdf(
          monday: monday,
          entries: summary,
          locale: locale,
        );
      } else {
        filename = '${locale.text('diario')}_$date.pdf';
        pdf = await generateWeeklyDiaryPdf(
          monday: monday,
          locale: locale,
          meals: entries.whereType<MealDiaryEntry>().map((entry) => entry.meal).toList(),
          exercises: entries.whereType<ExerciseDiaryEntry>().map((entry) => entry.exercise).toList(),
        );
      }

      if (!mounted) return;
      await Printing.sharePdf(bytes: pdf, filename: filename);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('Errore durante la creazione del PDF')),
        ),
      );
    } finally {
      if (mounted) setState(() => _sharingWeek = null);
    }
  }

  Future<void> _deleteEntry(DiaryEntry entry) async {
    if (_isDeletingEntry) return;
    _isDeletingEntry = true;
    try {
      final confirmed = await confirmDiaryDestructiveAction(
        context,
        title: context.tr(
          entry is MealDiaryEntry ? 'Eliminare questo pasto?' : 'Eliminare questo esercizio?',
        ),
        message: context.tr('Solo questo evento sarà eliminato dal Diario.'),
        actionLabel: context.tr('Elimina'),
      );
      if (!mounted || !confirmed) return;

      if (!await _repository.deleteEntry(entry)) {
        throw StateError('Nessun evento eliminato');
      }
      if (!mounted) return;
      await _loadData();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('Impossibile eliminare questo evento.')),
        ),
      );
    } finally {
      _isDeletingEntry = false;
    }
  }

  Future<void> _editEntry(DiaryEntry entry) async {
    if (_isEditingEntry || _isDeletingEntry) return;
    _isEditingEntry = true;
    DiaryEntry? edited;
    try {
      final saved = await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (_) => switch (entry) {
            MealDiaryEntry(meal: final meal) => AddMealPage(
                editing: meal,
                updateEntry: (meal) async {
                  final ok = await _repository.updateMeal(meal);
                  if (ok) edited = MealDiaryEntry(meal);
                  return ok;
                },
              ),
            ExerciseDiaryEntry(exercise: final exercise) => AddExercisePage(
                editing: exercise,
                updateEntry: (exercise) async {
                  final ok = await _repository.updateExercise(exercise);
                  if (ok) edited = ExerciseDiaryEntry(exercise);
                  return ok;
                },
              ),
          },
        ),
      );
      if (!mounted || saved != true) return;
      await _loadData(reveal: edited);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.tr('Modifiche salvate'))));
    } finally {
      _isEditingEntry = false;
    }
  }

  void _showFocusedCard(int revision, [int retries = 4]) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || revision != _focusRevision) return;
      final target = _focusedCardKey.currentContext;
      if (target == null) {
        if (retries > 0) {
          _showFocusedCard(revision, retries - 1);
          WidgetsBinding.instance.ensureVisualUpdate();
        }
        return;
      }
      Scrollable.ensureVisible(
        target,
        alignment: 0.26,
        duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
      );
    });
  }

  Widget _weekCard(int index, {DiaryEntry? focus}) {
    final group = _weekGroups[index];
    final date = focus?.dateTime;
    return WeekExpansionCard(
      key: ValueKey(group.monday),
      group: group,
      initiallyExpanded: index == 0 || focus != null,
      isSharing: _sharingWeek == group.monday,
      onShare: () => _shareWeek(group),
      onEntryTap: _openEntryDetail,
      onEntryDelete: _deleteEntry,
      onEntryEdit: _editEntry,
      revealDay: date == null ? null : DateTime(date.year, date.month, date.day),
      focusedCardKey: focus == null ? null : _focusedCardKey,
      isFocusedEntry: focus == null ? null : (entry) => _sameSavedEntry(entry, focus),
    );
  }

  Widget _diaryList(double horizontalPadding) {
    final focus = _focusedEntry;
    final destination = focus == null
        ? -1
        : _weekGroups.indexWhere(
            (group) => group.monday == mondayOf(focus.dateTime),
          );

    if (destination < 0 || focus == null) {
      return ListView.separated(
        padding: EdgeInsets.fromLTRB(
          horizontalPadding,
          8,
          horizontalPadding,
          28,
        ),
        itemCount: _weekGroups.length,
        separatorBuilder: (_, __) => const SizedBox(height: 14),
        itemBuilder: (_, index) => _weekCard(index),
      );
    }

    // Center at the edited week even when it was previously outside the
    // viewport. Weeks on either side remain in chronological order.
    const anchor = ValueKey<String>('focused-diary-week');
    Widget otherWeek(int i) => Padding(
          padding: EdgeInsets.fromLTRB(horizontalPadding, 7, horizontalPadding, 7),
          child: _weekCard(i),
        );
    return CustomScrollView(
      key: ValueKey<int>(_focusRevision),
      center: anchor,
      slivers: [
        if (destination > 0)
          SliverList.builder(
            itemCount: destination,
            itemBuilder: (_, index) => otherWeek(destination - index - 1),
          ),
        SliverPadding(
          key: anchor,
          padding: EdgeInsets.fromLTRB(
            horizontalPadding,
            8,
            horizontalPadding,
            7,
          ),
          sliver: SliverToBoxAdapter(
            child: _weekCard(destination, focus: focus),
          ),
        ),
        if (destination + 1 < _weekGroups.length)
          SliverList.builder(
            itemCount: _weekGroups.length - destination - 1,
            itemBuilder: (_, index) => otherWeek(destination + index + 1),
          ),
        const SliverToBoxAdapter(child: SizedBox(height: 28)),
      ],
    );
  }

  void _openEntryDetail(DiaryEntry entry) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.42),
      builder: (context) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.84,
          minChildSize: 0.45,
          maxChildSize: 0.95,
          builder: (context, scrollController) {
            return SafeArea(
              top: false,
              child: Container(
                decoration: const BoxDecoration(
                  color: Color(0xFFFFFCF7),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                ),
                child: SingleChildScrollView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(0, 10, 0, 28),
                  child: Column(
                    children: [
                      Container(
                        width: 44,
                        height: 5,
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        context.tr('Dettaglio evento'),
                        style: TextStyle(
                          fontSize: 27,
                          fontWeight: FontWeight.w900,
                          color: _greenDark,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        context.tr('Qui trovi tutte le informazioni salvate'),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: _textMuted,
                        ),
                      ),
                      const SizedBox(height: 14),
                      switch (entry) {
                        MealDiaryEntry(meal: final meal) => DiaryMealCard(
                            meal: meal,
                          ),
                        ExerciseDiaryEntry(exercise: final exercise) => DiaryExerciseCard(exercise: exercise),
                      },
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final horizontalPadding = (width * 0.055).clamp(18.0, 26.0);

    return Scaffold(
      backgroundColor: _pageBg,
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            Positioned(
              top: 90,
              right: -34,
              child: Opacity(
                opacity: 0.10,
                child: Icon(Icons.menu_book_rounded, size: 120, color: _green),
              ),
            ),
            Column(
              children: [
                AnimatedSwitcher(
                  duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 220),
                  transitionBuilder: (child, animation) => FadeTransition(opacity: animation, child: child),
                  // Resize to the incoming header before fading; never clip the logo.
                  layoutBuilder: (current, _) => current ?? const SizedBox.shrink(),
                  child: KeyedSubtree(
                    key: ValueKey(_compactHeader),
                    child: _compactHeader ? _compactDiaryHeader() : _topHeader(),
                  ),
                ),
                Expanded(
                  child: _isLoading
                      ? _loadingState()
                      : _weekGroups.isEmpty
                          ? Transform.translate(
                              offset: const Offset(0, -70),
                              child: _emptyState(),
                            )
                          : NotificationListener<ScrollNotification>(
                              onNotification: _onDiaryScroll,
                              child: RefreshIndicator(
                                color: _green,
                                backgroundColor: Colors.white,
                                onRefresh: _loadData,
                                child: _diaryList(horizontalPadding),
                              ),
                            ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
