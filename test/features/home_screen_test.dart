import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tiktok_downloader/core/services/cookie_service.dart';
import 'package:tiktok_downloader/features/home/home_screen.dart';
import 'package:tiktok_downloader/features/home/widgets/queue_panel.dart';
import 'package:tiktok_downloader/l10n/app_localizations.dart';

const _python = MethodChannel('com.tevfik.tiktok_downloader/python');
const _downloads = EventChannel('com.tevfik.tiktok_downloader/download_progress');
const _links = EventChannel('com.tevfik.tiktok_downloader/link_progress');
const _shared = EventChannel('com.tevfik.tiktok_downloader/shared_text');
const _permissions = MethodChannel('flutter.baseflow.com/permissions/methods');
const _device = MethodChannel('com.tevfik.tiktok_downloader/device');

// How permission_handler names permissions and answers.
const _storage = 15;
const _denied = 0;
const _granted = 1;

class _Cookies extends CookieService {
  var status = CookieStatus.valid;

  /// When set, the storage takes until it completes.
  Completer<void>? reading;

  @override
  Future<CookieStatus> getStatus() async {
    await reading?.future;
    return status;
  }

  @override
  Future<int?> getCookieAgeDays() async => 1;
  @override
  Future<String?> getCookiePath() async =>
      status == CookieStatus.missing ? null : '/cookies.txt';
  @override
  Future<bool> logIn() async {
    status = CookieStatus.valid;
    return true;
  }
}

Map<String, Object?> _video(String id) =>
    {
      'id': id,
      'title': 'video $id',
      'url': 'https://www.tiktok.com/@a/video/$id',
      'thumbnail': '',
      'duration': 5,
    };

