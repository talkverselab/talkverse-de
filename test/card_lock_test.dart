import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:german_universe/data/db/app_database.dart';
import 'package:german_universe/data/db/seed_loader.dart';
import 'package:german_universe/data/entitlement.dart';
import 'package:german_universe/services/curriculum_service.dart';
import 'package:german_universe/services/dialogue_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 문장 카드·문장 말하기·청크 검색은 DB `turns` 를 잠금 확인 없이 읽는다. 그래서 거기에는 무료 회화의 문장만 있어야 한다(12-29 uk 공통 점검).
/// 연습 묶음(L1.json, tools/build_l1_practice.py)에 유료 편이 섞이거나 편이 유료로 바뀌면 여기서 걸린다.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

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
}
