import 'dart:convert';

import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../core/embed_env.dart';
import '../core/l10n.dart';
import '../core/pane.dart';
import '../core/platform.dart';
import '../core/prefs.dart';
import '../core/theme.dart';
import '../services/ko_reading.dart';
import '../services/tts_service.dart';
import '../services/usage.dart';
import '../widgets/l0_map.dart';

/// 토크버스 커리큘럼 L0 — 자주 쓰는 문장(2026-12-02 사용자 「L0를 지금 바로 생성」·「리뷰없이 바로 게시」).
/// 베트남어앱 `l0_course_screen.dart` 의 틀을 독일어앱에 맞춰 다시 씀: 하루 20문장, 2일차부터 **맨 위에 누적 복습(필수)**,
/// 달성률은 낮아도 그대로 보여 주고 칭찬만 한다(사용자 확정 2026-11-25, vi 창).
/// 누적 복습 = 플래시카드. 한국어 뜻을 보고 말해 본 뒤 카드를 뒤집고 **아는 문장만 체크**한다.
/// 자료 `assets/data/sentences/de_l0_sentences.json`(만드는 도구 tools/l0_build.py). 음성은 기기 TTS. 전부 무료.
class L0Item {
  final String id, de, rd, ko;
  const L0Item(this.id, this.de, this.rd, this.ko);
}

/// 상황 묶음 하나 — 12문장 안팎, 장소(map_places.json 의 id)에 걸린다(12-13 L0_MAP_GUIDE, 한국어앱 L0Bundle).
class L0Bundle {
  final String id, title, place;
  final List<String> ids;
  const L0Bundle(this.id, this.title, this.place, this.ids);
}

class L0Data {
  /// 옛 「하루 20문장」 기준 — 안내 문구의 날 수 환산과 옛 기록 옮기기에만 쓴다.
  static const perDay = 20;
  static Future<List<L0Item>>? _f;
  static List<L0Bundle> bundles = const [];
  static Future<List<L0Item>> load() => _f ??= () async {
        final all = parse(await rootBundle.loadString(assetPath('assets/data/sentences/de_l0_sentences.json')));
        try {
          final raw = jsonDecode(await rootBundle.loadString(assetPath('assets/data/sentences/de_l0_bundles.json'))) as Map<String, dynamic>;
          bundles = [
            for (final b in (raw['sets'] as List).cast<Map<String, dynamic>>())
              L0Bundle(b['id'] as String, b['title'] as String, b['place'] as String? ?? '', (b['ids'] as List).cast<String>()),
          ];
        } catch (_) {
          bundles = const [];
        }
        await L0Progress.migrate(all);
        return all;
      }();

  static List<L0Item> parse(String raw) => [
        for (final s in (jsonDecode(raw) as Map<String, dynamic>)['sets'] as List)
          for (final x in (s as Map<String, dynamic>)['sentences'] as List)
            L0Item(x['id'] as String, x['de'] as String, x['rd'] as String? ?? '', x['ko'] as String? ?? ''),
      ];

  /// 묶음 수(묶음 표가 없으면 옛 하루 20문장).
  static int dayCount(List<L0Item> all) => bundles.isNotEmpty ? bundles.length : (all.length / perDay).ceil();
  static List<L0Item> newOf(List<L0Item> all, int day) {
    if (bundles.isEmpty) return all.skip((day - 1) * perDay).take(perDay).toList();
    final by = {for (final x in all) x.id: x};
    return [for (final id in bundles[day - 1].ids) if (by[id] != null) by[id]!];
  }

  static List<L0Item> reviewOf(List<L0Item> all, int day) =>
      bundles.isEmpty ? all.take((day - 1) * perDay).toList() : [for (var d = 1; d < day; d++) ...newOf(all, d)];

  /// 묶음 이름(화면 언어로 — 번역 묶음에 들어 있다).
  static String title(int day) => bundles.isEmpty ? trf('{0}일차', ['$day']) : tr(bundles[day - 1].title);

