import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:german_universe/core/l10n.dart';
import 'package:german_universe/screens/sync_screen.dart';

const _notice = '와이파이에서 받기를 권해요. 「나중에」를 고르면 받지 않고 앱을 엽니다.';

/// 내려받기 화면 — 안내문이 부르는 단추 이름이 실제 단추와 같고, 작은 화면에서 넘치지 않는다(12-25).
void main() {
  final files = Directory('assets/data/i18n').listSync().whereType<File>().where((f) => f.path.endsWith('.json')).toList();
  tearDown(() => UiLang.debugSet('ko'));

  test('안내문 속 「나중에」 = 단추 글자(20개 언어)', () {
    expect(files.length, 20);
    for (final f in files) {
      final s = (json.decode(f.readAsStringSync()) as Map)['s'] as Map;
      expect(s[_notice], contains(s['나중에'] as String), reason: f.path);
    }
  });

  testWidgets('320×568 · 글자 1.2배에서 넘치지 않고 「나중에」까지 닿는다', (t) async {
    t.view.physicalSize = const Size(320, 568);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    for (final f in files) {
      final code = f.uri.pathSegments.last.replaceAll('.json', '');
      UiLang.debugSet(code, bundle: f.readAsStringSync());
      await t.pumpWidget(MaterialApp(
        key: ValueKey(code),
        builder: (c, w) => MediaQuery(data: MediaQuery.of(c).copyWith(textScaler: const TextScaler.linear(1.2)), child: w!),
        home: const SyncScreen(next: SizedBox()),
      ));
      expect(t.takeException(), isNull, reason: code);
      final later = find.widgetWithText(OutlinedButton, UiLang.tr('나중에'));
      await t.ensureVisible(later);
      await t.pump();
      expect(later.hitTestable(), findsOneWidget, reason: code);
    }
  });
}
