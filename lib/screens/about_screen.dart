import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';

import '../core/cliff.dart';
import '../core/l10n.dart';
import '../core/platform.dart';
import '../core/theme.dart';
import '../widgets/spanish_decor.dart';

/// 앱 소개 — 이 앱의 뼈대인 **절벽구간**과 다섯 단계(L0~L4)를 설명한다(2026-12-02 확정 기준 · 두 화면은 레일 맨 아래·폰은 프로필 → 정보).
/// 공개 저장소 규칙: 말뭉치 제공처·작품 이름은 적지 않는다.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.washi,
        appBar: AppBar(
          title: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(tr('앱 소개'), style: const TextStyle(color: AppColors.sumi, fontSize: 16, fontWeight: FontWeight.w800)),
            const SizedBox(height: 2),
            Text(tr('절벽구간 — 이 앱이 단어를 나누는 기준'), style: const TextStyle(color: AppColors.sumiLight, fontSize: 10, letterSpacing: 1)),
          ]),
        ),
        body: ListView(
          padding: EdgeInsets.fromLTRB(16, 12, 16, 24 + bottomInset(context)),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: AppColors.washiDeep, border: Border.all(color: AppColors.line), borderRadius: BorderRadius.circular(8)),
              child: Text(
                tr('독일어권 영화·드라마 대사에서 자주 나오는 말은 아주 적습니다. 가장 자주 나오는 70개 낱말이 대사의 약 60%를 차지하고, 399개면 약 82%입니다. 그 뒤로는 단어를 아무리 더 외워도 들리는 비율이 조금씩만 오릅니다 — 이 급한 경사를 「절벽」이라 부르고, 절벽이 꺾이는 자리마다 단계(L0~L4)를 나눕니다.'),
                style: const TextStyle(color: AppColors.sumi, fontSize: 14, height: 1.6),
              ),
            ),
            const SizedBox(height: 18),
            _H(tr('1. 다섯 단계')),
            _P(tr('L0 — 화자들이 가장 많이 쓰는 문장. 「자주 쓰는 문장」 과정으로 익힙니다.')),
            _P(tr('L1 — 챗으로 갈 수 있는 교두보. 짧은 채팅을 주고받습니다.')),
            _P(tr('L2 — 친구를 만들 수 있는 교두보. 조금 더 긴 채팅과 대화.')),
            _P(tr('L3 — 일상 회화가 됩니다. 장면이 있는 회화.')),
            _P(tr('L4 — 원하는 분야의 이야기를 할 수 있습니다.')),
            const SizedBox(height: 10),
            _H(tr('2. 절벽구간')),
            const _CliffTable(),
            const SizedBox(height: 18),
            _H(tr('3. 어떻게 나눴나')),
            _P(tr('말뭉치 — 독일·오스트리아·스위스에서 제작한 영화·드라마의 대사 자막 약 2만 6천 개(낱말 약 1억 1,800만 개). 외국 작품의 번역 더빙은 뺐습니다.')),
            _P(tr('빈도 — 낱말을 사전형으로 모아 센 횟수 ÷ 전체 횟수. 가중치 없음.')),
            _P(tr('단계 — 자주 쓰는 5,000 낱말을 100%로 놓고 빈도순으로 누적합니다. L0 는 전체의 60%까지, L1 은 L0 를 뺀 나머지의 55%까지입니다. L2·L3 는 그 뒤 나머지의 60%까지를 덮는 몫이 같게 둘로 나눴고, L4 는 L1 뒤 나머지의 80% 자리(2,504위)에서 끝납니다(2026-12-02 확정).')),
            const SizedBox(height: 18),
            _H(tr('4. 앱에서 쓰는 곳')),
            _P(tr('절벽 단어 — L0→L4 순서로 20어씩 한 단원. 「회화 단어 포함」을 누르면 이 앱의 회화에 나오는 단어가 「회화」 구간으로 뒤에 붙습니다.')),
            _P(tr('회화 — 문장의 낱말을 누르면 단어창이 열립니다. 밑줄이 있는 말이 단어장에 있는 말입니다.')),
            const SizedBox(height: 24),
            const BrushDivider(),
            const SizedBox(height: 10),
            Center(child: Text(tr('절벽 v3 · 2026-12-02'), style: const TextStyle(color: AppColors.sumiLight, fontSize: 11, letterSpacing: 2))),
          ],
        ),
      );
}

class _H extends StatelessWidget {
  final String text;
  const _H(this.text);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text, style: const TextStyle(color: AppColors.sumi, fontSize: 16, fontWeight: FontWeight.w800)),
      );
}

class _P extends StatelessWidget {
  final String text;
  const _P(this.text);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text, style: const TextStyle(color: AppColors.sumiLight, fontSize: 13, height: 1.55)),
      );
}

/// 구간표 — L0~L4: 순위 범위 · 낱말 수 · 누적 %. 숫자는 cliff.dart 의 kCliffBands.
class _CliffTable extends StatelessWidget {
  const _CliffTable();

  static const _colors = [AppColors.beni, AppColors.beniLight, AppColors.kinDeep, AppColors.matcha, AppColors.muted];
  static String _n(int v) => v.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]},');

  @override
  Widget build(BuildContext context) {
    final rows = <(String, String, String, String)>[
      for (final b in kCliffBands) (b.name, '${_n(b.from)}-${_n(b.to)}', _n(b.words), trf('약 {0}%', [b.cumPct])),
    ];
    return Container(
      decoration: BoxDecoration(border: Border.all(color: AppColors.line), borderRadius: BorderRadius.circular(8)),
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
          child: Row(children: [
            for (var i = 0; i < 5; i++)
              Expanded(
                child: Container(height: 10, margin: EdgeInsets.only(right: i < 4 ? 2 : 0), decoration: BoxDecoration(color: _colors[i], borderRadius: BorderRadius.circular(2))),
              ),
          ]),
        ),
        for (var i = 0; i < rows.length; i++)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(border: Border(top: BorderSide(color: AppColors.line, width: i == 0 ? 0 : 0.6))),
            child: Row(children: [
              Container(
                width: 36,
                padding: const EdgeInsets.symmetric(vertical: 2),
                alignment: Alignment.center,
                decoration: BoxDecoration(color: _colors[i], borderRadius: BorderRadius.circular(2)),
                child: Text(rows[i].$1, style: const TextStyle(color: AppColors.washi, fontSize: 10, fontWeight: FontWeight.w800)),
              ),
              const SizedBox(width: 10),
              Expanded(child: Text(rows[i].$2, style: const TextStyle(color: AppColors.sumi, fontSize: 13, fontWeight: FontWeight.w700))),
              SizedBox(width: 56, child: Text(trf('{0}어', [rows[i].$3]), textAlign: TextAlign.right, style: const TextStyle(color: AppColors.sumiLight, fontSize: 12))),
              SizedBox(width: 92, child: Text(trf('누적 {0}', [rows[i].$4]), textAlign: TextAlign.right, style: const TextStyle(color: AppColors.sumi, fontSize: 12, fontWeight: FontWeight.w700))),
            ]),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
          child: Text(
            tr('사전형 1개 = 낱말 1개(관사·전치사도 각각). 누적 비율은 자주 쓰는 5,000 낱말을 100%로 본 값입니다. 2,505위부터는 학습범위 밖입니다. 활용형·감탄음·음향 자막처럼 가르치지 않는 낱말은 순위에는 들어 있지만 단어 화면에는 나오지 않습니다.'),
            style: const TextStyle(color: AppColors.sumiLight, fontSize: 11, height: 1.5),
          ),
        ),
      ]),
    );
  }
}
