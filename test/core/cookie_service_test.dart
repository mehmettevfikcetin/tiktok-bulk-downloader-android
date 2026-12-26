import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tiktok_downloader/core/services/cookie_service.dart';
import 'package:tiktok_downloader/core/services/preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  test('remembers that the exercise was seen', () async {
    expect(await CookieService().isTourSeen(), isFalse);

    await CookieService().rememberTour();

    expect(await CookieService().isTourSeen(), isTrue);
  });

  test('the login page has the colours of the app', () async {
    final asked = <Object?>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('com.tevfik.tiktok_downloader/login'),
      (call) async {
        asked.add(call.arguments);
        return null;
      },
    );

    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      appPreferences.value = Preferences(themeMode: mode);
      await CookieService().logIn();
    }

    expect(asked, [
      {'dark': false},
      {'dark': true},
    ]);
  });
}
