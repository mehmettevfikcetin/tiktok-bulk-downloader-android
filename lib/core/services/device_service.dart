import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'preferences.dart';

/// Moments that can be heard and felt. The native side (Cues.kt) knows how each
/// one sounds; a phone on silent stays silent.
enum Cue {
  /// A video was ticked, and the opposite.
  select,
  deselect,

  /// The videos behind a link are there.
  found,

  /// Downloading begins.
  start,

  /// Everything is saved.
  done,

  /// Something did not work.
  problem,
}

const _channel = MethodChannel('com.tevfik.tiktok_downloader/device');

Future<void> playCue(Cue cue) async {
  final preferences = appPreferences.value;
  if (!preferences.sounds && !preferences.haptics) return;
  await _ask('play', {
    'cue': cue.name,
    'sound': preferences.sounds,
    'haptic': preferences.haptics,
  });
}

/// Shows a saved video or photo in the user's own player. False when it is not
/// there any more, or nothing can show it.
Future<bool> openVideo(String id) => _ask('openVideo', {'id': id});

/// Shows the folder with everything that was saved.
Future<bool> openDownloads() => _ask('openDownloads');

/// These are extras: nothing may fail because one of them does.
Future<bool> _ask(String method, [Object? arguments]) async {
  try {
    return await _channel.invokeMethod<bool>(method, arguments) ?? false;
  } on PlatformException catch (e) {
    debugPrint('$method failed: $e');
  } on MissingPluginException catch (e) {
    debugPrint('$method failed: $e');
  }
  return false;
}