void main() {
  late List<Map<String, Object?>> nextFetch;
  PlatformException? fetchError;
  late MockStreamHandlerEventSink downloadEvents;
  late MockStreamHandlerEventSink linkEvents;
  late MockStreamHandlerEventSink sharedTexts;
  late _Cookies cookies;

  /// Whether each look at the saved list was the first one of the app.
  late List<bool> opened;

  /// Whether Python knows where the login is kept.
  late bool loginKnown;

  /// Shared before the app was open.
  String? sharedAtStart;

  /// When set, fetching takes until it completes.
  Completer<void>? fetching;

  /// What the clipboard has.
  String? clipboard;

  /// Whether the app may save files, and whether the user lets it.
  late bool canSave;
  late bool allowsSaving;

  /// Whether the saved files can be opened.
  late bool canOpen;

  /// Sounds, and what was opened.
  late List<String> device;

  /// What the native side keeps on disk, and what it was asked to do.
  late Map<String, Object?> saved;
  late bool running;
  late List<String> calls;

  void save(
    List<Map<String, Object?>> videos, {
    int waiting = 0,
    String? stopReason,
  }) =>
      saved = {'videos': videos, 'waiting': waiting, 'stopReason': stopReason};

  setUp(() {
    fetchError = null;
    fetching = null;
    sharedAtStart = null;
    loginKnown = false;
    cookies = _Cookies();
    running = false;
    clipboard = null;
    canSave = allowsSaving = canOpen = true;
    device = [];
    calls = [];
    opened = [];
    save([]);
  });

  Future<void> pumpHome(WidgetTester tester) async {
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(_python, (call) async {
      switch (call.method) {
        case 'setCookiePath':
          loginKnown = true;
        case 'fetchLinks':
          calls.add('fetch ${(call.arguments as Map)['url']}');
          await fetching?.future;
          if (fetchError != null) throw fetchError!;
          save(nextFetch);
          return jsonEncode(nextFetch);
        case 'loadQueue':
          opened.add((call.arguments as Map)['opening'] as bool);
          return {'running': running, 'queue': jsonEncode(saved)};
        case 'startDownloads':
          if (!canSave) throw PlatformException(code: 'NO_STORAGE');
          running = true;
          final arguments = call.arguments as Map;
          calls.add([
            'start ${(arguments['ids'] as List).join(',')}',
            if (arguments['quality'] != null) 'in ${arguments['quality']}',
          ].join(' '));
        case 'resumeDownloads' || 'retryFailedDownloads':
          running = true;
          calls.add(call.method);
        case 'clearQueue':
          calls.add(call.method);
          save([]);
        case 'retryDownload' || 'pauseDownloads' || 'cancelDownloads':
          calls.add(call.method);
      }
      return null;
    });
    messenger.setMockMethodCallHandler(_permissions, (call) async {
      return {
        for (final permission in (call.arguments as List).cast<int>())
          permission: permission != _storage || (canSave = allowsSaving)
              ? _granted
              : _denied,
      };
    });
    messenger.setMockMethodCallHandler(_device, (call) async {
      final arguments = call.arguments as Map?;
      device.add([
        call.method,
        ...?arguments?.entries
            .where((entry) => const {'cue', 'id'}.contains(entry.key))
            .map((entry) => entry.value),
      ].join(' '));
      return canOpen;
    });
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      return switch (call.method) {
        'Clipboard.getData' when clipboard != null => {'text': clipboard},
        _ => null,
      };
    });
    messenger.setMockStreamHandler(
      _downloads,
      MockStreamHandler.inline(onListen: (_, sink) {
        downloadEvents = sink;
      }),
    );
    messenger.setMockStreamHandler(
      _links,
      MockStreamHandler.inline(onListen: (_, sink) {
        linkEvents = sink;
      }),
    );
    messenger.setMockStreamHandler(
      _shared,
      MockStreamHandler.inline(onListen: (_, sink) {
        sharedTexts = sink;
        if (sharedAtStart != null) sink.success(sharedAtStart);
      }),
    );
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('tr'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: HomeScreen(cookieService: cookies),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> fetch(
    WidgetTester tester, {
    String link = 'https://www.tiktok.com/@a/collection/b-1',
  }) async {
    await tester.enterText(find.byType(TextField), link);
    await tester.tap(find.text('Bağlantıları Getir'));
    await tester.pumpAndSettle();
  }

  Future<void> chooseQuality(WidgetTester tester, String quality) async {
    await tester.tap(find.byKey(const Key('quality')));
    await tester.pumpAndSettle();
    // On a small screen the last ones are further down.
    final choice = find.widgetWithText(ListTile, quality);
    await tester.scrollUntilVisible(choice, 60,
        scrollable: find.byType(Scrollable).last);
    await tester.ensureVisible(choice);
    await tester.pumpAndSettle();
    await tester.tap(choice);
    await tester.pumpAndSettle();
  }

  /// The queue ends and leaves [saved] behind.
  Future<void> finish(
    WidgetTester tester, {
    int completed = 0,
    int errors = 0,
    int cancelled = 0,
  }) async {
    running = false;
    downloadEvents.success({
      'videoId': '',
      'status': 'queue_finished',
      'completed': completed,
      'errors': errors,
      'cancelled': cancelled,
    });
    await tester.pumpAndSettle();
  }

  testWidgets('shows how many videos were fetched', (tester) async {
    await pumpHome(tester);
    nextFetch = [_video('1'), _video('2')];

    await fetch(tester);

    expect(find.text('2 video alındı'), findsOneWidget);
  });

  testWidgets('says how to download many at once, only for TikTok',
      (tester) async {
    await pumpHome(tester);

    for (final (link, helps) in [
      ('https://vm.tiktok.com/ZM1/', true),
      ('https://youtu.be/a', false),
    ]) {
      nextFetch = [
        {..._video('1'), 'single': true},
      ];
      await fetch(tester, link: link);

      expect(find.textContaining('tek bir gönderiye ait'),
          helps ? findsOneWidget : findsNothing,
          reason: link);
    }
  });

  testWidgets('a new list does not inherit the counters of the last one',
      (tester) async {
    await pumpHome(tester);
    nextFetch = [_video('1'), _video('2')];
    await fetch(tester);
    await tester.tap(find.text('Başlat (2)'));
    await tester.pumpAndSettle();
    save([
      for (final id in ['1', '2']) {..._video(id), 'status': 'completed'},
    ]);
    await finish(tester);
    expect(find.text('2/2'), findsOneWidget);

    nextFetch = [_video('3')];
    await fetch(tester);

    expect(find.text('2/1'), findsNothing);
    expect(find.text('1 video alındı'), findsOneWidget);
  });

  testWidgets('explains why the queue stopped and offers to continue',
      (tester) async {
    await pumpHome(tester);
    nextFetch = [_video('1'), _video('2')];
    await fetch(tester);
    await tester.tap(find.text('Başlat (2)'));
    await tester.pumpAndSettle();
    save(
      [
        {..._video('1'), 'status': 'error', 'error': '[[rejected]] 403'},
        _video('2'),
      ],
      waiting: 1,
      stopReason: 'rejected',
    );
    await finish(tester);
    expect(find.textContaining('TikTok isteği reddetti'), findsOneWidget);

    save(nextFetch, waiting: 2);
    await tester.tap(find.text('Devam Et'));
    await tester.pumpAndSettle();

    expect(calls.skip(1), ['start 1,2', 'resumeDownloads']);
    expect(find.text('Devam Et'), findsNothing);
    expect(find.textContaining('TikTok isteği reddetti'), findsNothing);
  });

  testWidgets('goes on with the unfinished list when the app is opened again',
      (tester) async {
    save([
      {..._video('1'), 'status': 'completed'},
      _video('2'),
    ], waiting: 1);

    await pumpHome(tester);

    expect(find.text('video 1'), findsOneWidget);
    expect(find.text('Kaydedildi'), findsOneWidget);
    expect(find.text('1/2'), findsOneWidget);

    await tester.tap(find.text('Devam Et'));
    await tester.pumpAndSettle();
    expect(calls, ['resumeDownloads']);
  });

  testWidgets('only the first look at the list may drop one that is over',
      (tester) async {
    await pumpHome(tester);
    nextFetch = [_video('1')];
    await fetch(tester);
    await tester.tap(find.text('Başlat (1)'));
    await tester.pumpAndSettle();
    await finish(tester, completed: 1);

    expect(opened.first, isTrue);
    expect(opened.skip(1), isNotEmpty);
    expect(opened.skip(1), everyElement(isFalse));
  });

  group('the list can be put away', () {
    testWidgets('when it is over', (tester) async {
      save([
        {..._video('1'), 'status': 'completed'},
        {..._video('2'), 'status': 'error', 'error': '[[network]] x'},
      ]);
      await pumpHome(tester);

      await tester.tap(find.text('Temizle'));
      await tester.pumpAndSettle();

      expect(calls, ['clearQueue']);
      expect(find.text('video 1'), findsNothing);
      expect(find.text('Temizle'), findsNothing);
      expect(find.text('Bir video bağlantısıyla başlayın'), findsOneWidget);
    });

    testWidgets('before it is started, with its link', (tester) async {
      await pumpHome(tester);
      nextFetch = [_video('1'), _video('2')];
      await fetch(tester);

      await tester.tap(find.text('Temizle'));
      await tester.pumpAndSettle();

      expect(find.text('Bir video bağlantısıyla başlayın'), findsOneWidget);
      expect(tester.widget<TextField>(find.byType(TextField)).controller!.text,
          isEmpty);
    });

    testWidgets('but not while something is left to do', (tester) async {
      save([_video('1')], waiting: 1);
      await pumpHome(tester);
      expect(find.text('Temizle'), findsNothing, reason: 'paused');

      await tester.tap(find.text('Devam Et'));
      await tester.pumpAndSettle();
      expect(find.text('Temizle'), findsNothing, reason: 'running');
    });
  });

  testWidgets('shows downloads that went on while the app was closed',
      (tester) async {
    save([_video('1')], waiting: 1);
    running = true;

    await pumpHome(tester);
    downloadEvents
        .success({'videoId': '1', 'status': 'downloading', 'percent': 42});
    await tester.pumpAndSettle();

    expect(find.text('42%'), findsOneWidget);
    expect(find.text('Duraklat'), findsOneWidget);
  });

  testWidgets('pauses, and offers to continue or give up', (tester) async {
    save([_video('1')], waiting: 1);
    running = true;
    await pumpHome(tester);

    await tester.tap(find.text('Duraklat'));
    await tester.pumpAndSettle();

    expect(calls, ['pauseDownloads']);
    expect(find.text('Durduruluyor…'), findsOneWidget);
    await tester.tap(find.text('İptal'));
    expect(calls, ['pauseDownloads'], reason: 'it is stopping already');

    await finish(tester);

    expect(find.text('Devam Et'), findsOneWidget);
    await tester.tap(find.text('İptal'));
    await tester.pumpAndSettle();
    expect(calls, ['pauseDownloads', 'cancelDownloads']);
  });

  testWidgets('keeps the current list when fetching a new one fails',
      (tester) async {
    save([_video('1')], waiting: 1);
    await pumpHome(tester);
    fetchError = PlatformException(
        code: 'PYTHON_ERROR', message: 'RuntimeError: [[network]] timed out');

    await fetch(tester);

    expect(find.text('video 1'), findsOneWidget);
    expect(find.text('Devam Et'), findsOneWidget);
  });

  testWidgets('shows that a video is waiting for the connection',
      (tester) async {
    await pumpHome(tester);
    nextFetch = [_video('1')];
    await fetch(tester);
    await tester.tap(find.text('Başlat (1)'));
    await tester.pumpAndSettle();

    downloadEvents.success({'videoId': '1', 'status': 'waiting_network'});
    await tester.pumpAndSettle();

    expect(find.text('İnternet bekleniyor'), findsOneWidget);
  });

  testWidgets('a single video does not wait before it is started',
      (tester) async {
    save([_video('1')]);
    await pumpHome(tester);

    expect(find.text('Sıraya alındı'), findsNothing);

    await tester.tap(find.text('Başlat (1)'));
    await tester.pumpAndSettle();

    expect(find.text('Sıraya alındı'), findsOneWidget);
  });

  testWidgets('downloads only the videos that are ticked', (tester) async {
    await pumpHome(tester);
    nextFetch = [_video('1'), _video('2'), _video('3')];
    await fetch(tester);

    await tester.tap(find.text('video 2'));
    await tester.pumpAndSettle();
    expect(find.text('2/3 seçili'), findsOneWidget);
    save([
      _video('1'),
      {..._video('2'), 'selected': 0},
      _video('3'),
    ], waiting: 2);
    await tester.tap(find.text('Başlat (2)'));
    await tester.pumpAndSettle();

    expect(calls.last, 'start 1,3');
    expect(find.byType(Checkbox), findsNothing, reason: 'it is running');
    expect(find.text('Sıraya alındı'), findsNWidgets(2));
    expect(find.text('0/2'), findsOneWidget);
  });

  testWidgets('cannot start without a ticked video', (tester) async {
    await pumpHome(tester);
    nextFetch = [_video('1'), _video('2')];
    await fetch(tester);

    await tester.tap(find.text('Tümünü seç'));
    await tester.pumpAndSettle();
    expect(find.text('0/2 seçili'), findsOneWidget);
    await tester.tap(find.text('Başlat (0)'));
    await tester.pumpAndSettle();
    expect(calls, hasLength(1), reason: 'only fetched');

    await tester.tap(find.text('Tümünü seç'));
    await tester.pumpAndSettle();
    expect(find.text('Başlat (2)'), findsOneWidget);
  });

  testWidgets('retries all failed videos at once', (tester) async {
    final failed = {'status': 'error', 'error': '[[network]] x'};
    save([
      {..._video('1'), ...failed},
      {..._video('2'), 'status': 'completed'},
      {..._video('3'), ...failed},
    ]);
    await pumpHome(tester);

    await tester.tap(find.text('Başarısızları Dene (2)'));
    await tester.pumpAndSettle();

    expect(calls, ['retryFailedDownloads']);
    expect(find.text('İptal'), findsOneWidget);
  });

  group('the quality', () {
    const known = [
      {'label': 2160, 'res': 2160, 'size': 734003200},
      {'label': 1080, 'res': 1072, 'size': 94371840},
      {'label': 720, 'res': 720, 'size': null},
    ];

    Finder onButton(String text) => find.descendant(
          of: find.byKey(const Key('quality')),
          matching: find.text(text),
        );

    testWidgets('is the best unless something else is chosen', (tester) async {
      await pumpHome(tester);
      nextFetch = [
        {..._video('1'), 'qualities': known},
      ];
      await fetch(tester);
      expect(onButton('4K'), findsOneWidget);

      await tester.tap(find.text('Başlat (1)'));
      await tester.pumpAndSettle();

      expect(calls.last, 'start 1');
      expect(find.byKey(const Key('quality')), findsNothing,
          reason: 'too late now');
    });

    testWidgets('of a video can be chosen, with its size', (tester) async {
      await pumpHome(tester);
      nextFetch = [
        {..._video('1'), 'qualities': known},
      ];
      await fetch(tester);
      await tester.tap(find.byKey(const Key('quality')));
      await tester.pumpAndSettle();
      expect(find.text('En yüksek kalite (4K)'), findsOneWidget);
      expect(find.text('700 MB'), findsOneWidget);
      expect(find.text('90 MB'), findsOneWidget);
      await tester.tap(find.text('1080p'));
      await tester.pumpAndSettle();
      expect(onButton('1080p'), findsOneWidget);
      expect(find.text('90 MB'), findsNothing, reason: 'the sheet is closed');

      await tester.tap(find.text('Başlat (1)'));
      await tester.pumpAndSettle();

      expect(calls.last, 'start 1 in 1072');
    });

    testWidgets('of a list is a limit', (tester) async {
      await pumpHome(tester);
      nextFetch = [
        {..._video('1'), 'url': 'https://youtu.be/1'},
        {..._video('2'), 'url': 'https://youtu.be/2', 'qualities': known},
      ];
      await fetch(tester);
      expect(onButton('En yüksek'), findsOneWidget);

      await chooseQuality(tester, 'En fazla 720p');
      expect(onButton('En fazla 720p'), findsOneWidget);
      await tester.tap(find.text('Başlat (2)'));
      await tester.pumpAndSettle();

      expect(calls.last, 'start 1,2 in 720');
    });

    testWidgets('of a TikTok list has what TikTok has', (tester) async {
      await pumpHome(tester);
      nextFetch = [_video('1'), _video('2')];
      await fetch(tester);

      await tester.tap(find.byKey(const Key('quality')));
      await tester.pumpAndSettle();

      expect(find.textContaining('En fazla'), findsNWidgets(2));
      await tester.tap(find.text('En fazla 540p'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Başlat (2)'));
      await tester.pumpAndSettle();
      expect(calls.last, 'start 1,2 in 576', reason: 'TikTok calls that 540');
    });

    testWidgets('is the best again for the next list', (tester) async {
      await pumpHome(tester);
      nextFetch = [
        {..._video('1'), 'qualities': known},
      ];
      await fetch(tester);
      await chooseQuality(tester, '720p');

      nextFetch = [
        {..._video('2'), 'qualities': known},
      ];
      await fetch(tester);

      expect(onButton('4K'), findsOneWidget);
    });

    testWidgets('can be tried again with a single video', (tester) async {
      await pumpHome(tester);
      nextFetch = [
        {..._video('1'), 'qualities': known},
      ];
      await fetch(tester);
      await tester.tap(find.text('Başlat (1)'));
      await tester.pumpAndSettle();
      save([
        {..._video('1'), 'qualities': known, 'status': 'completed'},
      ]);
      await finish(tester, completed: 1);
      expect(find.textContaining('Başlat'), findsNothing);

      await chooseQuality(tester, '720p');
      expect(find.text('İndirilenleri aç'), findsOneWidget,
          reason: 'the first file is still there');
      await tester.tap(find.text('Başlat (1)'));
      await tester.pumpAndSettle();

      expect(calls.last, 'start 1 in 720');
    });

    testWidgets('is not asked for where there is only one', (tester) async {
      await pumpHome(tester);
      for (final qualities in [
        <Map<String, Object?>>[],
        [known.first],
      ]) {
        nextFetch = [
          {..._video('1'), 'qualities': qualities},
        ];
        await fetch(tester);

        expect(find.byKey(const Key('quality')), findsNothing);
        expect(find.text('Başlat (1)'), findsOneWidget);
      }
    });

    testWidgets('takes no room of its own', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 740);
      addTearDown(tester.view.reset);
      await pumpHome(tester);
      nextFetch = [
        {
          ..._video('1'),
          'qualities': [known.first],
        },
      ];
      await fetch(tester);
      final without = tester.getRect(find.byType(QueueActions));

      nextFetch = [
        {..._video('1'), 'qualities': known},
      ];
      await fetch(tester);

      expect(tester.getRect(find.byType(QueueActions)), without);
      final start = tester.getRect(find.byType(FilledButton).last);
      final quality = tester.getRect(find.byKey(const Key('quality')));
      expect(quality.height, start.height);
      expect(quality.height, greaterThanOrEqualTo(48), reason: 'for a finger');
      expect(quality.width, lessThan(start.width));
      expect(find.byTooltip('Video kalitesi'), findsOneWidget);
    });
  });

  group('a link shared from another app', () {
    const text = 'Şuna bak! https://vm.tiktok.com/ZM1/ süper';

    testWidgets('is fetched at once', (tester) async {
      await pumpHome(tester);
      nextFetch = [_video('1')];

      sharedTexts.success(text);
      await tester.pumpAndSettle();

      expect(calls, ['fetch https://vm.tiktok.com/ZM1/']);
      expect(find.text('video 1'), findsOneWidget);
    });

    testWidgets('may have opened the app', (tester) async {
      nextFetch = [_video('1')];
      sharedAtStart = text;

      await pumpHome(tester);

      expect(calls, ['fetch https://vm.tiktok.com/ZM1/']);
      expect(find.text('video 1'), findsOneWidget);
    });

    testWidgets('is not fetched before the login is known', (tester) async {
      nextFetch = [_video('1')];
      sharedAtStart = text;
      cookies.reading = Completer();
      await pumpHome(tester);
      expect(calls, isEmpty);

      cookies.reading!.complete();
      await tester.pumpAndSettle();

      expect(loginKnown, isTrue);
      expect(calls, ['fetch https://vm.tiktok.com/ZM1/']);
    });

    testWidgets('does not replace an unfinished list', (tester) async {
      save([_video('1'), _video('2')], waiting: 2);
      sharedAtStart = text;

      await pumpHome(tester);

      expect(calls, isEmpty);
      expect(find.text('video 1'), findsOneWidget);
      expect(find.text('https://vm.tiktok.com/ZM1/'), findsOneWidget);
      expect(find.textContaining('Bağlantı alındı'), findsOneWidget);
    });

    testWidgets('closes the settings', (tester) async {
      await pumpHome(tester);
      nextFetch = [_video('1')];
      Navigator.of(tester.element(find.byType(HomeScreen)))
          .push(MaterialPageRoute<void>(builder: (_) => const Text('page')));
      await tester.pumpAndSettle();

      sharedTexts.success(text);
      await tester.pumpAndSettle();

      expect(find.text('video 1'), findsOneWidget);
    });

    testWidgets('has to have a link', (tester) async {
      await pumpHome(tester);

      sharedTexts.success('Bu videoya bak!');
      await tester.pumpAndSettle();

      expect(calls, isEmpty);
      expect(find.textContaining('Bu metinde bağlantı yok'), findsOneWidget);
    });
  });

  group('without a login', () {
    setUp(() => cookies.status = CookieStatus.missing);

    testWidgets('videos can be fetched and downloaded', (tester) async {
      await pumpHome(tester);
      nextFetch = [_video('1')];

      await fetch(tester);
      await tester.tap(find.text('Başlat (1)'));
      await tester.pumpAndSettle();

      expect(calls.last, 'start 1');
    });

    testWidgets('the empty list offers one', (tester) async {
      await pumpHome(tester);

      await tester.tap(find.text('TikTok\'a giriş yap'));
      await tester.pumpAndSettle();

      expect(find.text('Giriş yapıldı.'), findsOneWidget);
      expect(find.text('TikTok\'a giriş yap'), findsNothing);
    });

    testWidgets('private content offers one', (tester) async {
      await pumpHome(tester);
      fetchError = PlatformException(
          code: 'PYTHON_ERROR', message: 'RuntimeError: [[login_required]] x');
      await fetch(tester);

      await tester.tap(find.text('Giriş yap'));
      await tester.pumpAndSettle();

      expect(cookies.status, CookieStatus.valid);
    });
  });

  testWidgets('an old login does not keep anyone from downloading',
      (tester) async {
    cookies.status = CookieStatus.expired;
    await pumpHome(tester);
    nextFetch = [_video('1')];

    await fetch(tester);

    expect(find.text('Başlat (1)'), findsOneWidget);
  });

  testWidgets('says how many videos were found while it fetches',
      (tester) async {
    await pumpHome(tester);
    nextFetch = [_video('1')];
    fetching = Completer();
    await tester.enterText(find.byType(TextField), 'tiktok.com/@a');
    await tester.tap(find.text('Bağlantıları Getir'));
    await tester.pump();
    expect(find.text('Bağlanılıyor…'), findsOneWidget);

    linkEvents.success(0);
    await tester.pump();
    expect(find.text('Bağlanılıyor…'), findsOneWidget);

    linkEvents.success(120);
    await tester.pump();
    expect(find.text('120 video bulundu…'), findsOneWidget);

    fetching!.complete();
    await tester.pumpAndSettle();
  });

  group('the paste button', () {
    testWidgets('fetches the link of the clipboard', (tester) async {
      await pumpHome(tester);
      nextFetch = [_video('1')];
      clipboard = 'Bak: https://vm.tiktok.com/ZM1/ :)';

      await tester.tap(find.byTooltip('Yapıştır'));
      await tester.pumpAndSettle();

      expect(calls, ['fetch https://vm.tiktok.com/ZM1/']);
      expect(find.text('video 1'), findsOneWidget);
    });

    testWidgets('says so when there is none', (tester) async {
      await pumpHome(tester);
      clipboard = 'merhaba';

      await tester.tap(find.byTooltip('Yapıştır'));
      await tester.pumpAndSettle();

      expect(calls, isEmpty);
      expect(find.text('Panoda bağlantı yok.'), findsOneWidget);
    });
  });

  group('when everything is downloaded', () {
    Future<void> downloadAll(WidgetTester tester) async {
      await pumpHome(tester);
      nextFetch = [_video('1'), _video('2')];
      await fetch(tester);
      await tester.tap(find.text('Başlat (2)'));
      await tester.pumpAndSettle();
      save([
        for (final id in ['1', '2']) {..._video(id), 'status': 'completed'},
      ]);
      device.clear();
      await finish(tester, completed: 2);
    }

    testWidgets('that can be heard, and the files can be opened',
        (tester) async {
      await downloadAll(tester);
      expect(device, ['play done']);

      await tester.tap(find.text('İndirilenleri aç'));
      await tester.pumpAndSettle();

      expect(device.last, 'openDownloads');
    });

    testWidgets('a cover opens its video', (tester) async {
      await downloadAll(tester);

      await tester.tap(find.text('video 2'));
      await tester.pumpAndSettle();

      expect(device.last, 'openVideo 2');
      expect(find.text('2/2 seçili'), findsOneWidget);
    });

    testWidgets('a deleted file is explained', (tester) async {
      await downloadAll(tester);
      canOpen = false;

      await tester.tap(find.text('video 2'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Dosya bulunamadı'), findsOneWidget);
    });

    testWidgets('others of the list can still be chosen', (tester) async {
      save([
        {..._video('1'), 'status': 'completed'},
        {..._video('2'), 'selected': 0},
      ]);
      await pumpHome(tester);
      expect(find.text('İndirilenleri aç'), findsOneWidget);
      expect(find.textContaining('Başlat'), findsNothing);

      await tester.tap(find.text('video 2'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Başlat (2)'));
      await tester.pumpAndSettle();

      expect(calls, ['start 1,2']);
    });
  });

  testWidgets('a pause makes no sound, a failure does', (tester) async {
    save([_video('1')], waiting: 1);
    running = true;
    await pumpHome(tester);
    await tester.tap(find.text('Duraklat'));
    await tester.pumpAndSettle();
    await finish(tester);
    expect(device, isEmpty);

    await tester.tap(find.text('Devam Et'));
    await tester.pumpAndSettle();
    device.clear();
    save([
      {..._video('1'), 'status': 'error', 'error': '[[not_found]] x'},
    ]);
    await finish(tester, errors: 1);
    expect(device, ['play problem']);
  });

  testWidgets('a failed video says why and can be tried again',
      (tester) async {
    save([
      {..._video('1'), 'status': 'error', 'error': '[[not_found]] 404'},
      {..._video('2'), 'status': 'completed'},
    ]);
    await pumpHome(tester);
    expect(find.textContaining('İçerik bulunamadı'), findsNothing);

    await tester.tap(find.text('video 1'));
    await tester.pumpAndSettle();
    expect(find.textContaining('İçerik bulunamadı'), findsOneWidget);
    await tester.tap(find.text('Yeniden Dene'));
    await tester.pumpAndSettle();

    expect(calls, ['retryDownload']);
    expect(find.textContaining('İçerik bulunamadı'), findsNothing);
  });

  group('before Android 10', () {
    setUp(() => canSave = false);

    Future<void> start(WidgetTester tester) async {
      await pumpHome(tester);
      nextFetch = [_video('1')];
      await fetch(tester);
      await tester.tap(find.text('Başlat (1)'));
      await tester.pumpAndSettle();
    }

    testWidgets('asks for the permission to save, then downloads',
        (tester) async {
      await start(tester);

      expect(calls.last, 'start 1');
      expect(find.text('Duraklat'), findsOneWidget);
    });

    testWidgets('says that it needs it', (tester) async {
      allowsSaving = false;

      await start(tester);

      expect(calls, hasLength(1), reason: 'only fetched');
      expect(find.textContaining('depolama izni'), findsOneWidget);
      expect(find.text('Başlat (1)'), findsOneWidget);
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
          cookies.status = CookieStatus.missing;

          await pumpHome(tester);
          expect(tester.takeException(), isNull, reason: 'empty');

          final failed = {'status': 'error', 'error': '[[network]] x'};
          nextFetch = [for (var i = 0; i < 40; i++) _video('$i')];
          await tester.tap(find.byTooltip('Yapıştır'));
          clipboard = 'https://vm.tiktok.com/ZM1/';
          await tester.tap(find.byTooltip('Yapıştır'));
          await tester.pumpAndSettle();
          expect(find.text('Başlat (40)'), findsOneWidget);
          await chooseQuality(tester, 'En fazla 540p');
          expect(find.text('Video kalitesi'), findsNothing);

          await tester.tap(find.text('Başlat (40)'));
          await tester.pumpAndSettle();
          downloadEvents.success(
              {'videoId': '0', 'status': 'downloading', 'percent': 42});
          await tester.pumpAndSettle();
          save([
            for (var i = 0; i < 40; i++)
              {..._video('$i'), if (i < 9) ...failed else 'status': 'completed'},
          ]);
          await finish(tester, completed: 31, errors: 9);
          expect(find.text('31/40'), findsOneWidget);
          await tester.tap(find.text('Başarısızları Dene (9)'));
          await tester.pumpAndSettle();
          expect(calls.last, 'retryFailedDownloads');

          // The most there can be: start, quality and the saved files.
          await finish(tester, completed: 40);
          final video = {
            ..._video('1'),
            'qualities': [
              for (final lines in [4320, 2160, 1440, 1080, 720, 480, 360, 240, 144])
                {'label': lines, 'res': lines, 'size': lines * 1000000},
            ],
          };
          nextFetch = [video];
          await tester.ensureVisible(find.text('Temizle'));
          await tester.pumpAndSettle();
          await tester.tap(find.text('Temizle'));
          await tester.pumpAndSettle();
          await tester.tap(find.byTooltip('Yapıştır'));
          await tester.pumpAndSettle();
          await tester.tap(find.text('Başlat (1)'));
          await tester.pumpAndSettle();
          save([
            {...video, 'status': 'completed'},
          ]);
          await finish(tester, completed: 1);
          await chooseQuality(tester, '144p');
          expect(find.text('İndirilenleri aç'), findsOneWidget);
          await tester.tap(find.text('Başlat (1)'));
          await tester.pumpAndSettle();
          expect(calls.last, 'start 1 in 144');
        });
      }
    }
  });

  testWidgets('the empty list fits above the keyboard', (tester) async {
    cookies.status = CookieStatus.missing;
    tester.view.devicePixelRatio = 2;
    tester.view.physicalSize = const Size(720, 1280);
    tester.view.viewInsets = const FakeViewPadding(bottom: 600);
    addTearDown(tester.view.reset);

    await pumpHome(tester);

    expect(tester.takeException(), isNull);
  });

  testWidgets('says there is no connection when the network fails',
      (tester) async {
    await pumpHome(tester);
    fetchError = PlatformException(
      code: 'PYTHON_ERROR',
      message: 'RuntimeError: [[network]] Unable to download webpage: timed out',
    );

    await fetch(tester);

    expect(find.textContaining('İnternet'), findsOneWidget);
    expect(find.textContaining('[['), findsNothing);
  });
}