  /// 누적 복습 안내(사용자 원문 2026-11-25, 문장 수만 이 앱 것으로).
  static String message(int day, int total) {
    day = bundles.isEmpty ? day : (reviewOfCount(day) / perDay).floor() + 1; // 묶음 → 옛 날 수로 환산(문구는 그대로)
    if (day >= 10) return trf('놀랍지 않나요? 하루 10~20분이면 2주 만에 {0}문장을 80% 이상 말할 수 있어요.', ['$total']);
    if (day >= 6) return tr('한 주 더 복습하면 80%가 돼요.');
    if (day >= 5) return tr('5일을 채웠어요. 달성률이 50% 이상 올라갈 거예요.');
    return tr('달성률이 10%가 나와도 괜찮아요. 믿고 5일만 누적 복습해 보세요.');
  }

  static int reviewOfCount(int day) => [for (var d = 1; d < day && d <= bundles.length; d++) bundles[d - 1].ids.length].fold(0, (a, b) => a + b);

  static int rate(Set<String> known, List<L0Item> items) =>
      items.isEmpty ? 0 : (items.where((x) => known.contains(x.id)).length * 100 / items.length).round();
}

/// 칭찬 — 얼마 만에 오든, 몇 %든 칭찬한다. 꾸짖는 말은 없다(사용자 지시 2026-11-25).
class L0Cheer {
  static int step(int pct) => pct ~/ 10 * 10;
  static String? rate(int best, int pct) {
    final s = step(pct);
    if (s <= best || s == 0) return null;
    if (s >= 100) return tr('🏆 달성률 100%! 전부 말했어요. 정말 대단해요!');
    if (s >= 80) return trf('🎉 달성률 {0}% 달성! 목표였던 80%를 넘었어요!', ['$s']);
    if (s >= 50) return trf('🎉 달성률 {0}% 달성! 절반을 넘었어요. 입에 붙기 시작했어요.', ['$s']);
    if (s >= 20) return trf('👏 달성률 {0}% 달성! 지난번보다 더 많이 말했어요.', ['$s']);
    return tr('👏 달성률 10% 달성! 첫 고지를 넘었어요. 이대로만 하면 돼요.');
  }

  static String gap(int? gap, int streak) {
    if (gap == null) return tr('🌱 첫 복습을 해냈어요. 시작이 제일 어려운 거예요!');
    if (gap <= 0) return tr('💪 오늘 또 했어요! 한 번 더 한 만큼 입에 더 붙어요.');
    if (gap == 1) return trf('🔥 {0}일째 매일 하고 있어요. 최고예요!', ['$streak']);
    if (gap <= 3) return tr('👍 3일 안에 돌아왔어요. 잊기 전에 딱 맞춰 왔어요!');
    if (gap <= 7) return tr('😊 일주일 안에 돌아왔어요. 다시 온 게 제일 잘한 거예요!');
    return tr('🤗 다시 돌아왔어요! 돌아온 것만으로 충분히 잘했어요.');
  }

  static String _day(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// 복습 한 번을 기록하고 칭찬 줄들을 돌려준다.
  static Future<List<String>> record(int pct, {DateTime? now}) async {
    final p = await Prefs.getInstance();
    final today = now ?? DateTime.now();
    final last = DateTime.tryParse(p.getString('l0_last_v1') ?? '');
    final g = last == null
        ? null
        : DateTime(today.year, today.month, today.day).difference(DateTime(last.year, last.month, last.day)).inDays;
    var streak = p.getInt('l0_streak_v1') ?? 0;
    streak = g == null ? 1 : (g == 0 ? (streak < 1 ? 1 : streak) : (g == 1 ? streak + 1 : 1));
    final best = p.getInt('l0_best_v1') ?? 0;
    final r = rate(best, pct);
    await p.setString('l0_last_v1', _day(today));
    await p.setInt('l0_streak_v1', streak);
    if (step(pct) > best) await p.setInt('l0_best_v1', step(pct));
    return [?r, gap(g, streak)];
  }
}

/// 기록 — 말할 수 있는 문장(문장 번호), 새 문장을 본 날, 누적 복습을 마친 날.
class L0Progress {
  static Future<Set<String>> _get(String k) async => ((await Prefs.getInstance()).getStringList(k) ?? const []).toSet();
  static Future<Set<String>> known() => _get('l0_known_v1');
  // 묶음 기록(12-13) — 옛 날 기록(l0_days_v1·l0_reviewed_v1)은 migrate 가 한 번 옮기고 그대로 둔다.
  static Future<Set<String>> days() => _get('l0_bundles_v1');
  static Future<Set<String>> reviewed() => _get('l0_breviewed_v1');

