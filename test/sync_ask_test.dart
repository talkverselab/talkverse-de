import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:german_universe/core/ui_lang.dart';
import 'package:german_universe/screens/profile_screen.dart';
import 'package:german_universe/screens/sync_screen.dart';
import 'package:german_universe/services/content_sync.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 모든 요청을 시험용 서버(진짜 소켓)로 돌린다.
class _ToLocal extends HttpOverrides {
  _ToLocal(this.port);
  final int port;
  @override
  HttpClient createHttpClient(SecurityContext? context) => _Client(super.createHttpClient(context), port);
}

class _Client implements HttpClient {
  _Client(this._c, this.port);
  final HttpClient _c;
  final int port;
  @override
  set connectionTimeout(Duration? d) => _c.connectionTimeout = d;
  @override
  Future<HttpClientRequest> getUrl(Uri u) => _c.getUrl(Uri.parse('http://127.0.0.1:$port${u.path}'));
  @override
  void close({bool force = false}) => _c.close(force: force);
  @override
  dynamic noSuchMethod(Invocation i) => null;
}

/// 묻기 전에는 받지 않고, 「나중에」 뒤에는 켤 때 묻지 않으며, 설정에서 이어 받고 멈춘다(12-25).
void main() {
  testWidgets('오프라인 → 묻기 → 멈춤 → 다시 안 물음 → 설정에서 이어 받기·멈추기', (t) async {
    final dir = Directory.systemTemp.createTempSync('sync_ask');
    t.binding.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/path_provider'), (_) async => dir.path);
    SharedPreferences.setMockInitialValues({});
    UiLang.debugSet('ko');
    const total = 60;
    var pics = 0, up = false;
    late HttpServer server;
    await t.runAsync(() async {
      server = await HttpServer.bind('127.0.0.1', 0);
      server.listen((r) async {
        final path = r.uri.path;
        if (!up) {
          r.response.statusCode = 503;
        } else if (path.endsWith('manifest')) {
          r.response.write(json.encode({'items': [if (path == '/art/de/manifest') for (var i = 0; i < total; i++) {'key_512': 'w/$i.webp?v=1'}]}));
        } else {
          pics++;
          await Future<void>.delayed(const Duration(milliseconds: 40));
          r.response.add([1, 2, 3]);
        }
        await r.response.close();
      });
    });
    HttpOverrides.global = _ToLocal(server.port);
    addTearDown(() => HttpOverrides.global = null);
    final sync = ContentSync.instance;
    Future<void> settle(bool Function() done) async {
      for (var i = 0; i < 1500 && !done(); i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
        await t.pump(const Duration(milliseconds: 400));
      }
      expect(done(), isTrue);
    }

    bool shown(String s) => find.text(s).evaluate().isNotEmpty;

    // 목록을 못 받음 — 켤 때 화면 없음, 설정에서 열면 다시 시도
    expect(await t.runAsync(sync.init), isFalse);
    expect(sync.known, isFalse);
    await t.pumpWidget(const MaterialApp(key: ValueKey('off'), home: SyncScreen()));
    await settle(() => shown('다시 시도'));
    up = true;
    await t.tap(find.text('다시 시도'));
    await settle(() => shown('지금 받기'));

    // 켤 때: 묻고, 받다가 그만두면 정말 멈춘다
    expect(await t.runAsync(sync.init), isTrue);
    await t.pumpWidget(const MaterialApp(key: ValueKey('start'), home: SyncScreen(next: Text('HOME'))));
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await t.pump();
    expect(find.text('그림 $total장 · 약 2MB'), findsOneWidget);
    expect(pics, 0, reason: '누르기 전에는 받지 않는다');
    await t.tap(find.text('지금 받기'));
    await settle(() => pics >= 6);
    await t.tap(find.text('그만 받고 앱 열기'));
    await settle(() => !sync.progress.value.running && shown('HOME'));
    final stopped = pics;
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    expect(pics, stopped);
    expect(pics, lessThan(total));
    expect(await t.runAsync(sync.init), isFalse, reason: '다음에 켤 때 다시 묻지 않는다');
    expect(await sync.startupWait(), const Duration(seconds: 3));

    // 프로필 · 설정: 남은 개수 → 받기 → 멈추기 → 바로 다시 받기 → 끝
    t.view.physicalSize = const Size(1200, 6000);
    addTearDown(t.view.reset);
    await t.pumpWidget(const MaterialApp(key: ValueKey('p'), home: ProfileScreen()));
    await t.pump();
    expect(find.text('그림 ${total - stopped}장 · 약 1MB'), findsOneWidget);
    await t.tap(find.text('그림 내려받기'));
    await settle(() => shown('지금 받기'));
    expect(pics, stopped);
    await t.tap(find.text('지금 받기'));
    await settle(() => pics > stopped);
    await t.tap(find.text('멈추기'));
    await t.pump();
    await t.tap(find.text('지금 받기')); // 멈추는 중에 바로 다시
    await settle(() => shown('그림을 모두 받았어요.'));
    expect(sync.estimate, (0, 0));
    expect(pics, total, reason: '이미 받은 것은 다시 받지 않는다');
    await t.tap(find.text('닫기'));
    await settle(() => find.byType(SyncScreen).evaluate().isEmpty);
    expect(find.text('그림을 모두 받았어요.'), findsOneWidget); // 설정 줄
    await t.pumpWidget(const SizedBox());
    await t.runAsync(() => server.close(force: true));
    dir.deleteSync(recursive: true);
  });
}
