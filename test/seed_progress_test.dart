import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:german_universe/core/prefs.dart';
import 'package:german_universe/data/db/app_database.dart';
import 'package:german_universe/data/db/seed_loader.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 자료 번호가 바뀌어 다시 채워도 학습 기록은 같은 문장·같은 동사에 남아야 한다(사용자 결정 2026-12-26).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final when = DateTime(2026, 11, 1);

  late AppDatabase db;
  late SeedLoader seed;
  late TurnRow turn;
  const verb = 'gehen';

  Future<void> bump() async => (await Prefs.getInstance()).setInt('db_version', -1);

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase.forTesting(NativeDatabase.memory());
    seed = SeedLoader(db);
    await seed.seedIfNeeded();
    turn = (await db.select(db.turns).get())[20];
    await db.into(db.verbs).insert(VerbsCompanion.insert(infinitive: verb, group: 'irregular')); // 번들 동사표는 아직 비어 있다
    await db.into(db.userProgress).insert(UserProgressCompanion.insert(
          turnId: Value(turn.id),
          learned: const Value(true),
          favorite: const Value(true),
          lastReviewed: Value(when),
          reviewCount: const Value(5),
        ));
    await db.into(db.verbProgress).insert(VerbProgressCompanion.insert(infinitive: verb, known: const Value(true), exposureCount: const Value(3)));
  });
  tearDown(() => db.close());

  test('다시 채워도 학습 기록이 같은 문장에 남고, 없어진 턴의 기록만 버린다', () async {
    // 지금 자료에는 없는 편의 턴에도 기록을 둔다
    // 앞쪽에 새로 끼워질 턴(옛 자료에는 없었음)
    final all = await db.select(db.turns).get();
    await (db.delete(db.turns)..where((t) => t.id.equals(all[19].id))).go();
    final gone = await db.into(db.turns).insert(TurnsCompanion.insert(level: 'L1', episodeId: const Value('gone'), num: 1, speaker: 'A', es: 'Weg'));
    await db.into(db.userProgress).insert(UserProgressCompanion.insert(turnId: Value(gone), learned: const Value(true)));

    await bump();
    await seed.seedIfNeeded();

    final p = (await db.select(db.userProgress).get()).single;
    expect(p.turnId, turn.id); // 말하기 통과 기록(speak_best_<id>)도 함께 이어진다
    final now = await (db.select(db.turns)..where((t) => t.id.equals(p.turnId))).getSingle();
    expect((now.level, now.episodeId, now.num, now.es), (turn.level, turn.episodeId, turn.num, turn.es));
    expect((p.learned, p.favorite, p.lastReviewed, p.reviewCount), (true, true, when, 5));

    final fresh = (await db.select(db.turns).get()).singleWhere((t) => t.episodeId == all[19].episodeId && t.num == all[19].num);
    expect(fresh.id, greaterThan(gone)); // 새 턴이 남의 id 를 물려받지 않는다
    expect(await seed.turnCount(), all.length);

    final v = (await db.select(db.verbProgress).get()).single;
    expect((v.infinitive, v.known, v.exposureCount), (verb, true, 3));
  });

  test('다시 채우다 실패하면 옛 자료와 기록이 그대로 남고, 다음에 다시 채운다', () async {
    final words = await seed.wordCount();
    final turns = await seed.turnCount();
    await db.customStatement("CREATE TRIGGER stop BEFORE INSERT ON turns BEGIN SELECT RAISE(ABORT, 'stop'); END");
    await bump();
    await expectLater(seed.seedIfNeeded(), throwsA(anything));
    expect((await db.select(db.userProgress).get()).single.turnId, turn.id);
    expect((await seed.wordCount(), await seed.turnCount()), (words, turns));

    await db.customStatement('DROP TRIGGER stop');
    await seed.seedIfNeeded();
    expect((await db.select(db.userProgress).get()).single.reviewCount, 5);
  });
}
