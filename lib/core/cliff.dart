/// 절벽구간 숫자 한 곳 — 절벽 단어 화면·앱 소개가 같이 쓴다(2026-11-07).
/// 공식 경계(레마+품사 원 순위): 89 · 130 · 317 · 1,084(누적 55/60/70/80%).
/// 앱 단어표는 같은 기본형을 합치고 이름을 뺀 목록이라 경계가 앞당겨진다 — `kWordCliffs`.
const kRawCliffs = [89, 130, 317, 1084];
const kWordCliffs = [81, 111, 280, 822];

/// R5 상한. 단어표는 지금 `kWordListEnd` 까지만 있다(새 단어 작성 동결 — 풀리면 2,000위까지 채운다).
const kWordCap = 2000;
const kWordListEnd = 1500;
const kWordListEndPct = 84; // 원 목록 약 1,950항목 누적

/// 화면 표기(2026-11-29 사용자 「Level 약자로 통일」·「R1은 R0로 R2는 R1으로」, VI_STANDARD §1):
/// 절벽 구간 키 R1~R5 → 화면 L0~L4(한 칸 내림). 내부 키·CSV level 은 그대로.
String cliffLabel(String key) {
  final m = RegExp(r'^R([1-5])$').firstMatch(key);
  return m == null ? key : 'L${int.parse(m.group(1)!) - 1}';
}

/// 회화 단계 키 R0~R5 → 화면 L0~L5(번호 그대로). 편 id(r1_)·경로(dialogues/R1/)·열람 기록 id 는 그대로.
String levelLabel(String key) {
  final m = RegExp(r'^R([0-5])$').firstMatch(key);
  return m == null ? key : 'L${m.group(1)}';
}

/// 언어감각 급 id L1~L10 → 화면 S1~S10(S = 세션, VI_STANDARD §2). 내부 id·열람 기록 id 는 `L<n>` 그대로.
String senseLabel(String id) {
  final m = RegExp(r'^L(\d+)$').firstMatch(id);
  return m == null ? id : 'S${m.group(1)}';
}

/// 한 단원 = 20어.
const kWordUnit = 20;
