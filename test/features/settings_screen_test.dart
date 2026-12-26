import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:tiktok_downloader/core/services/cookie_service.dart';
import 'package:tiktok_downloader/core/services/preferences.dart';
import 'package:tiktok_downloader/core/services/python_service.dart';
import 'package:tiktok_downloader/features/settings/settings_screen.dart';
import 'package:tiktok_downloader/l10n/app_localizations.dart';

const _python = MethodChannel('com.tevfik.tiktok_downloader/python');

class _ValidCookies extends CookieService {
  int logins = 0;

  @override
  Future<bool> logIn() async => ++logins > 0;
  @override
  Future<CookieStatus> getStatus() async => CookieStatus.valid;
  @override
  Future<int?> getCookieAgeDays() async => 1;
}

void main() {
  late List<String> calls;

  late _ValidCookies cookies;

  /// Opens the settings. [update] is what the native side answers when asked
  /// for a new engine: a version, null when there is nothing newer, or an
  /// exception.
  Future<void> pumpSettings(
    WidgetTester tester, {
    Object? update,
    bool downloading = false,
  }) async {
    calls = [];
    cookies = _ValidCookies();
    FlutterSecureStorage.setMockInitialValues({});
    appPreferences.value = const Preferences();
    PackageInfo.setMockInitialValues(
      appName: 'app',
      packageName: 'app',
      version: '1.2.3',
      buildNumber: '1',
      buildSignature: '',
    );
    tester.view.physicalSize = const Size(1080, 6000);
    addTearDown(tester.view.reset);
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(_python,
        (call) async {
      calls.add(call.method);
      switch (call.method) {
        case 'getYtdlpVersion':
          return '2026.03.17';
        case 'updateEngine':
          if (update is Exception) throw update;
          return update;
        case 'restartApp':
          if (downloading) throw PlatformException(code: 'BUSY');
      }
      return null;
    });
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('tr'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: SettingsScreen(
          cookieService: cookies,
          python: PythonService(),
          onCookieCleared: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> updateEngine(
    WidgetTester tester, {
    Object? update,
    bool downloading = false,
  }) async {
    await pumpSettings(tester, update: update, downloading: downloading);
    await tester.tap(find.textContaining('yt-dlp 2026.03.17'));
    await tester.pumpAndSettle();
  }

  testWidgets('offers to log in', (tester) async {
    await pumpSettings(tester);
    expect(find.text('TikTok girişi'), findsOneWidget);

    await tester.tap(find.text('TikTok\'a giriş yap'));
    await tester.pumpAndSettle();

    expect(cookies.logins, 1);
    expect(find.text('Giriş yapıldı.'), findsOneWidget);
  });

  testWidgets('a new engine is used after a restart', (tester) async {
    await updateEngine(tester, update: '2026.12.12');
    expect(find.textContaining('2026.12.12'), findsOneWidget);

    await tester.tap(find.text('Yeniden Başlat'));
    await tester.pumpAndSettle();

    expect(calls.last, 'restartApp');
  });

  testWidgets('the restart can wait', (tester) async {
    await updateEngine(tester, update: '2026.12.12');

    await tester.tap(find.text('Daha sonra'));
    await tester.pumpAndSettle();

    expect(calls, isNot(contains('restartApp')));
  });

  testWidgets('running downloads are not interrupted', (tester) async {
    await updateEngine(tester, update: '2026.12.12', downloading: true);

    await tester.tap(find.text('Yeniden Başlat'));
    await tester.pumpAndSettle();

    expect(find.textContaining('İndirme sürüyor'), findsOneWidget);
  });

  testWidgets('says so when there is nothing newer', (tester) async {
    await updateEngine(tester);

    expect(find.text('Motor zaten güncel.'), findsOneWidget);
  });

  testWidgets('a failed update is explained', (tester) async {
    await updateEngine(
      tester,
      update: PlatformException(
        code: 'PYTHON_ERROR',
        message: 'RuntimeError: [[update_failed]] timed out',
      ),
    );

    expect(find.textContaining('Motor güncellenemedi'), findsOneWidget);
    expect(find.textContaining('[['), findsNothing);
  });

  testWidgets('sounds and vibration can be switched off', (tester) async {
    await pumpSettings(tester);

    await tester.tap(find.text('Sesler'));
    await tester.tap(find.text('Titreşim'));
    await tester.pumpAndSettle();

    expect(appPreferences.value.sounds, isFalse);
    expect(appPreferences.value.haptics, isFalse);
    expect(
      tester.widgetList<Switch>(find.byType(Switch)).map((s) => s.value),
      [false, false],
    );
  });

  testWidgets('the theme can be chosen', (tester) async {
    await pumpSettings(tester);

    await tester.tap(find.text('Açık'));
    await tester.pumpAndSettle();

    expect(appPreferences.value.themeMode, ThemeMode.light);
  });

  testWidgets('the exercise can be done again', (tester) async {
    await pumpSettings(tester);

    await tester.tap(find.text('Nasıl kullanılır?'));
    await tester.pumpAndSettle();
    expect(find.text('Paylaş\'a dokunun'), findsOneWidget);
    await tester.tap(find.byTooltip('Paylaş'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('TikTok Downloader'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Devam'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Başlat (6)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Devam'));
    await tester.pumpAndSettle();

    expect(find.text('Nasıl kullanılır?'), findsOneWidget);
  });

  for (final size in const [Size(320, 480), Size(740, 360), Size(1280, 800)]) {
    testWidgets('fits ${size.width} x ${size.height} with large text',
        (tester) async {
      await pumpSettings(tester);
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearAllTestValues);

      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  }
}
