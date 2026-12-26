import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'safe_storage.dart';

/// How the app looks and answers to a touch.
@immutable
class Preferences {
  const Preferences({
    this.themeMode = ThemeMode.system,
    this.sounds = true,
    this.haptics = true,
  });

  final ThemeMode themeMode;
  final bool sounds;
  final bool haptics;

  /// Whether that makes the app dark at the moment.
  bool get isDark => switch (themeMode) {
        ThemeMode.dark => true,
        ThemeMode.light => false,
        ThemeMode.system =>
          PlatformDispatcher.instance.platformBrightness == Brightness.dark,
      };

  Preferences copyWith({ThemeMode? themeMode, bool? sounds, bool? haptics}) =>
      Preferences(
        themeMode: themeMode ?? this.themeMode,
        sounds: sounds ?? this.sounds,
        haptics: haptics ?? this.haptics,
      );
}

final ValueNotifier<Preferences> appPreferences =
    ValueNotifier(const Preferences());

class PreferencesController {
  PreferencesController({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  static const _native =
      MethodChannel('com.tevfik.tiktok_downloader/locale_prefs');

  static const _kThemeMode = 'theme_mode';
  static const _kSounds = 'sounds';
  static const _kHaptics = 'haptics';

  final FlutterSecureStorage _storage;

  Future<void> loadInitial() async {
    final themeMode = await _storage.readOrNull(_kThemeMode);
    final sounds = await _storage.readOrNull(_kSounds);
    final haptics = await _storage.readOrNull(_kHaptics);
    appPreferences.value = Preferences(
      themeMode: ThemeMode.values.asNameMap()[themeMode] ?? ThemeMode.system,
      sounds: sounds != 'false',
      haptics: haptics != 'false',
    );
    await _tellNative();
  }

  Future<void> setThemeMode(ThemeMode mode) {
    appPreferences.value = appPreferences.value.copyWith(themeMode: mode);
    return _storage.write(key: _kThemeMode, value: mode.name);
  }

  Future<void> setSounds(bool on) async {
    appPreferences.value = appPreferences.value.copyWith(sounds: on);
    await _tellNative();
    await _storage.write(key: _kSounds, value: '$on');
  }

  /// The notifications come from there, also while the app is closed.
  Future<void> _tellNative() async {
    try {
      await _native.invokeMethod<void>('setFeedback', {
        'sounds': appPreferences.value.sounds,
        'haptics': appPreferences.value.haptics,
      });
    } on Exception catch (e) {
      debugPrint('setFeedback failed: $e');
    }
  }

  Future<void> setHaptics(bool on) async {
    appPreferences.value = appPreferences.value.copyWith(haptics: on);
    await _tellNative();
    await _storage.write(key: _kHaptics, value: '$on');
  }
}
