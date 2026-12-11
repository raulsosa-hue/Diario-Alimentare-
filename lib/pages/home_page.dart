import 'package:mi_ascolto/app_locale.dart';
import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show MethodChannel, PlatformException, MissingPluginException;
import 'package:mi_ascolto/widgets/app_icon_mark.dart';

import '../styles.dart';
import '../widgets/mindfulness_reminder_button.dart';
import 'add_exercise_page.dart';
import 'add_meal_page.dart';
import 'diary_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, this.selectedLocale, this.onLocaleSelected});

  final Locale? Function()? selectedLocale;
  final ValueChanged<Locale?>? onLocaleSelected;

  static const _languageNames = <String, String>{
    'it': 'Italiano',
    'en': 'English',
    'es': 'Español',
    'fr': 'Français',
  };

  void _showLanguagePicker(BuildContext context) {
    final active = selectedLocale?.call() ?? const Locale('it');
    final label = context.tr('Lingua dell’app');
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label, style: Theme.of(sheet).textTheme.titleLarge),
              const SizedBox(height: 8),
              for (final entry in _languageNames.entries)
                ListTile(
                  title: Text(entry.value),
                  selected: active.languageCode == entry.key,
                  trailing: active.languageCode == entry.key ? const Icon(Icons.check) : null,
                  onTap: () {
                    Navigator.of(sheet).pop();
                    onLocaleSelected?.call(Locale(entry.key));
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  static const Color _background = Color(0xFFFCFBF7);

  static const Color _green = Color(0xFF4F9B55);
  static const Color _greenDark = Color(0xFF2F6F36);

  static const Color _mealColor = Color(0xFFE99A45);
  static const Color _mealLight = Color(0xFFFFF4E6);

  static const Color _exerciseColor = Color(0xFF63B85D);
  static const Color _exerciseLight = Color(0xFFF0FAEE);

  static const Color _diaryColor = Color(0xFF5B9BD5);
  static const Color _diaryLight = Color(0xFFF0F7FF);

  static const Color _textDark = Color(0xFF27312B);

  Future<void> _openPrivacyPolicy(BuildContext context) async {
    const channel = MethodChannel('it.raul.diarioAlimentare/privacy');
    var opened = false;
    try {
      opened = await channel.invokeMethod<bool>('openPrivacyPolicy') ?? false;
    } on PlatformException {
      // Show an actionable message below.
    } on MissingPluginException {
      // Show an actionable message below.
    }
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.tr('Impossibile aprire l’informativa. Riprova.'),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    final horizontalPadding = (size.width * 0.075).clamp(22.0, 32.0);
    const topPadding = 2.0;
    final cardGap = (size.height * 0.023).clamp(15.0, 22.0);

    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: Stack(
          children: [
            const Positioned(top: 115, right: -55, child: _DecorativeLeaf()),
            SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                horizontalPadding,
                topPadding,
                horizontalPadding,
                28,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: size.height - MediaQuery.of(context).padding.top - MediaQuery.of(context).padding.bottom - 70,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    _HomeHeader(
                      onLanguage: onLocaleSelected == null ? null : () => _showLanguagePicker(context),
                    ),
                    SizedBox(height: (size.height * 0.041).clamp(25.0, 38.0)),
                    _HomeActionCard(
                      title: context.tr('PASTO'),
                      subtitle: context.tr('Mangia, senti e\nannota'),
                      icon: Icons.restaurant_rounded,
                      accentColor: _mealColor,
                      backgroundColor: _mealLight,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const AddMealPage(),
                          ),
                        );
                      },
                    ),
                    SizedBox(height: cardGap),
                    _HomeActionCard(
                      title: context.tr('ESERCIZIO'),
                      subtitle: context.tr('Muoviti, senti e annota'),
                      icon: Icons.directions_run_rounded,
                      accentColor: _exerciseColor,
                      backgroundColor: _exerciseLight,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const AddExercisePage(),
                          ),
                        );
                      },
                    ),
                    SizedBox(height: cardGap),
                    _HomeActionCard(
                      title: context.tr('DIARIO'),
                      subtitle: context.tr('Attività, emozioni\ne pensieri'),
                      icon: Icons.menu_book_rounded,
                      accentColor: _diaryColor,
                      backgroundColor: _diaryLight,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const DiaryPage()),
                        );
                      },
                    ),
                    if (!kIsWeb && (defaultTargetPlatform == TargetPlatform.iOS || defaultTargetPlatform == TargetPlatform.android)) ...[
                      const SizedBox(height: 10),
                      TextButton(
                        onPressed: () => _openPrivacyPolicy(context),
                        style: TextButton.styleFrom(
                          foregroundColor: _greenDark,
                        ),
                        child: Text(context.tr('Informativa sulla privacy')),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({this.onLanguage});
  final VoidCallback? onLanguage;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    final titleSize = (width * 0.073).clamp(26.0, 31.0);
    final subtitleSize = (width * 0.052).clamp(18.0, 21.0);

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            const MindfulnessReminderButton(iconSize: 22),
            if (onLanguage != null)
              IconButton(
                tooltip: context.tr('Lingua dell’app'),
                icon: const Icon(Icons.language_rounded),
                iconSize: 22,
                constraints: const BoxConstraints.tightFor(
                  width: 48,
                  height: 48,
                ),
                color: HomePage._greenDark,
                onPressed: onLanguage,
              ),
          ],
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            key: const Key('home_brand'),
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Mi Ascolto',
                style: DS.pageTitle.copyWith(
                  fontSize: titleSize,
                  fontStyle: FontStyle.italic,
                  fontWeight: FontWeight.w800,
                  color: HomePage._greenDark,
                  letterSpacing: 0.2,
                ),
              ),
              const SizedBox(width: 3),
              const ExcludeSemantics(
                child: AppIconMark(size: 40, color: AppIconMark.brandGreen),
              ),
            ],
          ),
        ),
        const SizedBox(height: 17),
        Text(
          context.tr('Un momento per ascoltarti'),
          textAlign: TextAlign.center,
          style: DS.navLabel.copyWith(
            fontSize: subtitleSize,
            height: 1.35,
            fontWeight: FontWeight.w600,
            color: HomePage._greenDark,
          ),
        ),
      ],
    );
  }
}

