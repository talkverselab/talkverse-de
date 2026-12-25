import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:german_universe/data/entitlement.dart';
import 'package:german_universe/data/purchase.dart';
import 'package:german_universe/screens/curriculum_screen.dart';
import 'package:german_universe/screens/dialogue_screen.dart';
import 'package:german_universe/screens/paywall_screen.dart';
import 'package:german_universe/services/curriculum_service.dart';
import 'package:german_universe/services/dialogue_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 이용권 잠금 경계(PAYWALL_SPEC §5) — 커리큘럼 1단계 열림 · 2단계 잠김 · 회화는 편마다(free) · 이용권 있으면 열림, 결제 화면은 상품을 못 받으면 「다시 시도」+닫기.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final svc = CurriculumService.instance;
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    svc.resetForTest();
    Entitlement.debugPremium = false;
  });
  tearDown(() {
    svc.fetchOverride = null;
    Entitlement.debugPremium = false;
  });

  testWidgets('묶음 JSON — 커리큘럼 1단계 무료·2단계 이상 잠김, 문법 2스텝·언어감각 S5 까지', (t) async {
    await t.runAsync(() async {
      await DialogueService.instance.ensureLoaded();
      svc.fetchOverride = (_) async => null;
      await svc.ensureLoaded();
      expect(svc.plan!.rev, greaterThanOrEqualTo(2));
      expect(svc.stageFree('1'), isTrue);
      expect(svc.stageFree('2'), isFalse);
      expect(svc.stageFree('5'), isFalse);
      expect(svc.freeSteps, 2);
      expect(svc.freeSenseLevels, 5); // 전 언어 S5 까지 무료(VI_STANDARD §3)
      expect(svc.plan!.rev, greaterThan(3)); // 서버 rev 3 보다 높아야 앱 값이 쓰인다

      // 서버가 2단계도 무료로 바꾸면 단계는 그대로 따른다
      final r1 = DialogueService.instance.list(region: 'R1').first, r2 = DialogueService.instance.list(region: 'R2').first;
      svc.fetchOverride = (_) async => json.encode({
            'rev': 99,
            'freeSteps': 3,
            'stages': [
              {'n': 1, 'free': true, 'dialogueIds': [r1.id]},
              {'n': 2, 'free': true, 'dialogueIds': [r2.id]},
            ],
          });
      expect(await svc.refreshPlan(), isTrue);
      expect(svc.stageFree('2'), isTrue);
      expect(svc.freeSteps, 3);
    });
  });

  testWidgets('회화 무료 범위 — R0 전부 · R1 은 목록 차례로 앞 절반 · R2~R5 는 다섯 편씩(편 파일의 free)', (t) async {
    await t.runAsync(() async {
      final ds = DialogueService.instance;
      await ds.ensureLoaded();
      svc.fetchOverride = (_) async => null;
      await svc.ensureLoaded();
      // 회화 목록이 보여 주는 차례: 주제 차례 → 파일 이름 순(DialogueListScreen)
      // 토크버스 필수 회화(series, 12-14)는 따로 맨 위 줄 · 전부 무료 — 절반 규칙은 나머지 편으로 본다
      List<Dialogue> shown(String region) => [for (final topic in ds.topicsOf(region)) ...ds.list(region: region, topic: topic).where((d) => !d.essential)];
      List<bool> free(String region) => [for (final d in shown(region)) svc.dialogueFree(d)];
      List<bool> firstN(String region, int n) => [for (var i = 0; i < shown(region).length; i++) i < n];

      expect(shown('R0'), isNotEmpty);
      expect(free('R0').every((x) => x), isTrue);
      expect(free('R1'), firstN('R1', shown('R1').length ~/ 2));
      expect(free('R1').where((x) => x).length, 29); // 58편의 절반(새 회화 40편이 들어온 뒤, 2026-12-03)
      expect(ds.essentials.length, 10);
      expect(ds.essentials.every(svc.dialogueFree), isTrue);
      for (final r in ['R4', 'R5']) {
        expect(free(r), firstN(r, 5), reason: r);
      }
      // R2·R3 은 새 회화가 들어와도 전부터 무료이던 다섯 편이 그대로 무료다(tools/free_episodes_de.py — 이미 무료인 편 먼저)
      Set<String> freeIds(String region) => {for (final d in shown(region)) if (svc.dialogueFree(d)) d.id};
      expect(freeIds('R2'), {'r2_friends_c1', 'r2_friends_c2', 'r2_friends_c3', 'r2_chat_c1', 'r2_love_b1'});
      expect(freeIds('R3'), {'r3_survival_b1', 'r3_survival_b2', 'r3_survival_b3', 'r3_friends_b1', 'r3_love_b1'});
      expect(free('R2').where((x) => !x).length, 39); // 44편
      expect(free('R3').where((x) => !x).length, 45); // 50편
      expect(ds.all.where(svc.dialogueFree).length - ds.list(region: 'L1').length, 71); // 184편 중 71편(필수 10편 포함)

      // 새 회화 110편(tools/dialogue_to_app.py)도 옛 편과 같은 꼴로 읽힌다 — L1→R1 40 · L2→R2 30 · L3→R3 40
      expect([for (final r in ['R1', 'R2', 'R3']) ds.count(r)], [63 + 2, 44 + 3, 50]); // R1 = 58 + 필수 7(01~07), R2 = 44 + 필수 3(08~10)
      final fresh = ds.all.where((d) => RegExp(r'^l[123]_n\d+$').hasMatch(d.id)).toList();
      expect(fresh.length, 110);
      for (final d in fresh) {
        expect(d.speakers['A'], '{name}', reason: d.id);
        expect(d.scene.contains('{'), isFalse, reason: d.id); // 장면 글은 그대로 보이므로 이름 자리가 없어야
        expect(d.expressions.length, inInclusiveRange(3, 5), reason: d.id);
        expect(d.turns.every((t) => t.rd.isNotEmpty && t.ko.isNotEmpty && !RegExp(r'[가-힣]').hasMatch(d.speakerName(t.speaker)) || t.speaker == 'A'), isTrue, reason: d.id);
      }
      expect(ds.byId('l1_n03')!.voiceGender('B'), 'male'); // Jonas — 편의 genders
      expect(ds.byId('l1_n01')!.voiceGender('B'), 'female');

      // 편의 무료 여부는 커리큘럼 단계와 따로다 — 서버가 단계를 무료로 바꿔도 편의 free 표시가 기준
      final lockedR2 = shown('R2').last;
      svc.fetchOverride = (_) async => json.encode({
            'rev': 99,
            'stages': [
              {'n': 1, 'free': true, 'dialogueIds': [shown('R1').last.id]},
              {'n': 2, 'free': true, 'dialogueIds': [lockedR2.id]},
            ],
          });
      expect(await svc.refreshPlan(), isTrue);
      expect(svc.dialogueFree(lockedR2), isFalse);
      expect(svc.dialogueFree(shown('R1').last), isFalse);

      // 서버 원고로 온 편도 같은 칸을 읽는다
      expect(DialogueService.parse({'id': 'x', 'free': true, 'turns': []}).free, isTrue);
      expect(DialogueService.parse({'id': 'x', 'turns': []}).free, isFalse);
    });
  });

  testWidgets('커리큘럼 코스도 같은 규칙 — 1단계(무료)에 든 R1 뒤 절반은 코스에서도 잠기고, 이용권이 있으면 전부 열린다', (t) async {
    await t.runAsync(() async {
      final ds = DialogueService.instance;
      await ds.ensureLoaded();
      svc.fetchOverride = (_) async => null;
      await svc.ensureLoaded();
      expect(svc.stageFree('1'), isTrue); // 단계는 그대로 무료(커리큘럼 JSON 안 바꿈)
      final all = svc.stageAll('1');
      expect(all.length, 32); // R0 14 + R1 18
      final locked = all.where(svc.dialogueLocked).toList();
      expect(locked.length, 9);
      expect(locked.every((d) => d.region == 'R1' && !d.free), isTrue);
      for (final d in all) {
        expect(svc.dialogueLocked(d), !svc.dialogueFree(d), reason: d.id); // 회화 목록의 잠금과 한 규칙
      }
      // 단계의 편 = 열 수 있는 23편 — 코스 고르기·추천·단계 통과가 이것만 본다
      final open = svc.levelList('1');
      expect(open.length, 23);
      expect(open.any(svc.dialogueLocked), isFalse);
      final rec = recommend(open, const {}, const {}, 10);
      expect(rec.length, 10);
      expect(svc.levels.length, 5); // 잠긴 단계도 목록에는 남는다
      svc.state.passedDialogues.addAll(open.map((d) => d.id));
      expect(svc.levelDone('1'), isTrue); // 열 수 있는 편만 통과하면 단계 끝

      // 잠긴 편이 섞인 옛 코스 — 열 수 있는 편만 연습하면 시험이 열린다
      final c = Course('c1', [open.first.id, locked.first.id]);
      expect(svc.courseOpen(c).map((d) => d.id), [open.first.id]);
      expect(svc.examReady(c), isFalse);
      c.practiced.add(open.first.id);
      expect(svc.examReady(c), isTrue);

      Entitlement.debugPremium = true; // 이용권 — 전부 들어온다
      expect(svc.levelList('1').length, 32);
      expect(svc.levelDone('1'), isFalse);
      expect(svc.courseOpen(c).length, 2);
      expect(svc.examReady(c), isFalse); // 새로 열린 편도 연습해야
    });
  });

  testWidgets('편 화면이 스스로 막는다 — 잠긴 편은 본문 대신 「이용권 보기」, 이어 보기·열람 기록도 안 남는다. 무료 편·이용권은 그대로 열림', (t) async {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    late Dialogue locked, free;
    await t.runAsync(() async {
      await DialogueService.instance.ensureLoaded();
      locked = DialogueService.instance.list(region: 'R1').firstWhere((d) => !d.free);
      free = DialogueService.instance.list(region: 'R1').firstWhere((d) => d.free);
    });
    final before = DialogueService.instance.lastOpenedId;
    // 목록을 거치지 않고 곧장 편 화면을 띄운다(커리큘럼·검색·링크로 들어온 것과 같다)
    await t.pumpWidget(MaterialApp(home: DialogueScreen(dialogue: locked)));
    await t.pump();
    expect(find.byKey(const ValueKey('ep-lock-pass')), findsOneWidget);
    expect(find.text(locked.turns.first.tl), findsNothing);
    expect(DialogueService.instance.lastOpenedId, before); // 연 것으로 치지 않는다
    // 커리큘럼 연습 화면도 같다
    await t.pumpWidget(MaterialApp(home: CurriculumPracticeScreen(dialogue: locked)));
    await t.pump();
    expect(find.byKey(const ValueKey('ep-lock-pass')), findsOneWidget);
    expect(find.text(locked.turns.first.tl), findsNothing);

    await t.pumpWidget(MaterialApp(home: DialogueScreen(key: const ValueKey('free'), dialogue: free)));
    await t.pump();
    expect(find.byKey(const ValueKey('ep-lock-pass')), findsNothing);
    expect(DialogueService.instance.lastOpenedId, free.id);

    Entitlement.debugPremium = true;
    await t.pumpWidget(MaterialApp(home: DialogueScreen(key: const ValueKey('paid'), dialogue: locked)));
    await t.pump();
    expect(find.byKey(const ValueKey('ep-lock-pass')), findsNothing);
    expect(DialogueService.instance.lastOpenedId, locked.id);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('잠긴 곳 gate — 이용권 없으면 결제 화면이 뜨고 false, 있으면 바로 true', (t) async {
    Purchase.productsTried.value = true; // 상품 못 받은 상태 → 「다시 시도」+닫기
    bool? got;
    await t.pumpWidget(MaterialApp(
      home: Builder(builder: (ctx) => TextButton(onPressed: () async => got = await Entitlement.gate(ctx, free: false), child: const Text('go'))),
    ));
    await t.tap(find.text('go'));
    await t.pumpAndSettle();
    expect(find.byType(PaywallScreen), findsOneWidget);
    expect(find.byKey(const ValueKey('pw-retry-msg')), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('pw-close')));
    await t.pumpAndSettle();
    expect(got, isFalse);

    expect(await Entitlement.gate(t.element(find.text('go')), free: true), isTrue);
    Entitlement.debugPremium = true;
    expect(await Entitlement.gate(t.element(find.text('go')), free: false), isTrue);
  });
}
