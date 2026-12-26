import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tiktok_downloader/core/services/device_service.dart';
import 'package:tiktok_downloader/core/services/preferences.dart';

const _device = MethodChannel('com.tevfik.tiktok_downloader/device');

void main() {
  final messenger =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
  late List<MethodCall> calls;

  setUp(() {
    calls = [];
    appPreferences.value = const Preferences();
    messenger.setMockMethodCallHandler(_device, (call) async {
      calls.add(call);
      return null;
    });
  });

  test('a cue is heard and felt', () async {
    await playCue(Cue.done);

    expect(calls.single.method, 'play');
    expect(calls.single.arguments,
        {'cue': 'done', 'sound': true, 'haptic': true});
  });

  test('a cue leaves out what is switched off', () async {
    appPreferences.value = const Preferences(sounds: false);
    await playCue(Cue.select);
    expect(calls.single.arguments,
        {'cue': 'select', 'sound': false, 'haptic': true});

    calls.clear();
    appPreferences.value = const Preferences(sounds: false, haptics: false);
    await playCue(Cue.select);
    expect(calls, isEmpty);
  });

  test('a device that cannot play it does not stop anything', () async {
    messenger.setMockMethodCallHandler(_device,
        (_) async => throw PlatformException(code: 'error', message: 'x'));
    await playCue(Cue.done);

    messenger.setMockMethodCallHandler(_device, null);
    await playCue(Cue.done);
    expect(await openVideo('1'), isFalse);
    expect(await openDownloads(), isFalse);
  });

  test('opens a saved video by its id', () async {
    messenger.setMockMethodCallHandler(_device, (call) async {
      calls.add(call);
      return true;
    });

    expect(await openVideo('75'), isTrue);

    expect(calls.single.method, 'openVideo');
    expect(calls.single.arguments, {'id': '75'});
  });
}
