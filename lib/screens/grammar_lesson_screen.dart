import 'dart:convert';

import '../services/usage.dart';
import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';

import '../core/theme.dart';
import '../services/script_sync.dart';
import '../data/entitlement.dart';
import '../services/curriculum_service.dart';
import '../services/ko_reading.dart';
import '../services/tts_service.dart';
import '../widgets/spanish_decor.dart';
import 'grammar_test_screen.dart';
import '../core/platform.dart';
import '../core/l10n.dart';

/// 문법 강의 자산 — `assets/data/grammar/lessonN.json`
/// `{lesson, title, subtitle, stages:[{stage,title}],
///   patterns:[{id,key,label,explanation,stage,examples:[{tl,rd,ko}]}]}`
class GrammarLesson {
  final int number;
  final String title;
  final String subtitle;
  final List<Map<String, dynamic>> stages;
  final List<Map<String, dynamic>> patterns;
  const GrammarLesson(this.number, this.title, this.subtitle, this.stages, this.patterns);

  int get exampleCount =>
      patterns.fold(0, (n, p) => n + ((p['examples'] as List?)?.length ?? 0));

  /// 문법 스텝 — 틀은 코드, 스텝 목록·순서·제목·내용은 데이터(사용자 지시 2026-11-23 「DB가 업데이트되면 앱을 빌드안하고 스텝이 늘어날수도 줄어들수도」).
  /// 스텝 = 원고 목록([ScriptSync.files])의 `grammar/lessonN.json` 전부(개수 고정 없음). 서버 판을 받았으면 서버 목록, 못 받았으면 앱에 묶은 목록.
  /// 서버에서 빠진 스텝은 사라지고, 더해진 스텝은 생긴다. 패턴이 빈 스텝은 숨긴다(「준비 중」 칸 없음).
  static Future<List<GrammarLesson>> loadAll() async {
    final sync = ScriptSync.instance;
    await sync.init();
    final re = RegExp(r'^grammar/lesson(\d+)\.json$');
    final rels = [for (final f in sync.files) if (re.hasMatch(f)) f]
      ..sort((a, b) => int.parse(re.firstMatch(a)!.group(1)!).compareTo(int.parse(re.firstMatch(b)!.group(1)!)));
    final out = <GrammarLesson>[];
    for (final rel in rels) {
      final i = int.parse(re.firstMatch(rel)!.group(1)!);
      try {
        final d = json.decode(await sync.load(rel)) as Map<String, dynamic>;
        final patterns = [for (final p in (d['patterns'] as List? ?? const [])) Map<String, dynamic>.from(p as Map)];
        if (patterns.isEmpty) continue;
        out.add(GrammarLesson(
          (d['lesson'] as num?)?.toInt() ?? i,
          d['title'] as String? ?? trf('문법 {0}', [i]),
          d['subtitle'] as String? ?? '',
          [for (final s in (d['stages'] as List? ?? const [])) Map<String, dynamic>.from(s as Map)],
          patterns,
        ));
      } catch (_) {
        continue;
      }
    }
    out.sort((a, b) => a.number.compareTo(b.number));
    return out;
  }
}

/// 문법 — 강의 목록.
class GrammarHubScreen extends StatefulWidget {
  const GrammarHubScreen({super.key});

  @override
  State<GrammarHubScreen> createState() => _GrammarHubScreenState();
}

class _GrammarHubScreenState extends State<GrammarHubScreen> {
  List<GrammarLesson>? _lessons;

  @override
  void initState() {
    super.initState();
    _load();
  }

  /// 문법 스텝 잠금 — 앞에서 freeSteps(서버 커리큘럼 JSON, 기본 2) 스텝까지 무료(PAYWALL_SPEC §2).
  /// 잠금 확인 뒤 열람 기록(log)·화면 열기(open).
  Future<void> _gated(BuildContext context, int i, VoidCallback log, VoidCallback open) async {
    if (!await Entitlement.gate(context, free: i < CurriculumService.instance.freeSteps)) return;
    log();
    open();
  }