  /// 옛 「하루 20문장」 기록 → 묶음 기록. 본 날의 문장을 모두 포함한 묶음을 「열어 봄·복습함」으로 옮긴다.
  static Future<void> migrate(List<L0Item> all) async {
    final p = await Prefs.getInstance();
    if (L0Data.bundles.isEmpty || p.getBool('l0_migrated_v2') == true) return;
    final oldDays = (p.getStringList('l0_days_v1') ?? const []).map(int.tryParse).whereType<int>();
    final seen = <String>{for (final d in oldDays) ...all.skip((d - 1) * L0Data.perDay).take(L0Data.perDay).map((x) => x.id)};
    final got = <String>{...?p.getStringList('l0_bundles_v1')};
    final rev = <String>{...?p.getStringList('l0_breviewed_v1')};
    for (var n = 1; n <= L0Data.bundles.length; n++) {
      if (L0Data.bundles[n - 1].ids.every(seen.contains)) {
        got.add('$n');
        if (n > 1) rev.add('$n');
      }
    }
    await p.setStringList('l0_bundles_v1', got.toList());
    await p.setStringList('l0_breviewed_v1', rev.toList());
    await p.setBool('l0_migrated_v2', true);
  }
  static Future<void> _add(String k, String v) async {
    final p = await Prefs.getInstance();
    await p.setStringList(k, ({...?p.getStringList(k), v}).toList());
  }

  static Future<void> markDay(int day) => _add('l0_bundles_v1', '$day');
  static Future<void> markReviewed(int day) => _add('l0_breviewed_v1', '$day');
  static Future<void> setKnown(String id, bool ok) async {
    final p = await Prefs.getInstance();
    final s = (p.getStringList('l0_known_v1') ?? const []).toSet();
    ok ? s.add(id) : s.remove(id);
    await p.setStringList('l0_known_v1', s.toList());
  }
}

const _green = Color(0xFF2A9D74);
const _greenBg = Color(0xFFE2F5EC);

/// 달성률 막대 — 왼쪽 「달성률」, 가운데 막대, 오른쪽 %.
class L0Meter extends StatelessWidget {
  final int pct;
  const L0Meter(this.pct, {super.key});
  @override
  Widget build(BuildContext context) => Row(children: [
        Text(tr('달성률'), style: const TextStyle(fontSize: 12.5, color: AppColors.gualdaDeep, fontWeight: FontWeight.w700)),
        const SizedBox(width: 10),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(value: pct / 100, minHeight: 10, backgroundColor: AppColors.gualda, color: _green),
          ),
        ),
        const SizedBox(width: 10),
        Text('$pct%', key: const ValueKey('l0-rate'), style: const TextStyle(fontSize: 14, color: AppColors.tinta, fontWeight: FontWeight.w800)),
      ]);
}

/// 첫 화면 — 날짜 목록.
class L0CourseScreen extends StatefulWidget {
  const L0CourseScreen({super.key});
  @override
  State<L0CourseScreen> createState() => _L0CourseScreenState();
}

