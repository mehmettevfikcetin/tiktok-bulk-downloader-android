import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path_provider/path_provider.dart';

import 'preferences.dart';
import 'safe_storage.dart';

enum CookieStatus { missing, valid, aging, expired }

class CookieService {
  static const String _kPath = 'cookie_path';
  static const String _kImportedAt = 'cookie_imported_at';
  static const String _kLoginSkipped = 'login_skipped';
  static const String _kTourSeen = 'tour_seen';

  static const MethodChannel _login =
      MethodChannel('com.tevfik.tiktok_downloader/login');

  static const int _agingDays = 7;
  static const int _expiredDays = 30;

  final FlutterSecureStorage _storage;

  CookieService({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  Future<String> _cookieDestinationPath() async {
    final docsDir = await getApplicationDocumentsDirectory();
    final cookiesDir = Directory('${docsDir.path}/cookies');
    if (!await cookiesDir.exists()) {
      await cookiesDir.create(recursive: true);
    }
    return '${cookiesDir.path}/cookies.txt';
  }

  Future<bool> importCookieFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['txt'],
      withData: false,
    );
    if (result == null || result.files.isEmpty) return false;

    final picked = result.files.single;
    final sourcePath = picked.path;
    if (sourcePath == null) return false;

    final source = File(sourcePath);
    if (!await source.exists()) return false;

    final destPath = await _cookieDestinationPath();
    final dest = File(destPath);
    if (await dest.exists()) {
      await dest.delete();
    }
    await source.copy(destPath);
    await _deletePickedCopies();
    await _remember(destPath);
    return true;
  }

  /// Opens TikTok's login page. Returns false when the user closed it without
  /// logging in.
  Future<bool> logIn() async {
    final cookies = await _login
        .invokeMethod<String>('login', {'dark': appPreferences.value.isDark});
    if (cookies == null) return false;
    final path = await _cookieDestinationPath();
    await File(path).writeAsString(_netscape(cookies));
    await _remember(path);
    return true;
  }

  /// Turns "name=value; name=value" into the format of a cookies.txt file. The
  /// 0 stands for a cookie that does not expire by itself.
  String _netscape(String cookies) {
    final file = StringBuffer('# Netscape HTTP Cookie File\n');
    for (final cookie in cookies.split('; ')) {
      final split = cookie.indexOf('=');
      if (split < 1) continue;
      final name = cookie.substring(0, split);
      final value = cookie.substring(split + 1);
      file.write('.tiktok.com\tTRUE\t/\tTRUE\t0\t$name\t$value\n');
    }
    return file.toString();
  }

  Future<void> _remember(String path) async {
    await _storage.write(key: _kPath, value: path);
    await _storage.write(
      key: _kImportedAt,
      value: DateTime.now().toIso8601String(),
    );
  }

  /// The user wants to use the app without a login.
  Future<void> skipLogin() => _storage.write(key: _kLoginSkipped, value: '1');

  /// Whether the user has logged in or chosen to go on without.
  Future<bool> isSetUp() async =>
      await getCookiePath() != null ||
      await _storage.readOrNull(_kLoginSkipped) != null;

  /// The exercise for beginners is shown once, not after every logout.
  Future<bool> isTourSeen() async =>
      await _storage.readOrNull(_kTourSeen) != null;

  Future<void> rememberTour() => _storage.write(key: _kTourSeen, value: '1');

  Future<String?> getCookiePath() async {
    final stored = await _storage.readOrNull(_kPath);
    if (stored == null) return null;
    if (!File(stored).existsSync()) return null;
    return stored;
  }

  Future<DateTime?> getImportedAt() async {
    final raw = await _storage.readOrNull(_kImportedAt);
    if (raw == null) return null;
    return DateTime.tryParse(raw);
  }

  Future<int?> getCookieAgeDays() async {
    final imported = await getImportedAt();
    if (imported == null) return null;
    return DateTime.now().difference(imported).inDays;
  }

  Future<CookieStatus> getStatus() async {
    final path = await getCookiePath();
    if (path == null) return CookieStatus.missing;
    final age = await getCookieAgeDays();
    if (age == null) return CookieStatus.missing;
    if (age < _agingDays) return CookieStatus.valid;
    if (age <= _expiredDays) return CookieStatus.aging;
    return CookieStatus.expired;
  }

  Future<void> clearCookie() async {
    final path =
        await _storage.readOrNull(_kPath) ?? await _cookieDestinationPath();
    final file = File(path);
    if (await file.exists()) {
      await file.delete();
    }
    await _deletePickedCopies();
    await _storage.delete(key: _kPath);
    await _storage.delete(key: _kImportedAt);
    await _storage.delete(key: _kLoginSkipped);
  }

  /// The file picker leaves a copy of every picked file in the app cache; for
  /// a cookie file that is a second copy of the login session.
  Future<void> _deletePickedCopies() async {
    try {
      await FilePicker.platform.clearTemporaryFiles();
    } on Exception catch (e) {
      debugPrint('could not clear picked files: $e');
    }
  }
}
