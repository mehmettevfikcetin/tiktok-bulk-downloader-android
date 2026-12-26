import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/download_progress_event.dart';
import '../models/saved_queue.dart';
import '../models/tiktok_video.dart';

class PythonService {
  static const MethodChannel _channel =
      MethodChannel('com.tevfik.tiktok_downloader/python');

  static const EventChannel _progressChannel =
      EventChannel('com.tevfik.tiktok_downloader/link_progress');

  static const EventChannel _downloadProgressChannel =
      EventChannel('com.tevfik.tiktok_downloader/download_progress');

  /// How many videos of a list were found so far, beginning with 0; or -1 while
  /// a newer yt-dlp is being looked for, after which it begins again.
  Stream<int> get linkProgressStream =>
      _progressChannel.receiveBroadcastStream().cast<int>();

  Stream<DownloadProgressEvent> get downloadProgressStream =>
      _downloadProgressChannel
          .receiveBroadcastStream()
          .map((event) =>
              DownloadProgressEvent.fromMap(event as Map<dynamic, dynamic>));

  Future<String> getYtdlpVersion() async {
    final result = await _channel.invokeMethod<String>('getYtdlpVersion');
    if (result == null) {
      throw StateError('Python returned null version');
    }
    return result;
  }

  /// Downloads the latest yt-dlp, which is used after [restartApp]. Returns its
  /// version, or null when there is nothing newer.
  Future<String?> updateEngine() =>
      _channel.invokeMethod<String>('updateEngine');

  /// Fails with the code `BUSY` while downloads are running.
  Future<void> restartApp() => _channel.invokeMethod<void>('restartApp');

  Future<void> setCookiePath(String path) async {
    await _channel.invokeMethod<void>('setCookiePath', {'path': path});
  }

  /// Fetches a list. It is kept on disk as the new queue.
  Future<List<TikTokVideo>> fetchLinks(String url) async {
    final json = await _channel.invokeMethod<String>('fetchLinks', {
      'url': url,
    });
    if (json == null) {
      throw StateError('fetchLinks returned null');
    }
    return [
      for (final video in jsonDecode(json) as List)
        TikTokVideo.fromMap(video as Map<String, dynamic>),
    ];
  }

  /// The queue as it is on disk. When the app is [opening], one that is over and
  /// was shown before is dropped.
  Future<SavedQueue> loadQueue({bool opening = false}) async {
    final answer = await _channel
        .invokeMapMethod<String, Object?>('loadQueue', {'opening': opening});
    if (answer == null) {
      throw StateError('loadQueue returned null');
    }
    return SavedQueue.fromJson(
      answer['queue']! as String,
      running: answer['running']! as bool,
    );
  }

  /// Downloads the videos of the list that have these [ids], their pictures with
  /// [quality] lines at most.
  Future<void> startDownloads(List<String> ids, {int? quality}) =>
      _channel.invokeMethod<void>(
        'startDownloads',
        {'ids': ids, 'quality': quality},
      );

  Future<void> resumeDownloads() =>
      _channel.invokeMethod<void>('resumeDownloads');

  Future<void> retryFailedDownloads() =>
      _channel.invokeMethod<void>('retryFailedDownloads');

  Future<void> retryDownload(String videoId) =>
      _channel.invokeMethod<void>('retryDownload', {'id': videoId});

  Future<void> pauseDownloads() =>
      _channel.invokeMethod<void>('pauseDownloads');

  Future<void> cancelDownloads() =>
      _channel.invokeMethod<void>('cancelDownloads');

  /// Drops the list. The saved files stay.
  Future<void> clearQueue() => _channel.invokeMethod<void>('clearQueue');
}
