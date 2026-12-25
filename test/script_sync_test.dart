import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:german_universe/services/script_sync.dart';

String sha(String s) => sha1.convert(utf8.encode(s)).toString().substring(0, 12);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('script_sync'));
  tearDown(() {
    if (dir.existsSync()) dir.deleteSync(recursive: true);
  });

  const a = 'dialogues/R0/friends/a.json', b = 'dialogues/R0/friends/b.json', c = 'dialogues/R0/friends/c.json';
  const newA = '{"id":"a","v":2}', newC = '{"id":"c"}';
  Map<String, dynamic> base(int rev) => {
        'rev': rev,
        'files': {a: 'old-a', b: 'same-b'},
      };

  test('서버 rev 가 크면 바뀐 파일만 받고, 빠진 편·새 편을 안다. 새 빌드(rev 같음)면 받은 것을 버린다', () async {
    final asked = <String>[];
    Future<String?> fetch(String url) async {
      asked.add(url);
      if (url.endsWith('/index.json')) {
        return json.encode({
          'rev': 3,
          'files': {a: sha(newA), c: sha(newC)},
        });
      }
      if (url.contains(a)) return newA;
      if (url.contains(c)) return newC;
      return null;
    }

    final s = ScriptSync.forTest(dir: dir, fetch: fetch, baseline: base(2));
    expect(await s.refresh(), isTrue);
    expect(s.rev, 3);
    expect(await s.load(a), newA);
    expect(s.removed, {b});
    expect(s.added.toList(), [c]);
    expect(asked.length, 3);

    // 같은 실행에서는 다시 묻지 않는다
    asked.clear();
    expect(await s.refresh(), isFalse);
    expect(asked, isEmpty);

    // 다시 켠 앱(같은 빌드)은 받은 것을 그대로 쓴다
    final again = ScriptSync.forTest(dir: dir, fetch: (_) async => null, baseline: base(2));
    await again.init();
    expect(again.rev, 3);
    expect(await again.load(a), newA);

    // rev 3 을 실은 새 빌드를 깔면 받은 것을 버린다
    final newer = ScriptSync.forTest(dir: dir, fetch: (_) async => null, baseline: base(3));
    await newer.init();
    expect(newer.rev, 0);
    expect(newer.overlayCount, 0);
    expect(dir.existsSync(), isFalse);
  });

  test('켤 때 여러 곳이 함께 읽어도 받아 둔 원고를 놓치지 않는다', () async {
    File('${dir.path}/state.json').writeAsStringSync(json.encode({'rev': 3, 'files': {a: sha(newA)}, 'removed': []}));
    File('${dir.path}/files/$a')
      ..createSync(recursive: true)
      ..writeAsStringSync(newA);
    final s = ScriptSync.forTest(dir: dir, fetch: (_) async => null, baseline: base(2));
    s.init().ignore(); // 먼저 부른 쪽이 아직 읽는 중
    expect(await s.load(a), newA);
  });

  test('내용이 sha 와 다르거나 받다가 실패하면 아무것도 바꾸지 않는다', () async {
    Future<String?> fetch(String url) async => url.endsWith('/index.json')
        ? json.encode({
            'rev': 5,
            'files': {a: sha(newA), b: 'same-b'},
          })
        : '{"id":"tampered"}';
    final s = ScriptSync.forTest(dir: dir, fetch: fetch, baseline: base(2));
    expect(await s.refresh(), isFalse);
    expect(s.rev, 0);
    expect(s.overlayCount, 0);
    expect(File('${dir.path}/state.json').existsSync(), isFalse);
  });

  test('서버 rev 가 앱 안 rev 이하면 받지 않는다', () async {
    final s = ScriptSync.forTest(dir: dir, fetch: (u) async => json.encode({'rev': 2, 'files': {a: 'x'}}), baseline: base(2));
    expect(await s.refresh(), isFalse);
  });

  test('뜻풀이 번역 묶음 — 고른 언어 것만, sha 가 달라졌을 때만 받는다. 깨졌거나 sha 가 다르면 쓰지 않는다', () async {
    var bundle = '{"s":{"안녕!":"Hi!"},"t":[]}';
    var tampered = false;
    final asked = <String>[];
    Future<String?> fetch(String url) async {
      asked.add(url);
      if (url.endsWith('/i18n_content/index.json')) return json.encode({'en': sha(bundle)});
      if (url.contains('/i18n_content/en.json')) return tampered ? '{"s":{}}' : bundle;
      return null;
    }

    final s = ScriptSync.forTest(dir: dir, fetch: fetch, baseline: base(2));
    expect(await s.loadContent('en'), isNull);
    expect(await s.refreshContent('ja'), isFalse); // 서버에 없는 언어
    expect(await s.loadContent('ja'), isNull);
    expect(await s.refreshContent('../x'), isFalse);
    expect(await s.refreshContent('en'), isTrue);
    expect(await s.loadContent('en'), bundle);
    expect(asked.where((u) => u.contains('en.json')).single, endsWith('/i18n_content/en.json?v=${sha(bundle)}'));
    // 같은 판이면 목록만 묻고 다시 받지 않는다
    asked.clear();
    expect(await s.refreshContent('en'), isFalse);
    expect(asked.length, 1);
    // 새 판이 왔는데 내용이 sha 와 다르면 지금 것 그대로
    final old = bundle;
    bundle = '{"s":{"안녕!":"Hello!"},"t":[]}';
    tampered = true;
    expect(await s.refreshContent('en'), isFalse);
    expect(await s.loadContent('en'), old);
    tampered = false;
    expect(await s.refreshContent('en'), isTrue);
    expect(await s.loadContent('en'), bundle);
    // 원고 판(rev)과 따로 — 다른 인스턴스(앱을 다시 켬)에서도 남아 있다
    expect(await ScriptSync.forTest(dir: dir, fetch: (_) async => null, baseline: base(2)).loadContent('en'), bundle);
  });
}
