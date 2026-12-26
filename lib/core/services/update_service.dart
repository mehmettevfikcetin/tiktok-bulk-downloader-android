import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

import 'safe_storage.dart';

/// A published version of the app.
@immutable
class AppRelease {
  const AppRelease({
    required this.version,
    required this.page,
    required this.apk,
    this.size,
    this.sha256,
  });

  final String version;

  /// Where a person can read about it and download it.
  final Uri page;
  final Uri apk;
  final int? size;
  final String? sha256;
}

enum UpdateStage { none, available, downloading, installing, failed }

/// Why an update did not come about: what the user can do differs.
enum UpdateProblem { download, space, install }

/// The updates of this app.
final AppUpdates appUpdates = AppUpdates();

/// Finds new versions of the app on GitHub, downloads and installs them.
///
/// Android only accepts a version that is signed with the same key, and leaves
/// everything that the app has stored where it is. It ends the app to do that;
/// AppUpdater.kt takes care of what comes after.
class AppUpdates extends ChangeNotifier {
  AppUpdates({
    String api = const String.fromEnvironment(
      'UPDATE_API',
      defaultValue: 'https://api.github.com/repos/$_repository',
    ),
    String site = const String.fromEnvironment(
      'UPDATE_SITE',
      defaultValue: 'https://github.com/$_repository',
    ),
    FlutterSecureStorage storage = const FlutterSecureStorage(),
    Duration stall = const Duration(seconds: 30),
    List<Duration> retryAfter = const [
      Duration(seconds: 1),
      Duration(seconds: 3),
      Duration(seconds: 8),
    ],
    Duration patience = const Duration(seconds: 4),
    DateTime Function() now = DateTime.now,
  })  : _api = api,
        _site = site,
        _storage = storage,
        _stall = stall,
        _retryAfter = retryAfter,
        _patience = patience,
        _now = now;

  static const _repository = 'mehmettevfikcetin/tiktok-bulk-downloader-android';
  static const _native = MethodChannel('com.tevfik.tiktok_downloader/update');
  static const _kWanted = 'update_wanted';

  /// The app may stay open for days.
  static const _checkAgainAfter = Duration(hours: 6);

  /// How long after the tap an update may still go on by itself.
  static const _wantedFor = Duration(minutes: 10);

  final String _api;
  final String _site;
  final FlutterSecureStorage _storage;

  /// How long nothing may arrive before a connection counts as dead.
  final Duration _stall;

  /// The waits between tries that got nowhere.
  final List<Duration> _retryAfter;

  /// How long an installation may show nothing once the user is back.
  final Duration _patience;
  final DateTime Function() _now;

  AppRelease? _release;
  UpdateStage _stage = UpdateStage.none;
  UpdateProblem? _problem;
  double _progress = 0;

  DateTime? _lastCheck;
  Future<bool?>? _check;
  Future<void>? _run;
  http.Client? _connection;
  bool _cancelled = false;
  bool _disposed = false;

  /// The newer version, if there is one.
  AppRelease? get release => _release;
  UpdateStage get stage => _stage;

  /// Set when the last try [UpdateStage.failed].
  UpdateProblem? get problem => _problem;

  /// How much of it is downloaded, from 0 to 1.
  double get progress => _progress;

  // -- looking for one ------------------------------------------------------

  /// To be called when the app starts: looks for a new version, and goes on
  /// with an update that Android has interrupted by ending the app.
  Future<void> start() async {
    final wanted = await _storage.readOrNull(_kWanted);
    if (wanted != null) await _forgetWish();
    if (await check() != true || wanted == null) return;
    final since = DateTime.tryParse(wanted);
    if (since != null &&
        _now().difference(since) < _wantedFor &&
        await mayInstall()) {
      await update();
    }
  }

  /// To be called when the user comes back to the app.
  void onResumed() {
    if (_stage == UpdateStage.installing) {
      // Either the installation is about to end the app, or the user has
      // declined it.
      Timer(_patience, () async {
        if (await _askNative('isInstalling')) return;
        if (_stage == UpdateStage.installing) _show(UpdateStage.available);
      });
      return;
    }
    final last = _lastCheck;
    if (last == null || _now().difference(last) >= _checkAgainAfter) check();
  }

  /// Whether there is a newer version; null if that cannot be found out.
  Future<bool?> check() =>
      _check ??= _lookForNewer().whenComplete(() => _check = null);