class _L0CourseScreenState extends State<L0CourseScreen> {
  List<L0Item>? _all;
  Set<String> _known = {}, _days = {}, _rev = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final all = await L0Data.load();
    final k = await L0Progress.known(), d = await L0Progress.days(), r = await L0Progress.reviewed();
    if (mounted) {
      setState(() {
        _all = all;
        _known = k;
        _days = d;
        _rev = r;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final all = _all;
    return Scaffold(
      backgroundColor: AppColors.calDeep,
      appBar: AppBar(title: Text(tr('자주 쓰는 문장')), actions: const [KoReadingToggleAction()]),
      body: all == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: EdgeInsets.fromLTRB(16, 12, 16, 24 + bottomInset(context)),
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: AppColors.cal, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.gualda)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(trf('하루 10~20분, 2주 만에 {0}문장', ['${all.length}']),
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.tinta)),
                    const SizedBox(height: 4),
                    Text(tr('상황 하나에 12문장 안팎. 두 번째 상황부터는 누적 복습이 맨 위에 옵니다. 처음엔 달성률이 10%여도 괜찮아요 — 5일이면 50% 이상, 한 주 더 복습하면 80%가 됩니다.'),
                        style: const TextStyle(fontSize: 13.5, color: AppColors.tintaLight, height: 1.5)),
                    const SizedBox(height: 10),
                    L0Meter(L0Data.rate(_known, all)),
                    const SizedBox(height: 10),
                    Builder(builder: (context) {
                      final seen = [
                        for (var d = 1; d <= L0Data.dayCount(all); d++)
                          if (_days.contains('$d')) ...L0Data.newOf(all, d),
                      ];
                      return SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          key: const ValueKey('l0-review-all'),
                          onPressed: seen.isEmpty
                              ? null
                              : () async {
                                  await openFull(context, (_) => L0ReviewScreen(day: 0, items: seen));
                                  _load();
                                },
                          icon: const Icon(Icons.style_rounded, size: 18),
                          label: Text(seen.isEmpty ? tr('복습 — 첫 상황을 먼저 열어 보세요') : trf('복습 · 플래시카드 {0}문장', ['${seen.length}'])),
                        ),
                      );
                    }),
                  ]),
                ),
                if (L0Data.bundles.any((b) => b.place.isNotEmpty)) ...[
                  const SizedBox(height: 14),
                  _map(all),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
                    child: Text(tr('장소를 누르면 그곳의 상황이 펼쳐져요'), style: const TextStyle(fontSize: 12, color: AppColors.gualdaDeep)),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
                    child: Text(tr('상황 목록 · 위에서부터 차례로'), style: const TextStyle(color: AppColors.gualdaDeep, fontSize: 12.5, fontWeight: FontWeight.w700)),
                  ),
                ] else
                  const SizedBox(height: 12),
                for (var d = 1; d <= L0Data.dayCount(all); d++) _dayRow(all, d),
              ],
            ),
    );
  }

  bool _isDone(int d) => _days.contains('$d') && (d == 1 || _rev.contains('$d'));

  Future<void> _open(int d) async {
    await openPane(context, (_) => L0DayScreen(day: d));
    _load();
  }

  /// 동네 지도 — 핀 = 그 장소의 상황 묶음들, 핀 위 숫자 = 끝낸 묶음 / 묶음 수.
  Widget _map(List<L0Item> all) => FutureBuilder<List<L0Place>>(
        future: L0Place.load(),
        builder: (context, snap) {
          final at = <String, List<int>>{};
          for (var n = 1; n <= L0Data.bundles.length; n++) {
            (at[L0Data.bundles[n - 1].place] ??= []).add(n);
          }
          final places = [for (final p in snap.data ?? const <L0Place>[]) if (at.containsKey(p.id)) p];
          return L0PlaceMap(
            key: const ValueKey('l0-map'),
            places: places,
            total: {for (final p in places) p.id: at[p.id]!.length},
            done: {for (final p in places) p.id: at[p.id]!.where(_isDone).length},
            onTap: (p) => showModalBottomSheet<void>(
              context: context,
              showDragHandle: true,
              backgroundColor: AppColors.cal,
              builder: (sheet) => SafeArea(
                child: ListView(shrinkWrap: true, padding: const EdgeInsets.fromLTRB(16, 0, 16, 16), children: [
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(children: [
                      Text(p.emoji, style: const TextStyle(fontSize: 26)),
                      const SizedBox(width: 10),
                      Expanded(child: Text(p.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.tinta))),
                    ]),
                  ),
                  for (final n in at[p.id]!)
                    ListTile(
                      key: ValueKey('l0-sheet-$n'),
                      contentPadding: EdgeInsets.zero,
                      leading: _isDone(n) ? const Icon(Icons.check_circle_rounded, color: _green) : CircleAvatar(radius: 14, backgroundColor: AppColors.calDeep, child: Text('$n', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.tinta))),
                      title: Text(L0Data.title(n), style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.tinta)),
                      subtitle: Text(trf('새 문장 {0}개', ['${L0Data.newOf(all, n).length}'])),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () {
                        Navigator.pop(sheet);
                        _open(n);
                      },
                    ),
                ]),
              ),
            ),
          );
        },
      );

  Widget _dayRow(List<L0Item> all, int d) {
    final done = _isDone(d);
    final nw = L0Data.newOf(all, d);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: AppColors.cal,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: AppColors.gualda)),
        child: InkWell(
          key: ValueKey('l0-day-$d'),
          borderRadius: BorderRadius.circular(12),
          onTap: () => _open(d),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            child: Row(children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: done ? _greenBg : AppColors.calDeep, borderRadius: BorderRadius.circular(11)),
                child: done
                    ? const Icon(Icons.check_rounded, color: _green)
                    : Text('$d', style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.tinta, fontSize: 16)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(L0Data.title(d), style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, color: AppColors.tinta)),
                  Text(
                    d == 1 ? trf('새 문장 {0}개', ['${nw.length}']) : trf('누적 복습 {0}문장 → 새 문장 {1}개', ['${L0Data.reviewOf(all, d).length}', '${nw.length}']),
                    style: const TextStyle(fontSize: 12.5, color: AppColors.gualdaDeep),
                  ),
                ]),
              ),
              const Icon(Icons.chevron_right_rounded, color: AppColors.gualdaDeep),
            ]),
          ),
        ),
      ),
    );
  }
}

