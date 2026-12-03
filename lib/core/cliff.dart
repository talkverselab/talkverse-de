/// 절벽구간 숫자 한 곳 — 절벽 단어 화면·앱 소개가 같이 쓴다(2026-11-07).
/// 공식 경계(레마+품사 원 순위): 89 · 130 · 317 · 1,084(누적 55/60/70/80%).
/// 앱 단어표는 같은 기본형을 합치고 이름을 뺀 목록이라 경계가 앞당겨진다 — `kWordCliffs`.
const kRawCliffs = [89, 130, 317, 1084];
const kWordCliffs = [81, 111, 280, 822];

/// R5 상한. 단어표는 지금 `kWordListEnd` 까지만 있다(새 단어 작성 동결 — 풀리면 2,000위까지 채운다).
const kWordCap = 2000;
const kWordListEnd = 1500;
const kWordListEndPct = 84; // 원 목록 약 1,950항목 누적

/// 화면 표기(2026-12-01 사용자 「L0A L0B로 하고 그 다음은 L1 … 회화레벨도 L4까지만」, VI_STANDARD §1 — 기준 vi 579c4b4).
/// 절벽 구간 키 R1~R5 → 화면 L0A·L0B·L1·L2·L3. 내부 키·CSV level 은 그대로.
const kCliffNames = ['L0A', 'L0B', 'L1', 'L2', 'L3'];
String cliffLabel(String key) {
  final m = RegExp(r'^R([1-5])$').firstMatch(key);
  return m == null ? key : kCliffNames[int.parse(m.group(1)!) - 1];
}

/// 회화 단계 키 → 화면 글자. 회화 단계 이름은 L1~L4 뿐이라 R0(왕초보)·R5(절벽 밖)는 번호 없이 한글 이름만 쓴다
/// (편을 다른 단계로 옮기는 것은 사용자 확정 뒤). 편 id(r1_)·경로(dialogues/R1/)·열람 기록 id 는 그대로.
String levelLabel(String key) {
  if (key == 'R0' || key == 'R5') return '';
  final m = RegExp(r'^R([1-4])$').firstMatch(key);
  return m == null ? key : 'L${m.group(1)}';
}

/// 언어감각 급 → 화면 S1~S10(S = 세션, VI_STANDARD §2). 내부 id·열람 기록 id 는 `L<n>` 그대로.
/// 번호 = 원고에 놓인 차례([ids] = 화면에 보이는 급 id 를 차례대로, 1부터) — 서버 원고에서 차례를 바꾸거나
/// 새 세션을 끼워도 번호가 차례대로 붙는다(베트남어앱 기준 2026-12-03). [ids] 가 없거나 거기 없는 id 면 id 의 숫자.
String senseLabel(String id, [List<String> ids = const []]) {
  final pos = ids.indexOf(id);
  if (pos >= 0) return 'S${pos + 1}';
  final m = RegExp(r'^L(\d+)$').firstMatch(id);
  return m == null ? id : 'S${m.group(1)}';
}

/// 한 단원 = 20어.
const kWordUnit = 20;
