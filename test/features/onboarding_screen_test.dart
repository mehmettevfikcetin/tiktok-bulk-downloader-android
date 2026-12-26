import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tiktok_downloader/core/services/cookie_service.dart';
import 'package:tiktok_downloader/features/onboarding/onboarding_screen.dart';
import 'package:tiktok_downloader/l10n/app_localizations.dart';

class _Cookies extends CookieService {
  bool loggedIn = false;
  bool skipped = false;

  /// Whether the exercise was seen before.
  bool tourSeen = false;

  /// What the user does on the login page.
  bool logsIn = true;

  @override
  Future<bool> logIn() async => loggedIn = logsIn;
  @override
  Future<void> skipLogin() async => skipped = true;
  @override
  Future<bool> isTourSeen() async => tourSeen;
  @override
  Future<void> rememberTour() async => tourSeen = true;
}

void main() {
  late _Cookies cookies;
  late int completed;

  setUp(() {
    cookies = _Cookies();
    completed = 0;
  });

  Future<void> pump(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('tr'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: OnboardingScreen(
          cookieService: cookies,
          onCompleted: () => completed++,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Opens the screen where it asks for the login.
  Future<void> pumpLogin(WidgetTester tester) async {
    cookies.tourSeen = true;
    await pump(tester);
  }

  testWidgets('goes on after a login', (tester) async {
    await pumpLogin(tester);

    await tester.tap(find.text('TikTok\'a giriş yap'));
    await tester.pumpAndSettle();

    expect((cookies.loggedIn, completed), (true, 1));
  });

  testWidgets('stays when the login page is closed', (tester) async {
    cookies.logsIn = false;
    await pumpLogin(tester);

    await tester.tap(find.text('TikTok\'a giriş yap'));
    await tester.pumpAndSettle();

    expect(completed, 0);
    expect(find.text('TikTok\'a giriş yap'), findsOneWidget);
  });

  testWidgets('goes on without a login', (tester) async {
    await pumpLogin(tester);

    await tester.tap(find.text('Girişsiz devam et'));
    await tester.pumpAndSettle();

    expect((cookies.skipped, completed), (true, 1));
  });

  testWidgets('still offers the cookie file, out of the way', (tester) async {
    await pumpLogin(tester);
    expect(find.text('Çerez Dosyasını İçe Aktar'), findsNothing);

    await tester.ensureVisible(find.textContaining('cookies.txt'));
    await tester.tap(find.textContaining('cookies.txt'));
    await tester.pumpAndSettle();

    expect(find.text('Çerez Dosyasını İçe Aktar'), findsOneWidget);
  });

  testWidgets('the exercise can be skipped, and does not come back',
      (tester) async {
    await pump(tester);
    expect(find.text('TikTok\'a giriş yap'), findsNothing);

    await tester.tap(find.text('Atla'));
    await tester.pumpAndSettle();

    expect(find.text('TikTok\'a giriş yap'), findsOneWidget);
    expect(cookies.tourSeen, isTrue);
  });

  group('the exercise', () {
    /// Shares a video, as in TikTok.
    Future<void> share(WidgetTester tester) async {
      await tester.tap(find.byTooltip('Paylaş'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('TikTok Downloader'));
      await tester.pumpAndSettle();
    }

    Future<void> goOn(WidgetTester tester) async {
      await tester.tap(find.text('Devam'));
      await tester.pumpAndSettle();
    }

    testWidgets('is done by hand and leads to the login', (tester) async {
      await pump(tester);
      expect(find.text('Paylaş\'a dokunun'), findsOneWidget);
      await share(tester);
      expect(find.text('Bağlantı geldi'), findsOneWidget);
      await goOn(tester);

      expect(find.text('İstediklerinizi seçin'), findsOneWidget);
      expect(find.text('Başlat (6)'), findsOneWidget);
      await tester.tap(find.byType(Checkbox).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Başlat (5)'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 900));
      expect(find.text('Kapaklar renkleniyor'), findsOneWidget);
      expect(find.textContaining('%'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.text('Hepsi bu kadar'), findsOneWidget);
      expect(find.text('Kaydedildi'), findsNWidgets(5));

      await goOn(tester);
      expect(find.text('TikTok\'a giriş yap'), findsOneWidget);
      expect(cookies.tourSeen, isTrue);
    });

    testWidgets('sounds like the real thing', (tester) async {
      final cues = <Object?>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('com.tevfik.tiktok_downloader/device'),
        (call) async {
          cues.add((call.arguments as Map)['cue']);
          return true;
        },
      );
      await pump(tester);
      await share(tester);
      await goOn(tester);
      await tester.tap(find.byType(Checkbox).first);
      await tester.tap(find.text('Başlat (6)'));
      await tester.pumpAndSettle();

      expect(cues, ['found', 'deselect', 'start', 'done']);
    });

    testWidgets('can be left at any time', (tester) async {
      await pump(tester);
      await share(tester);
      await goOn(tester);
      await tester.tap(find.text('Başlat (6)'));
      await tester.pump(const Duration(milliseconds: 300));

      await tester.tap(find.text('Atla'));
      await tester.pumpAndSettle();

      expect(find.text('TikTok\'a giriş yap'), findsOneWidget);
    });
  });

  group('fits', () {
    const sizes = {
      'a small old phone': Size(320, 480),
      'a phone': Size(360, 740),
      'a phone on its side': Size(740, 360),
      'a small tablet': Size(600, 960),
      'a big tablet': Size(1280, 800),
    };
    for (final MapEntry(key: name, value: size) in sizes.entries) {
      for (final textScale in [1.0, 2.0]) {
        testWidgets('$name with text at $textScale', (tester) async {
          tester.view.devicePixelRatio = 1;
          tester.view.physicalSize = size;
          tester.platformDispatcher.textScaleFactorTestValue = textScale;
          addTearDown(tester.view.reset);
          addTearDown(tester.platformDispatcher.clearAllTestValues);

          Future<void> tap(Finder finder) async {
            await tester.ensureVisible(finder);
            await tester.pumpAndSettle();
            await tester.tap(finder);
            await tester.pumpAndSettle();
          }

          await pump(tester);
          await tap(find.byTooltip('Paylaş'));
          await tap(find.text('TikTok Downloader'));
          await tap(find.text('Devam'));
          await tap(find.text('Başlat (6)'));
          await tap(find.text('Devam'));
          await tap(find.textContaining('cookies.txt'));
          await tap(find.text('Çerez Dosyasını İçe Aktar'));
        });
      }
    }
  });
}