class _HomeActionCard extends StatefulWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accentColor;
  final Color backgroundColor;
  final VoidCallback onTap;

  const _HomeActionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    required this.backgroundColor,
    required this.onTap,
  });

  @override
  State<_HomeActionCard> createState() => _HomeActionCardState();
}

class _HomeActionCardState extends State<_HomeActionCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    final cardHeight = (width * 0.34).clamp(130.0, 150.0);
    final circleSize = (width * 0.18).clamp(64.0, 78.0);
    final iconSize = (circleSize * 0.50).clamp(32.0, 39.0);

    final titleFontSize = (width * 0.040).clamp(19.0, 22.0);

    // Qui è la modifica principale: sottotitoli più piccoli
    final subtitleFontSize = (width * 0.005).clamp(13.0, 14.5);

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      child: AnimatedScale(
        scale: _pressed ? 0.975 : 1,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          curve: Curves.easeOut,
          constraints: BoxConstraints(minHeight: cardHeight),
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          decoration: BoxDecoration(
            color: widget.backgroundColor,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.85),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: widget.accentColor.withValues(
                  alpha: _pressed ? 0.06 : 0.09,
                ),
                blurRadius: _pressed ? 9 : 15,
                offset: _pressed ? const Offset(0, 4) : const Offset(0, 8),
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: _pressed ? 0.02 : 0.04),
                blurRadius: _pressed ? 8 : 13,
                offset: _pressed ? const Offset(0, 4) : const Offset(0, 9),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: circleSize,
                height: circleSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: widget.accentColor,
                  boxShadow: [
                    BoxShadow(
                      color: widget.accentColor.withValues(alpha: 0.18),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Icon(widget.icon, color: Colors.white, size: iconSize),
              ),
              const SizedBox(width: 22),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title,
                      style: DS.pageTitle.copyWith(
                        fontSize: titleFontSize,
                        fontWeight: FontWeight.w900,
                        color: HomePage._textDark,
                        letterSpacing: 0.8,
                        height: 1.05,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      widget.subtitle,
                      style: DS.navLabel.copyWith(
                        fontSize: subtitleFontSize,
                        height: 1.22,
                        fontWeight: FontWeight.w500,
                        color: HomePage._textDark,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right_rounded,
                color: widget.accentColor.withValues(alpha: 0.85),
                size: 36,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DecorativeLeaf extends StatelessWidget {
  const _DecorativeLeaf();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Opacity(
        opacity: 0.18,
        child: SizedBox(
          width: 150,
          height: 150,
          child: Stack(
            children: [
              Positioned(
                right: 30,
                top: 8,
                child: Transform.rotate(
                  angle: -0.65,
                  child: Container(
                    width: 54,
                    height: 100,
                    decoration: BoxDecoration(
                      color: HomePage._green,
                      borderRadius: BorderRadius.circular(60),
                    ),
                  ),
                ),
              ),
              Positioned(
                right: 0,
                top: 50,
                child: Transform.rotate(
                  angle: 0.9,
                  child: Container(
                    width: 48,
                    height: 92,
                    decoration: BoxDecoration(
                      color: HomePage._green,
                      borderRadius: BorderRadius.circular(60),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
