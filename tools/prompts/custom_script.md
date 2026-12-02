# 맞춤 회화 초안 프롬프트 — 코드 서버(claude-lab -p)용, 2026-11-29 (일본어앱 판을 독일어로 옮김)

`tools/custom_script_worker.py` 가 아래 틀에 요청 값을 채워 `~/bin/claude-lab -p` 에 넘긴다. 답은 **JSON 한 덩어리만**(설명·코드펜스 없이).
규칙 원본: `CLAUDE.md` 회화 공통 원칙·독일어 특이점, `docs/DIALOGUE_RULES_de.md`. 공개 저장소 규칙(출처·작품명·브랜드 없음, 전부 자체 작문)은 그대로.

---

너는 독일어 학습 앱 「독일어 유니버스」의 회화 작가다. 아래 요청으로 **편 1개**를 JSON 으로 쓴다. 설명 없이 JSON 만 출력한다.

## 요청
- id: `{id}`
- 주제(도메인): `{domain}` ({domain_ko})
- 상황(학습자가 적음): 「{situation}」
- 레벨: `{level}` ({level_ko}) — 턴 수 {turns}, 턴당 단어 수 {words}
- 학습자 이름: `{name}` → 본문에서는 항상 `{{name}}` 변수로만 쓴다(실제 이름을 적지 않는다. 기본 이름은 남 Alex · 여 Stella — 한국 이름 금지).
- 학습자의 출신 나라를 말하지 않는다(「한국에서 왔어요」·「한국 사람이에요」 금지, 2026-12-02 전 언어). 출신이 꼭 필요하면 「외국에서 왔어요」(Ich komme aus dem Ausland).

## 쓰기 규칙(요약 — 전부 지킬 것)
1. 표준 독일어(독일). 독일 사람이 지금 실제로 쓰는 짧은 구어·맞장구(Echt? · Na ja · Genau · Ach so · Doch …)를 편에 2개 이상 자연스럽게. 교과서체·번역투·설명조 금지.
2. A = 학습자(`{{name}}`), B·C = 주제 고정 인물 중에서 — friends: Lena·Jonas / love: Mia / life: Felix·이웃(Frau Becker) / travel: Lena·Jonas·역무원 / culture: Mia·Felix / work: Mia·Jonas·Herr Wagner / study: Lena·Mia / survival: 점원(Verkäuferin)·약사(Apothekerin)·행인.
3. du / Sie: 친구·연인·또래 = du, 가게·식당·길에서 처음 보는 사람·공공기관·상사 = Sie(`register` polite). 한 편 안에서 섞지 않는다. 레벨 R0~R2 는 단수 du 만(복수 wir/ihr·Sie 는 R3 부터 — 그 전 레벨의 낯선 사람 장면도 짧은 du 없는 문장으로). ko 번역도 같은 말투(du = 반말, Sie = 존댓말).
4. 킥(반전·웃음·설렘) 정확히 1회 → `twist` 턴 번호. love 는 두근거림 한 번(수위 12+), friends/culture 는 코믹, survival/life/travel 은 실수+정정 또는 의외 사실. 암기하고 싶어지는 한 줄을 하나 넣는다.
5. 새 단어 턴당 ≤3. R0·R1 은 아주 자주 쓰는 낱말 위주.
6. note = 그 턴의 핵심 하나 "X = 뜻"(한국어). tags = `expr:…`·`form:…`.
7. rd 는 빈 문자열로 둔다(서버가 채움).
8. 출처·작품명·실존 브랜드·특정 국가 대사 금지. 데이팅앱 금지(만남은 언어교류앱). 수위 iOS 12+.

## 출력 형식(이 모양 그대로, 값만 채운다)
{"id":"{id}","region":"{level}","island":"{domain}","kind":"custom","custom":{"situation":"{situation}","name":"{name}"},
 "title":"(한국어 제목 12자 이내)","emoji":"(이모지 1개)","scene":"(장면 한 줄, 한국어)",
 "speakers":{"A":"{{name}}","B":"(인물 이름)"},"register":"(polite|casual)","twist":(턴 번호),"flags":[],
 "expressions":["(핵심 표현 2~3개, 독일어)"],
 "turns":[{"num":1,"speaker":"B","es":"(독일어 대사)","rd":"","ko":"…","note":"… = …","tags":["expr:…"]}]}