  Future<bool?> _lookForNewer() async {
    final latest = await _findLatest();
    if (latest == null) return null;
    final current = (await PackageInfo.fromPlatform()).version;
    _lastCheck = _now();
    // Not while the user watches it being downloaded.
    if (_run != null || _stage == UpdateStage.installing) return true;
    final newer = _isNewer(latest.version, current);
    _release = newer ? latest : null;
    _show(newer ? UpdateStage.available : UpdateStage.none);
    return newer;
  }

  Future<AppRelease?> _findLatest() async {
    for (final ask in [_askApi, _askSite]) {
      try {
        return await ask();
      } on Exception catch (e) {
        debugPrint('looking for a new version failed: $e');
      }
    }
    return null;
  }

  /// Null if the newest release has no app in it.
  Future<AppRelease?> _askApi() async {
    final response = await http.get(
      Uri.parse('$_api/releases/latest'),
      headers: {'Accept': 'application/vnd.github+json'},
    ).timeout(const Duration(seconds: 10));
    if (response.statusCode != HttpStatus.ok) {
      throw HttpException('status ${response.statusCode}');
    }
    if (jsonDecode(response.body)
        case {
          'tag_name': final String tag,
          'html_url': final String page,
          'assets': final List<Object?> assets,
        }) {
      for (final asset in assets) {
        if (asset
            case {
              'browser_download_url': final String url,
              'size': final int size,
            } when url.endsWith('.apk')) {
          final digest = asset['digest'];
          return AppRelease(
            version: _versionOf(tag),
            page: Uri.parse(page),
            apk: Uri.parse(url),
            size: size,
            sha256: digest is String && digest.startsWith('sha256:')
                ? digest.substring(7)
                : null,
          );
        }
      }
      return null;
    }
    throw const FormatException('not a release');
  }

  /// GitHub answers only 60 questions an hour from one address, and a mobile
  /// network gives the same one to many phones. Its web page has no such limit:
  /// it leads to the newest release, whose file always has the same name (see
  /// release.yml).
  Future<AppRelease?> _askSite() async {
    final connection = http.Client();
    try {
      final request = http.Request('HEAD', Uri.parse('$_site/releases/latest'))
        ..followRedirects = false;
      final response =
          await connection.send(request).timeout(const Duration(seconds: 10));
      final page = response.headers['location'];
      final tag = page?.split('/releases/tag/').elementAtOrNull(1);
      if (tag == null) throw const FormatException('leads to no release');
      final version = _versionOf(tag);
      return AppRelease(
        version: version,
        page: Uri.parse(page!),
        apk: Uri.parse('$_site/releases/download/$tag/'
            'tiktok-bulk-downloader-arm64-v$version.apk'),
      );
    } finally {
      connection.close();
    }
  }

  static String _versionOf(String tag) =>
      tag.startsWith('v') ? tag.substring(1) : tag;

  static bool _isNewer(String version, String than) {
    final a = _numbers(version);
    final b = _numbers(than);
    for (var i = 0; i < 3; i++) {
      if (a[i] != b[i]) return a[i] > b[i];
    }
    return false;
  }

  static List<int> _numbers(String version) {
    final parts = version.split('.');
    return [
      for (var i = 0; i < 3; i++)
        i < parts.length
            ? int.tryParse(RegExp(r'\d+').stringMatch(parts[i]) ?? '') ?? 0
            : 0,
    ];
  }

  // -- the permission -------------------------------------------------------

  /// Whether Android lets the app install something. The user allows that once.
  Future<bool> mayInstall() => _askNative('mayInstall');

  Future<bool> _askNative(String question) async {
    try {
      return await _native.invokeMethod<bool>(question) ?? false;
    } on Exception catch (e) {
      debugPrint('$question failed: $e');
      return false;
    }
  }

  /// Opens the page of the Android settings where the user can allow it, and
  /// answers when they are back.
  Future<bool> askToInstall() async {
    // Some versions of Android end the app when this changes; then [start]
    // goes on.
    try {
      await _storage.write(key: _kWanted, value: _now().toIso8601String());
    } on Exception catch (e) {
      debugPrint('secure storage: $_kWanted is not kept: $e');
    }
    await Permission.requestInstallPackages.request();
    await _forgetWish();
    return mayInstall();
  }

  Future<void> _forgetWish() async {
    try {
      await _storage.delete(key: _kWanted);
    } on Exception catch (e) {
      debugPrint('secure storage: $_kWanted stays: $e');
    }
  }

  // -- updating -------------------------------------------------------------

  /// Downloads the new version and installs it, which ends the app.
  Future<void> update() {
    final release = _release;
    if (release == null) return Future.value();
    return _run ??= _update(release).whenComplete(() => _run = null);
  }