/// 하루 화면 — (2일차부터) 누적 복습 상자가 맨 위, 그 아래 새 문장 카드.
class L0DayScreen extends StatefulWidget {
  final int day;
  const L0DayScreen({super.key, required this.day});
  @override
  State<L0DayScreen> createState() => _L0DayScreenState();
}

class _L0DayScreenState extends State<L0DayScreen> {
  List<L0Item>? _all;
  Set<String> _known = {}, _rev = {};

  @override
  void initState() {
    super.initState();
    _load();
    L0Progress.markDay(widget.day);
    Usage.l0Day(widget.day);
  }

  @override
  void dispose() {
    TtsService.instance.stop();
    super.dispose();
  }

  Future<void> _load() async {
    final all = await L0Data.load();
    final k = await L0Progress.known(), r = await L0Progress.reviewed();
    if (mounted) {
      setState(() {
        _all = all;
        _known = k;
        _rev = r;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final all = _all, d = widget.day;
    if (all == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final nw = L0Data.newOf(all, d), prev = L0Data.reviewOf(all, d);
    return Scaffold(
      backgroundColor: AppColors.calDeep,
      appBar: AppBar(title: Text(L0Data.title(d)), actions: const [KoReadingToggleAction()]),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16, 12, 16, 24 + bottomInset(context)),
        children: [
          if (prev.isNotEmpty)
            Container(
              key: const ValueKey('l0-review-box'),
              margin: const EdgeInsets.only(bottom: 4),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: _greenBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: _green)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Text(tr('누적 복습'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.tinta)),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
                    decoration: BoxDecoration(color: _green, borderRadius: BorderRadius.circular(99)),
                    child: Text(tr('필수'), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Colors.white)),
                  ),
                  const Spacer(),
                  if (_rev.contains('$d')) const Icon(Icons.check_circle_rounded, color: _green, size: 20),
                ]),
                const SizedBox(height: 6),
                Text(L0Data.message(d, all.length), style: const TextStyle(fontSize: 13.5, color: AppColors.tinta, height: 1.5)),
                const SizedBox(height: 10),
                L0Meter(L0Data.rate(_known, prev)),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    key: const ValueKey('l0-review-start'),
                    style: FilledButton.styleFrom(backgroundColor: _green),
                    onPressed: () async {
                      await openFull(context, (_) => L0ReviewScreen(day: d, items: prev));
                      _load();
                    },
                    child: Text(trf('지금까지 배운 {0}문장 다시 말해 보기', ['${prev.length}'])),
                  ),
                ),
              ]),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 12, 4, 8),
            child: Row(children: [
              Expanded(
                child: Text(trf('새 문장 {0}개 · 누르면 들려요', ['${nw.length}']),
                    style: const TextStyle(color: AppColors.gualdaDeep, fontSize: 12.5, fontWeight: FontWeight.w700)),
              ),
              OutlinedButton.icon(
                key: const ValueKey('l0-day-review'),
                onPressed: () async {
                  await openFull(context, (_) => L0ReviewScreen(day: 0, items: nw));
                  _load();
                },
                icon: const Icon(Icons.style_rounded, size: 18),
                label: Text(tr('복습')),
              ),
            ]),
          ),
          for (final x in nw) _card(x),
        ],
      ),
    );
  }

  Widget _card(L0Item x) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Material(
          color: AppColors.cal,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: AppColors.gualda)),
          child: InkWell(
            key: ValueKey('l0-s-${x.id}'),
            borderRadius: BorderRadius.circular(12),
            onTap: () => TtsService.instance.speak(l0Speakable(x.de)),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 11, 10, 11),
              child: Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(l0Shown(x.de), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.tinta, height: 1.35)),
                    KoReadingText(l0Shown(x.rd), style: const TextStyle(fontSize: 12.5, color: AppColors.gualdaDeep)),
                    const SizedBox(height: 2),
                    Text(x.ko, style: const TextStyle(fontSize: 14, color: AppColors.tintaLight)),
                  ]),
                ),
                const Icon(Icons.volume_up_rounded, color: AppColors.gualdaDeep, size: 20),
              ]),
            ),
          ),
        ),
      );
}

