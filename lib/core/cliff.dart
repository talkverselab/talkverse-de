import 'l10n.dart';
/// 절벽구간 숫자 한 곳 — 절벽 단어 화면·앱 소개가 같이 쓴다.
/// 2026-12-02 확정(자주 쓰는 5,000 원형을 100%로 본 낱말 단위 다섯 단계): L0 1~70 · L1 71~399 · L2 400~720 · L3 721~1,444 · L4 1,445~2,504,
/// 2,505위부터는 학습범위 밖. 단어표 `assets/data/freq/lang_de_top.csv` 는 tools/freq/app_wordlist_de.py 가 이 끝 순위로 만든다 — 바꾸면 둘을 같이.
///
/// 내부 키(CSV level)는 R1~R6 — 화면에는 나오지 않는다. R1(1~53)·R2(54~70)는 둘 다 화면 「L0」, R3~R6 = L1~L4.
/// 옛 단어표(1,500, 끝 순위 81·111·280·822)에서 쓰던 R1~R5 키를 그대로 두고 L4 몫으로 R6 만 더했다. 낱말의 학습 기록
/// (퀴즈 오답 `word_quiz_wrong`·외운 낱말 `memorized_words`)은 낱말 글자로 저장되므로 낱말이 다른 단계로 옮겨도 그대로 남는다.
const kWordCliffs = [53, 70, 399, 720, 1444, 2504]; // R1~R6 의 끝 순위

/// 단어표 끝 = 학습범위 끝.
const kWordListEnd = 2504;
const kWordCap = kWordListEnd;

/// 화면 단계(L0~L4) — 이름 · 내부 키 · 끝 순위 · 그 순위까지의 누적 %(5,000 원형 분모, data/freq/progress_de.json).
class CliffBand {
  final String name;
  final List<String> keys;
  final int from, to, cumPct;
  const CliffBand(this.name, this.keys, this.from, this.to, this.cumPct);
  int get words => to - from + 1;
}

const kCliffBands = [
  CliffBand('L0', ['R1', 'R2'], 1, 70, 60),
  CliffBand('L1', ['R3'], 71, 399, 82),
  CliffBand('L2', ['R4'], 400, 720, 87),
  CliffBand('L3', ['R5'], 721, 1444, 93),
  CliffBand('L4', ['R6'], 1445, 2504, 96),
];

/// 화면 표기(2026-12-03 사용자 확정 — 기준 vi 458595c 「L0A·L0B 구분을 없애 L0~L4 다섯 단계로」).
/// 절벽 구간 키 R1~R6 → 화면 L0·L0·L1·L2·L3·L4. 화면에 L0A·L0B 는 쓰지 않는다. 내부 키·CSV level 은 그대로.
const kCliffNames = ['L0', 'L0', 'L1', 'L2', 'L3', 'L4'];
String cliffLabel(String key) {
  final m = RegExp(r'^R([1-6])$').firstMatch(key);
  return m == null ? key : kCliffNames[int.parse(m.group(1)!) - 1];
}

/// 학습범위 밖 낱말의 내부 키 — 옛 단어표에 있던 낱말을 지우지 않고 뒤에 붙인 줄(낱말 풀이·퀴즈에는 나오고 절벽 단어 단계에는 안 든다).
const kOutOfRange = 'X';

/// 회화 단계 키 → 화면 글자. 회화 단계 이름은 L1~L4 뿐이라 R0(왕초보)·R5(절벽 밖)는 번호 없이 한글 이름만 쓴다
/// (편을 다른 단계로 옮기는 것은 사용자 확정 뒤). 편 id(r1_)·경로(dialogues/R1/)·열람 기록 id 는 그대로.
String levelLabel(String key) {
  if (key == 'R0' || key == 'R5') return '';
  final m = RegExp(r'^R([1-4])$').firstMatch(key);
  return m == null ? key : 'L${m.group(1)}';
}

/// 언어감각 급 → 화면 「1단계」(영어 Stage 1). 「S」「급」「스텝」은 쓰지 않는다 — 이용권 혜택 줄과 같은 이름(12-09 화면 리뷰).
/// 내부 id·열람 기록 id 는 `L<n>` 그대로. 번호 = 원고에 놓인 차례([ids] = 화면에 보이는 급 id 를 차례대로, 1부터). [ids] 에 없으면 id 의 숫자.
String senseLabel(String id, [List<String> ids = const []]) {
  final pos = ids.indexOf(id);
  if (pos >= 0) return trf('{0}단계', [pos + 1]);
  final m = RegExp(r'^L(\d+)$').firstMatch(id);
  return m == null ? id : trf('{0}단계', [int.parse(m.group(1)!)]);
}

/// 한 단원 = 20어.
const kWordUnit = 20;
