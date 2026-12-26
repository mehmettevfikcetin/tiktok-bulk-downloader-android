import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tiktok_downloader/core/services/preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    appPreferences.value = const Preferences();
  });

  test('follow the phone and give feedback until something is chosen',
      () async {
    await PreferencesController().loadInitial();

    expect(appPreferences.value.themeMode, ThemeMode.system);
    expect(appPreferences.value.sounds, isTrue);
    expect(appPreferences.value.haptics, isTrue);
  });

  test('are kept', () async {
    final controller = PreferencesController();
    await controller.setThemeMode(ThemeMode.light);
    await controller.setSounds(false);
    await controller.setHaptics(false);
    appPreferences.value = const Preferences();

    await controller.loadInitial();

    expect(appPreferences.value.themeMode, ThemeMode.light);
    expect(appPreferences.value.sounds, isFalse);
    expect(appPreferences.value.haptics, isFalse);
  });

  test('changing one leaves the others', () async {
    final controller = PreferencesController();
    await controller.setSounds(false);

    await controller.setThemeMode(ThemeMode.dark);

    expect(appPreferences.value.sounds, isFalse);
    expect(appPreferences.value.haptics, isTrue);
  });

  test('the notifications are told about both', () async {
    final told = <Object?>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('com.tevfik.tiktok_downloader/locale_prefs'),
      (call) async {
        final MethodCall(:method, :arguments) = call;
        if (method == 'setFeedback') {
          told.add((arguments['sounds'], arguments['haptics']));
        }
        return null;
      },
    );
    final controller = PreferencesController();

    await controller.loadInitial();
    await controller.setSounds(false);
    await controller.setHaptics(false);

    expect(told, [(true, true), (false, true), (false, false)]);
  });
}