/// `{name}` 자리 — 화면에는 「…」, 읽을 때는 비운다(학습자 이름을 넣어 말하는 문장).
String l0Shown(String s) => s.replaceAll('{name}', '…');
String l0Speakable(String s) => s.replaceAll('{name}', '');

/// 누적 복습 — 플래시카드. 뜻을 보고 말해 본 뒤 뒤집고, 아는 문장만 체크. 「달성률 보기」로 언제든 끝낸다.
class L0ReviewScreen extends StatefulWidget {
  /// 0 = 날짜에 묶이지 않은 자유 복습(「복습을 마친 날」로 적지 않는다).
  final int day;
  final List<L0Item> items;
  const L0ReviewScreen({super.key, required this.day, required this.items});
  @override
  State<L0ReviewScreen> createState() => _L0ReviewScreenState();
}

class _L0ReviewScreenState extends State<L0ReviewScreen> {
  int _i = 0;
  bool _back = false, _done = false;
  Set<String> _known = {};
  List<String> _cheer = const [];

  @override
  void initState() {
    super.initState();
    L0Progress.known().then((k) {
      if (mounted) setState(() => _known = k);
    });
  }

  @override
  void dispose() {
    TtsService.instance.stop();
    super.dispose();
  }

  Future<void> _finish() async {
    final pct = L0Data.rate(_known, widget.items);
    if (widget.day > 0) await L0Progress.markReviewed(widget.day);
    final c = await L0Cheer.record(pct);
    if (mounted) {
      setState(() {
        _done = true;
        _cheer = c;
      });
    }
  }

  void _flip() {
    setState(() => _back = !_back);
    if (_back) TtsService.instance.speak(l0Speakable(widget.items[_i].de));
  }

