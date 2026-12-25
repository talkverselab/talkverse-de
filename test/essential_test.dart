import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:german_universe/services/dialogue_service.dart';

/// 토크버스 필수 회화(12-14 uk) — 편 파일의 series 로만 정한다(편 id 를 코드에 두지 않음).
/// 서버 원고에서 series 를 빼면 필수 줄에서 내려간다.
void main() {
  test('series 가 있으면 필수, 빼면 일반 편', () {
    final files = Directory('assets/data/dialogues').listSync(recursive: true).whereType<File>().where((f) => RegExp(r'tv_(0[1-9]|10)\.json$').hasMatch(f.path)).toList();
    expect(files.length, 10);
    for (final f in files) {
      final m = jsonDecode(f.readAsStringSync()) as Map<String, dynamic>;
      expect(m['series'], '토크버스 필수 회화');
      expect(m['free'], isTrue);
      expect(DialogueService.parse(m).essential, isTrue);
      final off = Map<String, dynamic>.from(m)..remove('series');
      expect(DialogueService.parse(off).essential, isFalse);
    }
  });
}
