import 'dart:io';
import 'dart:ui' show Locale;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:german_universe/core/l10n.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 첫 실행 — 화면 언어를 고르기 전의 내려받기 화면도 기기 언어로(12-25, vi 본보기).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final dir = Directory.systemTemp.createTempSync('ui_lang_first');
  setUpAll(() => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/path_provider'), (_) async => dir.path));
  tearDownAll(() {
    UiLang.debugSet('ko');
    dir.deleteSync(recursive: true);
  });

  test('고른 값이 없으면 기기 언어로 짐작하고 고르기 화면은 그대로 나온다', () async {
    SharedPreferences.setMockInitialValues({});
    await UiLang.init();
    expect(UiLang.guess(), 'en'); // 시험 기기 = en_US
    expect(UiLang.code, 'en');
    expect(UiLang.notifier.value, 'en');
    expect(UiLang.chosen, isFalse);
    for (final s in ['독일어유니버스', '그림 내려받기', '처음 한 번만 그림을 내려받습니다. 다음부터는 바로 열립니다.',
        '와이파이에서 받기를 권해요. 「나중에」를 고르면 받지 않고 앱을 엽니다.', '지금 받기', '나중에', '다시 받기', '그만 받고 앱 열기', '언어를 골라 주세요']) {
      expect(UiLang.tr(s), isNot(matches(RegExp('[가-힣]'))), reason: s);
    }
  });

  test('고른 값이 있으면 기기 언어와 상관없이 그것을 쓴다', () async {
    SharedPreferences.setMockInitialValues({'de_ui_lang': 'ko', 'de_migrated_v1': true});
    await UiLang.init();
    expect(UiLang.code, 'ko');
    expect(UiLang.chosen, isTrue);
  });

  test('기기 언어 짐작 — 있는 말은 그 말, 없는 말은 영어', () {
    expect(UiLang.guess(const Locale('ko', 'KR')), 'ko');
    expect(UiLang.guess(const Locale('ja', 'JP')), 'ja');
    expect(UiLang.guess(const Locale('zh', 'TW')), 'zh-Hant');
    expect(UiLang.guess(const Locale('tl', 'PH')), 'fil');
    expect(UiLang.guess(const Locale('sv', 'SE')), 'en');
  });
}