  /// Stops the download. The next one goes on from there.
  void cancel() {
    if (_stage != UpdateStage.downloading) return;
    _cancelled = true;
    _connection?.close();
  }

  Future<void> _update(AppRelease release) async {
    _cancelled = false;
    _progress = 0;
    _show(UpdateStage.downloading);
    try {
      final file = await _download(release);
      if (_cancelled) throw const _Cancelled();
      _show(UpdateStage.installing);
      await _native.invokeMethod<void>('install', {'path': file.path});
    } on _Cancelled {
      _show(UpdateStage.available);
    } on Exception catch (e) {
      debugPrint('updating failed: $e');
      _show(UpdateStage.failed, switch (e) {
        PlatformException() || MissingPluginException() => UpdateProblem.install,
        // "No space left on device"
        FileSystemException(osError: OSError(errorCode: 28)) =>
          UpdateProblem.space,
        _ => UpdateProblem.download,
      });
    }
  }

  Future<File> _download(AppRelease release) async {
    final cache = await getTemporaryDirectory();
    final folder = await Directory('${cache.path}/update').create();
    // This name is only for a file that is whole.
    final name = '${release.version}.apk';
    final file = File('${folder.path}/$name');
    final part = File('${folder.path}/$name.part');
    await for (final other in folder.list()) {
      if (!other.uri.pathSegments.last.startsWith(name)) {
        await other.delete(recursive: true);
      }
    }
    if (await file.exists()) return file;

    var tries = 0;
    var spoiled = false;
    while (true) {
      final before = await _length(part);
      try {
        await _fetch(release, part, before);
        if (await _isWhole(part, release)) return part.rename(file.path);
        await part.delete();
        // Once can be bad luck. More often would only cost the user's data.
        if (spoiled) throw const _Spoiled();
        spoiled = true;
      } on _Spoiled {
        rethrow;
      } on FileSystemException {
        rethrow;
      } on Exception catch (e) {
        if (_cancelled) throw const _Cancelled();
        debugPrint('the download broke off: $e');
        // As long as it gets on, a bad connection is only slow.
        if (await _length(part) > before) tries = 0;
        if (tries == _retryAfter.length) rethrow;
        await Future<void>.delayed(_retryAfter[tries++]);
        if (_cancelled) throw const _Cancelled();
      }
    }
  }

  /// Adds to [part], which has [have] bytes, what is missing.
  Future<void> _fetch(AppRelease release, File part, int have) async {
    if (have > 0 && have == release.size) return;
    final connection = _connection = http.Client();
    try {
      final request = http.Request('GET', release.apk);
      if (have > 0) request.headers['Range'] = 'bytes=$have-';
      final response = await connection.send(request).timeout(_stall);
      if (response.statusCode == HttpStatus.requestedRangeNotSatisfiable) {
        await part.delete();
      }
      final goesOn = response.statusCode == HttpStatus.partialContent;
      if (!goesOn && response.statusCode != HttpStatus.ok) {
        throw HttpException('status ${response.statusCode}');
      }
      var received = goesOn ? have : 0;
      final rest = response.contentLength;
      final total = release.size ?? (rest == null ? null : received + rest);
      final out =
          await part.open(mode: goesOn ? FileMode.append : FileMode.write);
      try {
        await for (final chunk in response.stream.timeout(_stall)) {
          await out.writeFrom(chunk);
          received += chunk.length;
          if (total != null) _showProgress(received / total);
        }
      } finally {
        await out.close();
      }
      if (total != null && received < total) {
        throw HttpException('only $received of $total bytes came');
      }
    } finally {
      connection.close();
      _connection = null;
    }
  }

  static Future<int> _length(File file) async =>
      await file.exists() ? file.length() : 0;

  /// Without a digest it is left to Android, which refuses an app whose
  /// signature does not fit its content.
  static Future<bool> _isWhole(File file, AppRelease release) async {
    if (release.sha256 == null) return true;
    final digest = await sha256.bind(file.openRead()).first;
    return digest.toString() == release.sha256;
  }

  void _show(UpdateStage stage, [UpdateProblem? problem]) {
    _stage = stage;
    _problem = problem;
    _notify();
  }

  void _showProgress(double progress) {
    // A phone cannot show more than that, and a download has thousands of parts.
    if ((progress * 100).floor() == (_progress * 100).floor()) return;
    _progress = progress;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _connection?.close();
    super.dispose();
  }
}

class _Cancelled implements Exception {
  const _Cancelled();
}

/// The file is not the one that was published.
class _Spoiled implements Exception {
  const _Spoiled();
}
