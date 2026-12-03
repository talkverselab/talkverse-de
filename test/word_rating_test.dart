import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// 12+ 등급 — 단어표(단어 화면·퀴즈·카드가 읽는 CSV)에서 비속어는 가르치는 낱말이면 안 된다(uk 심사 점검 2026-11-23).
/// 2026-12-03 부터 단어표는 빈도표 2,504위를 그대로 담고, 가르치지 않는 낱말은 지우는 대신 `ex`(까닭)를 붙인다 —
/// 앱(WordService·SeedLoader)은 ex 가 있는 줄을 싣지 않는다(test/word_list_test.dart).
void main() {
  test('절벽 단어 CSV — 비속어는 모두 제외(ex) 표시', () {
    const block = {'scheiße', 'scheisse', 'scheiß', 'verdammt', 'verdammen', 'arsch', 'arschloch', 'geil', 'ficken', 'fotze', 'hure', 'wichser', 'schlampe', 'nutte', 'fick', 'fuck', 'beschissen', 'scheißegal', 'verarschen', 'fresse', 'verpiss'};
    final rows = [for (final r in File('assets/data/freq/lang_de_top.csv').readAsLinesSync().skip(1)) r.split(',')];
    final taught = [for (final c in rows) if (c.length > 8 && c[8].trim().isEmpty) c[1].trim().toLowerCase()];
    expect(taught.length, greaterThan(2000));
    expect(taught.where(block.contains), isEmpty);
    final flagged = {for (final c in rows) if (c.length > 8 && c[8].trim().isNotEmpty) c[1].trim().toLowerCase()};
    expect(flagged.intersection(block), isNotEmpty); // 지우지 않고 표시만 한다
  });
}