  Future<void> _mark(bool ok) async {
    final x = widget.items[_i];
    await L0Progress.setKnown(x.id, ok);
    if (!mounted) return;
    setState(() => ok ? _known.add(x.id) : _known.remove(x.id));
    if (_i + 1 >= widget.items.length) {
      await _finish();
    } else {
      setState(() {
        _i++;
        _back = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.items, pct = L0Data.rate(_known, items);
    if (_done) {
      return Scaffold(
        backgroundColor: AppColors.calDeep,
        appBar: AppBar(title: Text(tr('달성률'))),
        body: Padding(
          padding: EdgeInsets.fromLTRB(20, 24, 20, 24 + bottomInset(context)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text('$pct%', key: const ValueKey('l0-result'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 54, fontWeight: FontWeight.w900, color: _green)),
            Text(trf('{0}문장 가운데 {1}문장을 말할 수 있어요', ['${items.length}', '${items.where((x) => _known.contains(x.id)).length}']),
                textAlign: TextAlign.center, style: const TextStyle(fontSize: 14, color: AppColors.tintaLight)),
            const SizedBox(height: 20),
            for (final c in _cheer)
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: _greenBg, borderRadius: BorderRadius.circular(12)),
                child: Text(c, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.tinta, height: 1.45)),
              ),
            const Spacer(),
            FilledButton(key: const ValueKey('l0-result-close'), onPressed: () => Navigator.pop(context), child: Text(tr('닫기'))),
          ]),
        ),
      );
    }
    final x = items[_i];
    return Scaffold(
      backgroundColor: AppColors.calDeep,
      appBar: AppBar(
        title: Text('${_i + 1} / ${items.length}'),
        actions: [
          const KoReadingToggleAction(),
          TextButton(key: const ValueKey('l0-review-end'), onPressed: _finish, child: Text(tr('달성률 보기'))),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.fromLTRB(16, 12, 16, 24 + bottomInset(context)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          L0Meter(pct),
          const SizedBox(height: 12),
          Expanded(
            child: Material(
              color: AppColors.cal,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: AppColors.gualda)),
              child: InkWell(
                key: const ValueKey('l0-card'),
                borderRadius: BorderRadius.circular(16),
                onTap: _flip,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text(x.ko, textAlign: TextAlign.center, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.tinta, height: 1.4)),
                    const SizedBox(height: 18),
                    if (_back) ...[
                      Text(l0Shown(x.de), key: const ValueKey('l0-card-answer'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.rojoDeep, height: 1.35)),
                      const SizedBox(height: 6),
                      KoReadingText(l0Shown(x.rd), textAlign: TextAlign.center, style: const TextStyle(fontSize: 14, color: AppColors.gualdaDeep)),
                    ] else
                      Text(tr('독일어로 말해 본 뒤 카드를 누르세요'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 13.5, color: AppColors.gualdaDeep)),
                  ]),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: OutlinedButton(key: const ValueKey('l0-no'), onPressed: () => _mark(false), child: Text(tr('아직이에요')))),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton(
                key: const ValueKey('l0-yes'),
                style: FilledButton.styleFrom(backgroundColor: _green),
                onPressed: () => _mark(true),
                child: Text(tr('말할 수 있어요')),
              ),
            ),
          ]),
        ]),
      ),
    );
  }
}

/// 묶음 이름 목록(de_l0_bundles.json 과 같게) — 번역 원본(extract_ui)에 뽑히게 글자 그대로 둔다. 묶음 표를 바꾸면 여기도.
List<String> l0BundleTitles() => [
      tr('첫 인사와 안부'),
      tr('고마워요와 미안해요'),
      tr('이름과 모르는 것 묻기'),
      tr('지금 어디야'),
      tr('무슨 일이야'),
      tr('이제 가야 해'),
      tr('몸이 안 좋을 때'),
      tr('가족과 사랑 표현'),
      tr('이거 좋은데요'),
      tr('식당에서 주문'),
      tr('일 처리와 결정'),
      tr('되묻고 방법 묻기'),
      tr('약속과 다음에 봐'),
      tr('축하와 맞장구'),
      tr('오해와 말다툼'),
      tr('친구에게 건네는 말'),
      tr('그 사람 이야기'),
      tr('누구 말이야'),
      tr('그렇구나 반응'),
      tr('같이 가자 같이 하자'),
    ];
