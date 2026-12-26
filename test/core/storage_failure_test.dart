import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tiktok_downloader/core/services/cookie_service.dart';
import 'package:tiktok_downloader/core/services/locale_controller.dart';

const _storageChannel =
    MethodChannel('plugins.it_nomads.com/flutter_secure_storage');
const _loginChannel = MethodChannel('com.tevfik.tiktok_downloader/login');
const _pathChannel = MethodChannel('plugins.flutter.io/path_provider');

class _FakePicker extends FilePicker {
  _FakePicker(this.picked);

  final File picked;

  @override
  Future<FilePickerResult?> pickFiles({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    bool allowCompression = true,
    int compressionQuality = 30,
    bool allowMultiple = false,
    bool withData = false,
    bool withReadStream = false,
    bool lockParentWindow = false,
    bool readSequential = false,
  }) async {
    return FilePickerResult([
      PlatformFile(name: 'cookies.txt', size: 1, path: picked.path),
    ]);
  }

  /// The real plugin wipes the cache folder it copied the picked file into.
  @override
  Future<bool?> clearTemporaryFiles() async {
    if (picked.existsSync()) picked.deleteSync();
    return true;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  late Directory dir;
  late Map<String, String> stored;
  late bool storageBroken;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('cookie_test');
    stored = {};
    storageBroken = false;
    messenger.setMockMethodCallHandler(_pathChannel, (_) async => dir.path);
    messenger.setMockMethodCallHandler(_storageChannel, (call) async {
      final args = call.arguments as Map;
      final key = args['key'] as String?;
      switch (call.method) {
        case 'read':
          // What Android does when the Keystore key behind the data is gone.
          if (storageBroken) {
            throw PlatformException(code: 'Exception encountered');
          }
          return stored[key];
        case 'write':
          stored[key!] = args['value'] as String;
        case 'delete':
          stored.remove(key);
      }
      return null;
    });
  });

  tearDown(() {
    messenger.setMockMethodCallHandler(_pathChannel, null);
    messenger.setMockMethodCallHandler(_storageChannel, null);
    dir.deleteSync(recursive: true);
  });

  File importedCookie() => File('${dir.path}/cookies/cookies.txt');

  Future<CookieService> importCookie() async {
    final picked = File('${dir.path}/picked.txt')..writeAsStringSync('session');
    FilePicker.platform = _FakePicker(picked);
    final service = CookieService();
    expect(await service.importCookieFile(), isTrue);
    return service;
  }

  group('unreadable secure storage', () {
    test('the app still starts, in the default language', () async {
      storageBroken = true;
      appLocale.value = kEnglishLocale;

      await LocaleController().loadInitial();

      expect(appLocale.value, kDefaultLocale);
    });

    test('cookies count as missing instead of throwing', () async {
      storageBroken = true;

      expect(await CookieService().getStatus(), CookieStatus.missing);
    });

    test('clearing still deletes the cookie file', () async {
      final service = await importCookie();
      storageBroken = true;

      await service.clearCookie();

      expect(importedCookie().existsSync(), isFalse);
    });
  });

  test('importing leaves no second copy of the cookie behind', () async {
    await importCookie();

    expect(importedCookie().readAsStringSync(), 'session');
    expect(File('${dir.path}/picked.txt').existsSync(), isFalse);
  });

  group('logging in inside the app', () {
    void answer(String? cookies) => messenger.setMockMethodCallHandler(
        _loginChannel, (_) async => cookies);

    tearDown(() => messenger.setMockMethodCallHandler(_loginChannel, null));

    test('keeps the session in the form that yt-dlp reads', () async {
      answer('ttwid=1%7Ca=b; sessionid=abc');

      expect(await CookieService().logIn(), isTrue);

      expect(
        importedCookie().readAsStringSync(),
        '# Netscape HTTP Cookie File\n'
        '.tiktok.com\tTRUE\t/\tTRUE\t0\tttwid\t1%7Ca=b\n'
        '.tiktok.com\tTRUE\t/\tTRUE\t0\tsessionid\tabc\n',
      );
      expect(await CookieService().getStatus(), CookieStatus.valid);
    });

    test('changes nothing when the page is closed', () async {
      final service = await importCookie();
      answer(null);

      expect(await service.logIn(), isFalse);

      expect(importedCookie().readAsStringSync(), 'session');
    });
  });

  group('the start screen', () {
    test('is shown until the user logs in or goes on without', () async {
      expect(await CookieService().isSetUp(), isFalse);

      await CookieService().skipLogin();

      expect(await CookieService().isSetUp(), isTrue);
      expect(await CookieService().getStatus(), CookieStatus.missing);
    });

    test('is not shown to users who have a cookie file', () async {
      final service = await importCookie();

      expect(await service.isSetUp(), isTrue);
    });

    test('comes back when the login is cleared', () async {
      final service = await importCookie();
      await service.skipLogin();

      await service.clearCookie();

      expect(await service.isSetUp(), isFalse);
    });
  });

  test('clearing also removes a copy left by an older version', () async {
    final service = await importCookie();
    File('${dir.path}/picked.txt').writeAsStringSync('session');

    await service.clearCookie();

    expect(importedCookie().existsSync(), isFalse);
    expect(File('${dir.path}/picked.txt').existsSync(), isFalse);
  });
}
