import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:german_universe/screens/l0_course_screen.dart';
import 'package:german_universe/widgets/l0_map.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// L0 「자주 쓰는 문장」 — 자료 모양, 상황 묶음·누적 복습 범위, 칭찬(꾸짖는 말 없음), 복습 화면에서 달성률까지.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('자료: 200문장 이상, 번호 겹침 없음, 독음·뜻이 모두 있음', () async {
    final all = await L0Data.load();
    expect(all.length, greaterThanOrEqualTo(200));
    expect(all.map((x) => x.id).toSet().length, all.length);
    expect(all.where((x) => x.de.isEmpty || x.rd.isEmpty || x.ko.isEmpty), isEmpty);
    // 상황 묶음(12-13): 묶음마다 10~14문장, 모든 문장이 정확히 한 번, 장소가 있음, 누적 복습 = 앞 묶음 전부
    final b = L0Data.bundles;
    expect(L0Data.dayCount(all), b.length);
    expect(b.every((x) => x.ids.length >= 10 && x.ids.length <= 14 && x.place.isNotEmpty), isTrue);
    final ids = [for (final x in b) ...x.ids];
    expect(ids.toSet(), all.map((x) => x.id).toSet());
    expect(ids.length, all.length);
    expect(L0Data.reviewOf(all, 1), isEmpty);
    expect(L0Data.reviewOf(all, 3).length, b[0].ids.length + b[1].ids.length);
    expect(l0BundleTitles(), [for (final x in b) x.title]);
    // 지도: 장소 표가 앱에 묶여 있고(pubspec), 모든 묶음의 장소가 표에 있다
    final places = await L0Place.load();
    expect(places.length, 10);
    expect(b.every((x) => places.any((p) => p.id == x.place)), isTrue);
  });

  test('달성률·칭찬 — 고지를 넘을 때만 달성 칭찬, 며칠 만에 와도 칭찬', () async {
    const items = [L0Item('a', 'A', 'a', '가'), L0Item('b', 'B', 'b', '나'), L0Item('c', 'C', 'c', '다'), L0Item('d', 'D', 'd', '라')];
    expect(L0Data.rate({'a'}, items), 25);
    expect(L0Cheer.rate(0, 25), contains('20%'));
    expect(L0Cheer.rate(20, 25), isNull);
    expect(L0Cheer.rate(20, 85), contains('80%'));
    final first = await L0Cheer.record(25, now: DateTime(2026, 12, 2));
    expect(first.length, 2);
    expect(first.last, contains('첫 복습'));
    final next = await L0Cheer.record(25, now: DateTime(2026, 12, 3));
    expect(next.single, contains('2일째'));
    final late = await L0Cheer.record(10, now: DateTime(2026, 12, 20));
    expect(late.single, contains('돌아왔어요'));
  });

  testWidgets('복습 화면 — 아는 문장만 체크하면 달성률과 칭찬이 나온다', (t) async {
    const items = [L0Item('s1', 'Hallo!', '할로!', '안녕!'), L0Item('s2', 'Danke schön!', '당케 쇤!', '정말 고마워요!')];
    await t.pumpWidget(const MaterialApp(home: L0ReviewScreen(day: 2, items: items)));
    await t.pumpAndSettle();
    expect(find.text('안녕!'), findsOneWidget);
    expect(find.byKey(const ValueKey('l0-card-answer')), findsNothing); // 뒤집기 전에는 답이 안 보인다
    await t.runAsync(() async {
      await t.tap(find.byKey(const ValueKey('l0-yes')));
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await t.pumpAndSettle();
    expect(find.text('정말 고마워요!'), findsOneWidget);
    await t.runAsync(() async {
      await t.tap(find.byKey(const ValueKey('l0-no')));
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('l0-result')), findsOneWidget);
    expect(find.text('50%'), findsOneWidget);
    expect((await L0Progress.known()), {'s1'});
    expect((await L0Progress.reviewed()), {'2'});
  });
}
