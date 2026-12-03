import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:german_universe/core/cliff.dart';
import 'package:german_universe/services/word_service.dart';

/// 앱 단어표(assets/data/freq/lang_de_top.csv = tools/freq/app_wordlist_de.py 의 출력)가 확정 구간과 맞는지.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final rows = [for (final r in File('assets/data/freq/lang_de_top.csv').readAsLinesSync().skip(1)) if (r.trim().isNotEmpty) r.split(',')];
  final inRange = [for (final c in rows) if (c[6] != kOutOfRange) c];

  test('학습범위 1~2,504위가 빠짐없이, 내부 키는 끝 순위(kWordCliffs)대로', () {
    expect([for (final c in inRange) int.parse(c[0])], [for (var i = 1; i <= kWordListEnd; i++) i]);
    for (final c in inRange) {
      final rank = int.parse(c[0]);
      final key = 'R${kWordCliffs.indexWhere((e) => rank <= e) + 1}';
      expect(c[6], key, reason: '${c[0]} ${c[1]}');
      final band = kCliffBands.firstWhere((b) => rank >= b.from && rank <= b.to);
      expect(cliffLabel(c[6]), band.name, reason: '${c[0]} ${c[1]}');
    }
  });

  test('모든 줄이 9칸 — 가르치는 낱말은 독음·뜻·영어·품사가 차 있고, 표제어가 겹치지 않는다', () {
    final seen = <String>{};
    for (final c in rows) {
      expect(c.length, 9, reason: c.join(','));
      if (c[8].isNotEmpty) continue;
      expect([c[1], c[2], c[3], c[4], c[5]].every((x) => x.trim().isNotEmpty), isTrue, reason: c.join(','));
      expect(seen.add(c[1]), isTrue, reason: '겹침 ${c[1]}');
    }
  });

  test('학습범위 밖(X)으로 남긴 옛 낱말은 2,504위 뒤 순위', () {
    for (final c in rows.where((c) => c[6] == kOutOfRange)) {
      expect(int.parse(c[0]), greaterThan(kWordListEnd), reason: c[1]);
      expect(c[8], isEmpty);
    }
  });

  testWidgets('WordService — 제외(ex) 낱말은 싣지 않고, 절벽 단어 목록은 학습범위 안의 가르치는 낱말만', (t) async {
    await t.runAsync(() => WordService.instance.ensureLoaded());
    final svc = WordService.instance;
    final taught = [for (final c in inRange) if (c[8].isEmpty) c[1]];
    expect([for (final e in svc.ranked) e.word], taught);
    expect(svc.ranked.every((e) => RegExp(r'^R[1-6]$').hasMatch(e.level)), isTrue);
    for (final c in rows.where((c) => c[8].isNotEmpty)) {
      final e = svc.lookup(c[1]);
      // 같은 글자의 가르치는 낱말(대소문자만 다른 줄·앞 순위의 같은 표제어)이 있을 수는 있다 — 제외 줄 자체가 실리면 안 된다
      expect(e == null || e.rank != int.parse(c[0]), isTrue, reason: '${c[0]} ${c[1]} (${c[8]})');
    }
    expect(svc.lookup('Scheiße'), isNull);
    expect(cliffLabel(svc.lookup('ich')!.level), 'L0');
    expect(cliffLabel(svc.lookup('Fahrrad')!.level), 'L4');
    expect(svc.lookup('Apfelkuchen')!.level, kOutOfRange); // 옛 단어표 낱말 — 낱말 풀이에는 남는다
  });
}