  Future<void> _load() async {
    await CurriculumService.instance.ensureLoaded();
    final sync = ScriptSync.instance;
    await sync.init();
    final before = sync.rev;
    final l = await GrammarLesson.loadAll();
    if (mounted) setState(() => _lessons = l);
    // 이번 실행에서 서버 원고를 아직 확인하지 않았으면 확인하고, 바뀌었으면 다시 읽는다
    if ((await sync.refresh() || sync.rev != before) && mounted) {
      final l2 = await GrammarLesson.loadAll();
      if (mounted) setState(() => _lessons = l2);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lessons = _lessons;
    return Scaffold(
      backgroundColor: AppColors.cal,
      appBar: AppBar(title: Text(tr('문법'))),
      body: lessons == null
          ? const Center(child: CircularProgressIndicator())
          : lessons.isEmpty
              ? Center(
                  child: Text(tr('아직 문법 강의가 없습니다.'),
                      style: TextStyle(color: AppColors.tintaLight)))
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    for (final (i, l) in lessons.indexed)
                      Card(
                        color: Colors.white,
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          contentPadding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
                          leading: i >= CurriculumService.instance.freeSteps && !Entitlement.premium
                              ? const Icon(Icons.lock_outline, size: 28, color: AppColors.tintaLight)
                              : TileBadge(text: '${l.number}', size: 40),
                          title: Text(l.title,
                              style: const TextStyle(fontWeight: FontWeight.w800)),
                          subtitle: Text(
                              '${l.subtitle.isEmpty ? '' : '${tr(l.subtitle)}\n'}${_countLine(l)}',
                              style: const TextStyle(fontSize: 12, height: 1.4)),
                          trailing: IconButton(
                            tooltip: tr('테스트'),
                            icon: const Icon(Icons.quiz, color: AppColors.rojo),
                            onPressed: () => _gated(context, i, () => Usage.grammar(l.number), () => Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => GrammarTestScreen(lesson: l)),
                            )),
                          ),
                          onTap: () => _gated(context, i, () => Usage.grammar(l.number), () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => GrammarLessonScreen(lesson: l)),
                          )),
                        ),
                      ),
                  ],
                ),
    );
  }
}

/// 문법 강의 — 단계별 패턴 카드 + 예문(대상어·독음·뜻, 탭하면 발음).
class GrammarLessonScreen extends StatelessWidget {
  final GrammarLesson lesson;
  const GrammarLessonScreen({super.key, required this.lesson});

  @override
  Widget build(BuildContext context) {
    final stages = lesson.stages.isEmpty
        ? [<String, dynamic>{'stage': null, 'title': ''}]
        : lesson.stages;
    return Scaffold(
      backgroundColor: AppColors.cal,
      appBar: AppBar(
        title: Text(lesson.title),
        actions: [
          const KoReadingToggleAction(),
          TextButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => GrammarTestScreen(lesson: lesson)),
            ),
            icon: const Icon(Icons.quiz, color: Colors.white),
            label: Text(tr('테스트'),
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16, 12, 16, 32 + bottomInset(context)),
        children: [
          for (final st in stages) ...[
            if ((st['title'] as String? ?? '').isNotEmpty) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  TileBadge(text: '${st['stage']}', size: 26, color: AppColors.gualdaDeep),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(st['title'] as String,
                        style: const TextStyle(
                            fontWeight: FontWeight.w800, color: AppColors.tinta)),
                  ),
                ],
              ),
              const SizedBox(height: 8),
            ],
            for (final p in lesson.patterns)
              if (st['stage'] == null || p['stage'] == st['stage']) _PatternCard(p: p),
          ],
        ],
      ),
    );
  }
}

class _PatternCard extends StatelessWidget {
  final Map<String, dynamic> p;
  const _PatternCard({required this.p});

  @override
  Widget build(BuildContext context) {
    final examples = (p['examples'] as List? ?? const []).whereType<Map>().toList();
    final expl = p['explanation'] as String?;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.gualda.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(p['key'] as String? ?? '',
              style: const TextStyle(
                  fontSize: 20, fontWeight: FontWeight.w900, color: AppColors.rojoDeep)),
          if ((p['label'] as String? ?? '').isNotEmpty)
            Text(p['label'] as String,
                style: const TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.tinta)),
          if (expl != null && expl.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(expl,
                style: const TextStyle(fontSize: 13, height: 1.5, color: AppColors.tintaLight)),
          ],
          const SizedBox(height: 8),
          const BandDivider(height: 3),
          for (final ex in examples)
            InkWell(
              onTap: () => TtsService.instance.speak('${ex['tl'] ?? ''}'),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 2, right: 8),
                      child: Icon(Icons.volume_up, size: 18, color: AppColors.rojo),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SelectableText('${ex['tl'] ?? ''}',
                              style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.tinta)),
                          if ('${ex['rd'] ?? ''}'.isNotEmpty)
                            KoReadingText('${ex['rd']}',
                                style: const TextStyle(fontSize: 13, color: AppColors.rojoDeep)),
                          Text('${ex['ko'] ?? ''}',
                              style: const TextStyle(fontSize: 13, color: AppColors.tintaLight)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// 「패턴 N · 예문 N」 — 보간 안에 두면 문구 뽑기에 안 걸려 번역되지 않던 것(영어 화면 확인 12-10)
String _countLine(GrammarLesson l) => trf('패턴 {0} · 예문 {1}', [l.patterns.length, l.exampleCount]);
