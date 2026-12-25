import '../../core/embed_env.dart';
import 'dart:convert';

import 'package:csv/csv.dart';
import 'package:drift/drift.dart';
import 'package:flutter/services.dart' show rootBundle;
import '../../core/prefs.dart';

import 'app_database.dart';

class SeedLoader {
  /// 번들 `assets/data/version.json` 의 `db`(업데이트 번호)와 저장된 번호가 다르면 DB 를 전부 다시 채운다(사용자 지시 2026-11-04).
  /// 옛 키(`db_seeded_v2`)는 더 쓰지 않는다 — 번호는 version.json 한 곳에서만 올린다.
  static const _kDbVersion = 'db_version';

  final AppDatabase db;
  SeedLoader(this.db);

  Future<void> seedIfNeeded() async {
    final prefs = await Prefs.getInstance();
    final bundled = await bundledVersion();
    if (prefs.getInt(_kDbVersion) == bundled) return;

    // 한 묶음으로 — 중간에 앱이 꺼지거나 실패하면 옛 자료와 학습 기록이 그대로 남고, 다음에 켤 때 다시 한다.
    await db.transaction(() async {
      await db.delete(db.words).go();
      await _seedWords();
      await _seedVerbs();
      await _seedTurns();
    });

    await prefs.setInt(_kDbVersion, bundled);
  }

  static Future<int> bundledVersion() async {
    try {
      final j = json.decode(await rootBundle.loadString(assetPath('assets/data/version.json'))) as Map<String, dynamic>;
      return (j['db'] as num).toInt();
    } catch (_) {
      return 0;
    }
  }

  static String? _s(dynamic v) {
    final t = '$v'.trim();
    return t.isEmpty ? null : t;
  }

  Future<void> _seedWords() async {
    final String raw;
    try {
      raw = await rootBundle.loadString(assetPath('assets/data/freq/lang_de_top.csv'));
    } catch (_) {
      return;
    }
    final rows = const CsvToListConverter(eol: '\n', shouldParseNumbers: false).convert(raw);
    final batch = <Insertable<WordRow>>[];
    // header: rank,word,reading,ko,en,pos,level,picturable,ex (학습범위 2,504위 — tools/freq/app_wordlist_de.py, 2026-12-03)
    for (var i = 1; i < rows.length; i++) {
      final row = rows[i];
      if (row.length < 7) continue;
      if (row.length > 8 && '${row[8]}'.trim().isNotEmpty) continue; // 가르치지 않는 낱말(ex)은 넣지 않는다
      final pos = '${row[5]}';
      batch.add(WordsCompanion.insert(
        rank: Value(int.tryParse('${row[0]}') ?? 0),
        word: '${row[1]}',
        pos: Value(_s(pos.split('-').first)),
        gender: Value(pos.startsWith('noun-') ? _s(pos.substring(5)) : null), // m · f · n · pl
        meaningKo: Value(_s(row[3])),
        region: Value(_s(row[6])),
      ));
    }
    await db.batch((b) => b.insertAllOnConflictUpdate(db.words, batch));
  }

  Future<void> _seedVerbs() async {
    final Map<String, dynamic> data;
    try {
      final raw = await rootBundle.loadString(assetPath('assets/data/grammar/verbs_core.json'));
      data = json.decode(raw) as Map<String, dynamic>;
    } catch (_) {
      return;
    }
    final verbs = (data['verbs'] as List?) ?? [];
    final batch = <Insertable<VerbRow>>[];
    for (final v in verbs.whereType<Map>()) {
      batch.add(VerbsCompanion.insert(
        infinitive: v['inf'] as String,
        group: v['group'] as String,
        meaningKo: Value(v['ko'] as String?),
        rank: Value(v['rank'] as int?),
        presentJson: Value(v['present'] != null ? json.encode(v['present']) : null),
        preteriteJson: Value(v['preterite'] != null ? json.encode(v['preterite']) : null),
      ));
    }
    await db.batch((b) => b.insertAllOnConflictUpdate(db.verbs, batch));
  }

  /// L1~L3 전체 턴 시딩. 'episodes' 또는 'dialogues' 키 사용.
  /// 같은 턴(단계·편·턴 번호)은 쓰던 id 를 그대로 받는다 — 배운 문장·즐겨찾기(user_progress)와 말하기 통과 기록(`speak_best_<id>`)이
  /// id 로 묶여 있어, 다시 채워도 지워지거나 다른 문장에 붙지 않는다(사용자 결정 2026-12-26). 새 턴은 쓴 적 없는 id 를 받는다.
  Future<void> _seedTurns() async {
    final oldIds = {for (final t in await db.select(db.turns).get()) (t.level, t.episodeId, t.num): t.id};
    final kept = <int>{};
    final batch = <Insertable<TurnRow>>[];
    for (final level in ['L1', 'L2', 'L3']) {
      final Map<String, dynamic> data;
      try {
        final raw = await rootBundle.loadString(assetPath('assets/data/dialogues/$level.json'));
        data = json.decode(raw) as Map<String, dynamic>;
      } catch (_) {
        continue;
      }
      final variety = (data['variety'] as String?) ?? 'es_ES';
      final units = (data['episodes'] as List?) ?? (data['dialogues'] as List?) ?? [];
      for (final ep in units) {
        final epMap = ep as Map<String, dynamic>;
        final epId = epMap['id'] as String?;
        final turns = (epMap['turns'] as List?) ?? [];
        for (final t in turns) {
          final m = t as Map<String, dynamic>;
          final id = oldIds.remove((level, epId, m['num'] as int));
          if (id != null) kept.add(id);
          batch.add(TurnsCompanion.insert(
            id: Value.absentIfNull(id),
            level: level,
            variety: Value(variety),
            episodeId: Value(epId),
            num: m['num'] as int,
            speaker: m['speaker'] as String,
            es: m['es'] as String,
            rd: Value(m['rd'] as String?),
            ko: Value(m['ko'] as String?),
            note: Value(m['note'] as String?),
            tagsJson: Value(m['tags'] != null ? json.encode(m['tags']) : null),
          ));
        }
      }
    }
    if (batch.isNotEmpty) {
      await (db.delete(db.userProgress)..where((p) => p.turnId.isNotIn(kept))).go(); // 없어진 턴의 기록만 버린다
      await db.delete(db.turns).go();
      await db.batch((b) => b.insertAll(db.turns, batch));
    }
  }

  Future<int> turnCount() => db.turns.count().getSingle();
  Future<int> verbCount() => db.verbs.count().getSingle();
  Future<int> wordCount() => db.words.count().getSingle();
}
