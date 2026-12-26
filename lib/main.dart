import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/services/cookie_service.dart';
import 'core/services/locale_controller.dart';
import 'core/services/preferences.dart';
import 'core/services/update_service.dart';
import 'core/theme/app_theme.dart';
import 'features/common/split_ring.dart';
import 'features/home/home_screen.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'l10n/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(
      ['Rubik'],
      await rootBundle.loadString('assets/fonts/OFL.txt'),
    );
  });
  await Future.wait([
    LocaleController().loadInitial(),
    PreferencesController().loadInitial(),
  ]);
  runApp(const TikTokDownloaderApp());
}

class TikTokDownloaderApp extends StatelessWidget {
  const TikTokDownloaderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([appLocale, appPreferences]),
      builder: (context, _) {
        return MaterialApp(
          onGenerateTitle: (ctx) => AppLocalizations.of(ctx).appTitle,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: appPreferences.value.themeMode,
          locale: appLocale.value,
          supportedLocales: const [Locale('tr'), Locale('en')],
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: const _Bootstrap(),
        );
      },
    );
  }
}

class _Bootstrap extends StatefulWidget {
  const _Bootstrap();

  @override
  State<_Bootstrap> createState() => _BootstrapState();
}

class _BootstrapState extends State<_Bootstrap> {
  final CookieService _cookieService = CookieService();
  late Future<bool> _isSetUp;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _isSetUp = _cookieService.isSetUp();
    _lifecycle = AppLifecycleListener(onResume: appUpdates.onResumed);
    unawaited(appUpdates.start());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _onOnboardingCompleted() {
    setState(() {
      _isSetUp = _cookieService.isSetUp();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _isSetUp,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(
              child: SplitRing(
                value: 0.8,
                size: 116,
                working: true,
                child: Icon(Icons.arrow_downward_rounded, size: 52),
              ),
            ),
          );
        }
        if (snapshot.data != true) {
          return OnboardingScreen(
            cookieService: _cookieService,
            onCompleted: _onOnboardingCompleted,
          );
        }
        return HomeScreen(cookieService: _cookieService);
      },
    );
  }
}
