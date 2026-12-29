import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:german_universe/data/db/app_database.dart';
import 'package:german_universe/data/db/seed_loader.dart';
import 'package:german_universe/data/entitlement.dart';
import 'package:german_universe/services/chunk_index_service.dart';
import 'package:german_universe/services/curriculum_service.dart';
import 'package:german_universe/services/dialogue_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 문장 카드·문장 말하기·청크 검색은 DB `turns` 를 잠금 확인 없이 읽는다. 그래서 거기에는 무료 회화의 문장만 있어야 한다(12-29 uk 공통 점검).
/// 연습 묶음(L1.json, tools/build_l1_practice.py)에 유료 편이 섞이거나 편이 유료로 바뀌면 여기서 걸린다.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(() => Entitlement.debugPremium = false);

  test('DB 의 회화 문장은 모두 이용권 없이 열리는 편의 문장이다', () async {
    SharedPreferences.setMockInitialValues({});
    Entitlement.debugPremium = false;
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    await SeedLoader(db).seedIfNeeded();
    final ds = DialogueService.instance;
    await ds.ensureLoaded();
    final svc = CurriculumService.instance;
    final locked = {for (final d in ds.all) if (svc.dialogueLocked(d)) for (final t in d.turns) t.tl};
    expect(locked, isNotEmpty);

    final turns = await db.select(db.turns).get();
    expect(turns, isNotEmpty);
    for (final t in turns) {
      final d = ds.byId(t.episodeId!);
      expect(d, isNotNull, reason: t.episodeId);
      expect(svc.dialogueLocked(d!), isFalse, reason: t.episodeId);
      expect(d.turns.map((x) => x.tl), contains(t.es), reason: t.episodeId);
      expect(locked, isNot(contains(t.es)), reason: t.episodeId);
    }
  });

  test('청크 검색 — 잠긴 문법 스텝의 예문은 이용권이 있을 때만 나온다', () {
    final free = CurriculumService.instance.freeSteps;
    final s = ChunkIndexService.instance
      ..debugFill([
        const IndexedSentence('Ich trinke Kaffee.', '', '커피를 마셔.', '', ''),
        IndexedSentence('Der Kaffee ist heiß.', '', '커피가 뜨거워.', '', '', step: free - 1),
        IndexedSentence('Kaffee wäre schön.', '', '커피면 좋겠어.', '', '', step: free),
      ]);
    List<String> hits(String q) => {for (final h in s.search(q)) for (final x in h.sentences) x.tl}.toList();
    expect(hits('커피'), hasLength(2));
    expect(hits('Kaffee'), hasLength(2));
    expect(hits('wäre'), isEmpty);
    expect(s.topWords(24), isNot(contains('wäre')));
    Entitlement.debugPremium = true;
    expect(hits('커피'), hasLength(3));
    expect(hits('wäre'), ['Kaffee wäre schön.']);
    expect(s.topWords(24), contains('wäre'));
  });

  test('첫 대사가 보이는 카드 — 이용권이 끝나면 전에 열었던 유료 편 대신 열려 있는 첫 편', () async {
    SharedPreferences.setMockInitialValues({});
    final ds = DialogueService.instance;
    await ds.ensureLoaded();
    final svc = CurriculumService.instance;
    final paid = ds.all.firstWhere(svc.dialogueLocked), free = ds.all.lastWhere(svc.dialogueFree);
    await ds.setLastOpened(free.id);
    expect(svc.cardDialogue!.id, free.id);
    Entitlement.debugPremium = true;
    await ds.setLastOpened(paid.id);
    expect(svc.cardDialogue!.id, paid.id);
    Entitlement.debugPremium = false;
    expect(svc.cardDialogue!.id, ds.all.firstWhere(svc.dialogueFree).id);
  });
}
