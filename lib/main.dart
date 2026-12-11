import 'app_locale.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:mi_ascolto/pages/splash_screen.dart';
import 'package:mi_ascolto/services/mindfulness_notification_service.dart';

import 'data/database_helper.dart';
import 'pages/home_page.dart';
import 'services/app_language_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DatabaseHelper.instance.database;
  await MindfulnessNotificationService.instance.init();
  final language = AppLanguagePreferences(
    await SharedPreferences.getInstance(),
  );
  final initial = language.override;
  final reminders = MindfulnessNotificationService.instance;
  await reminders.ensureScheduledIfEnabled(locale: _resolvedAppLocale(initial));
  var pendingReminderUpdate = Future<void>.value();
  runApp(
    DiarioApp(
      initialLocale: initial,
      onLocaleChanged: (locale) async {
        await language.save(locale);
        pendingReminderUpdate = pendingReminderUpdate.then((_) {
          return reminders.ensureScheduledIfEnabled(
            locale: _resolvedAppLocale(language.override),
          );
        }).catchError((Object error, StackTrace stack) {
          FlutterError.reportError(
            FlutterErrorDetails(exception: error, stack: stack),
          );
        });
      },
    ),
  );
}

AppLocale _resolvedAppLocale(Locale? override) => AppLocale((override ?? const Locale('it')).languageCode);

final ThemeData appTheme = ThemeData(
  scaffoldBackgroundColor: const Color(0xFFE9EFF2),
  colorScheme: ColorScheme.light(
    primary: const Color(0xFF4F8F86),
    surface: const Color(0xFFF6F7F8),
  ),
  cardTheme: CardThemeData(
    color: const Color(0xFFF6F7F8),
    elevation: 4,
    shadowColor: Colors.black26,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
  ),
  textTheme: const TextTheme(
    titleLarge: TextStyle(
      color: Color(0xFF3A3A3A),
      fontWeight: FontWeight.w600,
    ),
    bodyMedium: TextStyle(color: Color(0xFF4A4A4A)),
    bodySmall: TextStyle(color: Color(0xFF8F9396)),
  ),
);

class DiarioApp extends StatefulWidget {
  const DiarioApp({super.key, this.initialLocale, this.onLocaleChanged});

  final Locale? initialLocale;
  final Future<void> Function(Locale?)? onLocaleChanged;

  @override
  State<DiarioApp> createState() => _DiarioAppState();
}

class _DiarioAppState extends State<DiarioApp> {
  late Locale? _locale = widget.initialLocale;
  Future<void> _save = Future.value();

  void _select(Locale? locale) {
    if (locale == _locale) return;
    setState(() => _locale = locale);
    final callback = widget.onLocaleChanged;
    if (callback != null) {
      _save = _save.then((_) => callback(locale)).catchError((
        Object error,
        StackTrace stack,
      ) {
        FlutterError.reportError(
          FlutterErrorDetails(exception: error, stack: stack),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Mi Ascolto',
      locale: _locale ?? const Locale('it'),
      theme: appTheme,
      supportedLocales: AppLocale.supported,
      localizationsDelegates: const [
        AppLocale.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: SplashScreen(
        nextPage: HomePage(
          selectedLocale: () => _locale,
          onLocaleSelected: _select,
        ),
      ),
    );
  }
}
