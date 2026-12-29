# HANDOFF — talkverse-de (독일어유니버스)

## 지금 상태 (12-29) — 하던 일 없음
- 12-29 문장 카드·찾기 잠금 점검(uk 공통): **구멍 없음**. DB `turns` 에는 `L1.json`(무료 회화에서 뽑은 22편 176문장)만 들어가고, 앱·서버(rev 35) 원고 모두 22편이 무료다. 유료 문장이 섞이면 걸리는 `test/card_lock_test.dart` 추가 — `L1.json` 을 다시 만들거나 무료 편을 바꾸면 이 시험을 볼 것.
- 12-29 이어서 두 곳 고침(다음 빌드부터): ① 청크 검색에서 잠긴 문법 스텝(freeSteps 뒤)의 예문을 뺌 — 지금 문법은 1단계뿐이라 실제로 샌 것은 없고, 서버에 3단계 이상이 올라가면 샜을 것 ② 홈·회화 첫 화면의 「이어서 읽기」 카드가 잠긴 편을 보이지 않음(`CurriculumService.cardDialogue`) — 기간제 이용권이 끝난 뒤 전에 연 유료 편의 첫 대사·그림이 남던 것.
- 기다리는 것: 사용자가 「빌드」라고 하면 빌드(12-25 이후 고친 것 모두 들어감) → 새로 설치해 확인. PC 가 다시 켜지면 build 55 APK 백업. 다음 iOS 업로드 전에 `tools/ios_release.sh` 가 `** EXPORT SUCCEEDED **` 로만 성공을 판단하게 고칠 것.

## 12-29 회화 그림 6편 24컷 더 올림 → 모두 80편 320컷 (빌드 필요 없음)
- l2_n17 · l2_n22 · l3_n07 · l3_n09 · l3_n37 · r3_travel_b1 (고른 장 = READY/klein_conv_de_REDO5·6·7.json 의 picks 를 차례로 합친 것).
- 아직 서버에 0컷인 7편 9컷: l2_n05 3 · l2_n11 2 · l2_n19 1 · l3_n33 2 · r0_life_a2 1·2·3 · **l3_n30 3 · r3_travel_b2 3**(뒤의 둘은 uk 통과였으나 갈색 머리가 Jonas 의 초록 재킷을 입어 두 사람이 섞임 — 보류하고 uk 에 알림). uk 가 통과를 알리면 대사와 맞춰 보고(**머리색과 옷이 맞는지도 볼 것**) 네 컷을 한꺼번에 올림.

## 12-28 밤 회화 그림 18편 72컷 더 올림 → 모두 74편 296컷 (빌드 필요 없음, 원고 rev 35 그대로)
- l2_n06 · l2_n14 · l2_n24 · l3_n16 · l3_n17 · l3_n18 · l3_n22 · l3_n27 · l3_n32 · l3_n39 · l3_n40 · r0_friends_a3 · r1_culture_a2 · r1_travel_a1 · r3_survival_b1 · r4_life_b1 · r5_life_b1 · r5_travel_b1 (고른 장 = READY/klein_conv_de_REDO5.json 과 REDO6.json 의 picks 를 합친 것).
- 그때 남은 13편은 위 항목.

## 12-28 회화 그림 22편 88컷 더 올림 → 모두 56편 224컷 (빌드 필요 없음, 원고 rev 35 그대로)
- l2_n12 · l2_n26 · l3_n05 · l3_n11 · l3_n12 · l3_n14 · l3_n23 · l3_n26 · l3_n28 · l3_n35 · r0_friends_a4 · r0_love_a1 · r1_life_a3 · r1_study_a1 · r1_work_a1 · r3_friends_b1 · r3_life_b2 · r3_survival_b2 · r3_work_b1 · r4_work_b1 · r5_work_b1 (그림 = READY/klein_conv_de_20261228_PASS4) · r0_travel_a1 (PASS3 의 1·2·4컷 + `_redo` 의 cut3_r4b).
- 그때 남은 31편은 위 항목.

## 12-27 회화 그림 18편 72컷 더 올림 → 모두 34편 136컷 (빌드 필요 없음)
- l2_n25 · l2_n30 · l3_n02 · l3_n03 · l3_n06 · l3_n08 · l3_n10 · l3_n15 · l3_n19 · l3_n20 · l3_n24 · l3_n25 · l3_n36 · r1_life_a1 · r1_love_a1 · r1_love_a2 · r3_life_b1 · r4_love_b1 (그림 = READY/klein_conv_de_20261227_PASS3).
- 그때 보류한 r0_travel_a1 · l2_n05 는 위 12-28 항목.

## 12-27 회화 그림 16편 64컷 서버에 올림 (빌드 필요 없음)
- l3_n34 · r3_survival_b3 · l2_n08 · l2_n18 · l3_n01 · l3_n04 · l3_n13 · l3_n21 · l3_n31 · l3_n38 · r0_friends_a1 · r0_love_a2 · l3_n29 · r0_friends_a2 · r0_study_a1 · r1_culture_a1. 올리기 = `~/talkverse/de-art/scene/de/<편>/` 에 두고 `/usr/bin/python3 tools/scene_upload.py <편…>`.
- 그때 보류한 l2_n25 는 위에서 올림, l2_n05 는 위 보류 목록.

## 12-26 WORDFIX4 (뜻풀이 묶음만 서버, 빌드 안 함)
- 뜻 3개 고침: Bulle 「경찰(낮춤말)」→「황소」(낮춤말 뜻을 뺌), Affäre 「불륜」→「사건/스캔들」, Führer 「지도자」→「지도자/안내자」. 20개 언어 함께. 옛 뜻의 번역은 깔린 앱이 찾으므로 `line_extra.json` 에 남김.
- 그대로 둠: Nazi(역사 낱말), schwul(욕설이 아니고 뜻도 맞음). 뺀 낱말 없음. 단어표는 앱에 실려 다음 빌드부터.

## 12-26 회화 그림이 대사보다 앞서 나오던 것 (다음 빌드부터)
- `ArtService.cutNo`: 줄 i·N줄·C장 → 컷 i×C÷N+1(전에는 두 줄에 한 컷). 여자판은 여자판 컷 수로 셈. 시험 `test/scene_cut_test.dart`.
- 전체 시험은 `flutter test --no-pub -j 5` 한 번으로(10초쯤). 여러 프로세스로 나눠 동시에 돌리면 `build/native_assets` 를 두고 부딪친다.

## 12-26 WORDFIX3 낱말 73개·독음 (서버 rev 35, 빌드 안 함)
- 지적 73개 중 72개는 단어표 `ex` 칸(가르치지 않음)이 차 있어 앱이 읽지 않는 줄 — 고칠 것 없음. **단어표를 읽는 도구는 `ex` 가 찬 줄을 건너뛸 것.**
- 단어표 독음 6개 고침(wahrscheinlich·Wahrheit·zwar·Vergangenheit·fordern·wandern). 앞의 셋은 r 이, Vergangenheit 는 ng 가 빠져 있었음.
- `tools/rd_de.py` 규칙 고침(-eig, 앞가지 뒤 st·sp·sch·g, 모음 사이 l, nk, -ern·-eln, 모음 사이 h) → 회화·문법·여행 낱말의 독음 340곳을 바로잡음. 옛 규칙이 만든 글자나 단어표와 어긋난 것만 바꿨고 손으로 쓴 나머지는 그대로.
- 되돌릴 때: 서버 옛 사본 `data/backup/tv_server_rev34_20261226/`.

## 12-26 WORDCHECK2 마·바·사·아·자 (서버 rev 34, 빌드 안 함)
- 마: 회화 칩 낱말 1,080개의 뜻이 20개 언어에 모두 있음. 사: 「표현 = 뜻」 메모 538개가 모두 그 표현이 있는 줄에 있음. 아: `chipGloss`(3fcc74d).
- 바: 핵심 표현 4개(지금 문장에 없던 것)를 고침 — 서버. 「회화」 단어 목록 `conv_words_de.json` 을 다시 만듦(6 → 5개, 앱에만 실려 다음 빌드). **칩을 고치면 `python3 tools/conv_words.py` 도 다시 돌릴 것.**
- 자: 표현 찾기(`ChunkIndexService.search`)가 화면 언어의 뜻에서도 찾음(다음 빌드). 시험 `test/chunk_search_meaning_test.dart`.

## 12-26 낱말을 눌렀을 때 엉뚱한 뜻 (uk WORDCHECK2 2번 · 서버 rev 33 + 뜻풀이 묶음, 빌드 안 함)
- **회화 칩 기본형**: `tools/add_lemmas.py` 가 명사 끝을 잘라 다른 낱말에 붙이고 있었음(Schaum→schauen, Gabel→gab, Fahrrad→fahren). 회화 184편의 칩 7,707개를 모두 읽고 746줄(L1 묶음까지 806칩)을 고침 — 바로잡은 목록 `data/review/lemma_fix.tsv`, 적용 `tools/fix_lemmas.py`. 도구도 품사·대소문자가 맞는 낱말만 붙이게 고침(고친 도구로 전체를 다시 돌려 보지는 않음). 회색 칩은 844 → 약 650.
- **대소문자 짝**(Laden 가게/laden 싣다, Morgen/morgen 등 30쌍): 앱이 대소문자 없이 찾아 늘 앞 낱말의 뜻이 나왔음 → `WordService.lookup` 이 글자 그대로 먼저 찾음. 깔린 앱에서는 약 100개 칩이 다음 빌드 전까지 짝 낱말의 뜻으로 나온다(내일 morgen → 아침).
- **칩의 짧은 뜻**: 한국어 뜻을 먼저 자른 뒤 화면 문구 표에서 찾아, 번역이 없거나 화면 문구 번역이 붙었음 → `chipGloss` 가 낱말로 옮긴 뒤 자른다(다음 빌드).
- **영어가 나오던 것**: 앱은 영어 묶음을 밑에 깔고 낱말 열쇠를 가장 먼저 보므로, 영어에만 있는 낱말 열쇠는 다른 언어에 영어로 나온다. 03:15 에 올린 묶음이 19개 언어 489곳에 그랬고 04:09 에 고침 → `pack_content.py` 가 빈 열쇠를 채우고, 앱도 제 번역을 먼저 본다(다음 빌드).
- 뜻이 하나뿐이라 회화와 어긋나던 흔한 낱말 25개(denn·ja·dann·noch·stehen·süß …)에 둘째 뜻을 더함. 20개 언어는 깔린 앱에도 바로, 한국어 화면은 다음 빌드부터. 남은 것: 드물게 다른 뜻으로 쓰인 낱말(laufen 콧물이 흐르다 등)은 그대로 둠.
- 단어 퀴즈: 보이는 뜻이 정답과 같은 낱말은 보기에 넣지 않음(다음 빌드). 시험 `test/word_meaning_test.dart`. 올리기 전 서버 사본 `data/backup/tv_server_rev32_20261226/`.

## 12-26 낱말 뜻을 20개 화면 언어에서 모두 확인 (뜻풀이 묶음 올림, 빌드 안 함)
- 배우는 낱말 2,173개와 여행 낱말(표 2,196줄)을 언어마다 앱이 찾는 순서대로 뽑아 전부 봄 → 틀린 번역 1,106개 고침(20개 언어). 거의 다 `word_homonym.json`(낱말<탭>뜻)이라 깔린 앱에도 바로 적용.
- 스페인어 c3 묶음에 번역이 한 칸씩 밀린 구간 46줄(räumen~sichern, Hexe 가 「acercarse」)이 있었음 → 원본을 되돌림. 20개 언어 전체 묶음(회화 포함)을 길이 비교로 훑어 밀린 곳은 이 한 곳뿐(짧은 밀림은 못 잡을 수 있음).
- 한국어 뜻 4개도 고침: zwar(~이긴 하지만)·organisieren(조직하다/주선하다)·wozu(무엇을 위해)·fein(고운/섬세한). 한국어 화면에는 다음 빌드부터. 옛 뜻 번역은 그대로 둠.
- 되풀이된 까닭: 한국어 뜻 하나를 여러 독일어 낱말이 나눠 써서(보다 sehen/schauen, 아마 vielleicht/wahrscheinlich) 뒤쪽 낱말이 앞 낱말의 번역을 받음. 새 낱말을 넣을 때 같은 한국어 뜻이 이미 있으면 낱말 열쇠로 가른다.
- 올리기 전 서버 사본 `data/backup/tv_i18n_content_20261226/`. 원어민 확인은 안 함.

## 12-26 단어표 고치기 · 번역이 섞인 낱말 (서버 rev 32 + 뜻풀이 묶음, 빌드 안 함)
- uk 목록 307줄 가운데 304줄은 이미 제외(ex)된 낱말(ficken·verpiss·말뭉치 조각 포함). 고친 것: 뜻 bitte·ganz·angeblich·Bulle(20개 언어 번역도), 영어 칸 sie·gleich, 읽기 Morgen(모어겐)·Nachmittag(나흐미탁) — 읽기는 회화·문법·L0 까지 맞춤. `Tag 탁` 은 회화 50곳이 모두 그 표기라 둠. 자료 번호 db 7. 낱말을 빼거나 철자를 바꾼 것은 없음.
- 뜻을 바꿀 때: 새 뜻 번역은 `content_tr/<코드>/word_fix.json`, 깔린 앱이 찾는 옛 뜻은 `line_extra.json` 에 남긴다(원본에서 사라진 열쇠는 pack 이 빼므로).
- 한국어 뜻이 같은 낱말은 `content_tr/<코드>/word_homonym.json`(「낱말<탭>뜻」)으로 가른다 — 12-26 에 27개 더함(müssen=must, suchen=to look for …). 한국어 뜻은 바꾸지 않아 깔린 앱에도 바로 적용. 주제 단어·알파벳 화면은 낱말을 넘기지 않아 `der Tee` 가 car 로 나왔음 → `UiLang.trWord` 에 낱말을 넘기고 관사를 떼고 찾음(다음 빌드). 번역 없는 낱말 0/2,173(20개 언어).

## 12-26 자료를 다시 채워도 학습 기록 유지 (사용자 「모두 고치기」, 빌드 안 함)
- `seed_loader.dart`: 같은 턴(단계·편·턴 번호)은 쓰던 id 를 그대로 받는다 → 배운 문장·즐겨찾기·복습 횟수(`user_progress`)와 말하기 통과 기록(`speak_best_<id>`)이 함께 이어진다. 없어진 턴의 기록만 버림. 낱말·동사·턴 채우기는 한 트랜잭션. 문장 카드는 id 가 아니라 편 차례·턴 번호로 늘어놓는다.
- 낱말 쪽 문제 없음: 외움은 글자, 틀린 낱말은 소문자 글자, 동사는 원형으로 저장. 자료 번호(`db`)는 안 올림. 이미 지워진 기록은 되살릴 수 없다. 시험 `test/seed_progress_test.dart`.
- 69b4bd1 뒤로 컴파일되지 않던 `integration_test/` 5개(촬영용)를 고침 — 분석 오류 0, 실행은 안 해 봄.
- `test/sync_ask_test.dart` 가 맥이 바쁠 때 몇 번 실패(시간 안에 안 끝남) → 기다리는 한도를 늘림. 일부러 부하를 줘도 다시 나지 않아 원인은 확정 못 함.

## 12-25 켤 때 첫 화면 먼저 (다음 빌드에 들어감, 빌드 안 함)
- `embedInit` 은 기기 설정만 읽고 바로 돌아온다. 낱말 채우기·서버 원고(3초까지)·번역 묶음·그림 목록(처음 설치 8초, 받아 본 기기 3초)은 `_startupWork` 가 함께 하고, 그동안 `embedApp` 이 `StartScreen`(Deutsch + 도는 표시)을 보인다. 단독·통합 앱 같음 — 통합 앱 방식 시험 `test/startup_embedded_test.dart`(서버가 전혀 대답하지 않는 경우).
- 서버 원고가 늦게 오면 번역을 다시 읽고(`UiLang.reload`) 홈·회화 목록을 다시 그린다(`DialogueService.revision` 을 듣는 화면이 없던 것도 고침). 원고 파일은 한 연결로 받는다.
- 실제 기기에서 시간을 재 보지 않음 — 다음 빌드 뒤 새로 설치해 확인할 것.

## 12-25 내려받기 화면 — 단추 이름 맞춤 · 스크롤 (rev 30)
- 안내문 속 「나중에」를 단추 글자와 같게(fil·lo·ms·pt·th), vi 묶음에 빠졌던 「토크버스 필수 회화」 번역도 들어감. 서버 사본 `data/backup/tv_server_rev29_20261225/`. 작은 화면 스크롤은 다음 빌드에 들어감. 시험 `test/sync_screen_test.dart`(20개 언어, 320×568, 글자 1.2배).

## 12-26 낱말 그림 — 정확히 맞을 때만 (빌드 안 함)
- `ArtService` 에서 순위로 찾는 길을 없앰. de 는 화면에서 순위를 넘기는 곳이 없어 순위 때문에 틀린 그림은 0. 대신 대사 속 낱말 그림(`urlInText`)이 대소문자를 무시해 9줄에서 틀린 그림이 나왔다(Guten Morgen→내일, Sie→그녀, fest→축제, `{name}`→이름) — 적힌 대소문자 그대로 찾고, 문장 첫말은 뜻이 갈리지 않을 때만 소문자로도 찾는다. 회화 2,002줄 가운데 39줄의 그림 선택이 바뀜.
- 표기만 다른 같은 말은 `_sameWord`(Okay·moin)에 적는다. 단어표 2,173개와 회화 단어에 사람 이름 없음(Brenner 는 전에 뺌). 시험 `test/word_art_test.dart`.

## 12-25 그림 내려받기 — 「나중에」 뒤 안 묻기 · 설정에서 이어 받기 (rev 31, 빌드 안 함)
- 「나중에」·「그만 받고 앱 열기」·「멈추기」를 고르면(`art_later_v1`) 켤 때 다시 묻지 않는다 — 다 받으면 지워지고, 그 뒤 그림 판이 바뀌면 다시 묻는다. 프로필 · 설정 「그림 내려받기」 = `SyncScreen()`(next 없음): 남은 개수·크기, 받기·멈추기, 오프라인으로 켰으면 그때 목록을 받는다.
- 표시 크기는 서버 파일을 잰 값(단어 그림 17.6KB, 컷 54KB·태블릿 190KB): 전체 폰 약 25MB(전에는 37MB). 그림을 다시 만들면 다시 잴 것.
- 화면 언어를 바꿀 때 번역 표를 먼저 비우지 않고 다 읽은 뒤 한꺼번에 바꾼다(`UiLang._want`). 시험 `test/sync_ask_test.dart`. 서버 사본 `data/backup/tv_server_rev30_20261225/`.

## 12-25 첫 실행 언어 고침 · 빌드 55
- 고른 화면 언어가 없으면 기기 언어로 짐작해(`UiLang.guess`) 내려받기 화면부터 그 말로 나온다. `chosen` 은 false 그대로라 고르기 화면은 나온다. 위젯 시험에서 `UiLang.init` 은 `t.runAsync` 로 감쌀 것 — 이제 번역 파일을 실제로 읽어 가짜 시간 안에서는 끝나지 않고 멈춘다.
- **빌드 55**(fe13645) Zealot https://apps.talkverse.uk/8itFp/1546 — `build_turn.sh` 로 로컬 빌드, 서명은 원래 키 확인. 기기에서 확인한 것은 아님(볼 것: ★ 필수 줄 10편, 첫 실행 내려받기 화면 언어, 월→연 구독 변경). PC 백업은 PC 재개 뒤. **TestFlight 2612251747** 도 같은 앱 내용(fe13645)으로 올림 — 심사 제출 안 함.
- **tv_01 전화번호 끝자리 안 말하기**(사용자 결정, uk 전달) → rev 29. 말하는 숫자는 0140 92 36 까지 — 끝의 7 만 빼면 열 자리가 프랑스 유선번호 꼴이라 58 도 뺐다. Jonas 가 나머지를 직접 누른다(6·7·13번과 장면, 대사 Fable). 제미나이 지적 3건은 반영 안 함(13번 「sechs, drei」 는 틀린 지적 — 36 = drei, sechs). 20개 언어 번역도 바꿈. 서버 사본 `data/backup/tv_server_rev28_20261225/`. 필수 회화는 녹음이 없어 다시 녹음할 줄 없음.
- `tools/ios_release.sh --no-backup` = PC 가 쉬는 동안 백업 건너뛰기. PC 재개 뒤 빌드 55 APK·IPA 백업 남음(빌드 산출물은 지웠으니 APK 는 Zealot 에서 받을 것, IPA 는 안 남음).
- 화면 목록 `tool/usage_catalog.json` 다시 냄(217화면, 회화 184편, 필수 10편 모두 free) — 올리기는 uk. 이 앱은 회화 녹음을 재생하지 않고 늘 기기 음성(`TtsService`)으로 지금 대사를 읽는다 → 대사를 고쳐 바로 올려도 글과 소리가 어긋나지 않음(NOTICES 「대사를 고친 뒤 서버에 올리는 순서」의 ③ 확인).
- 오늘 끝난 것: 필수 회화 10편 rev 27(f5c6e20) · 조연 이름 25편 rev 28(15e57c2) · 문화 점검 `READY/culture/de.md` · 안드로이드 구독(93d31b7, 63add95).

## 12-25 필수 회화 10편 서버 올림 — rev 27 (사용자 승인, uk 전달)
- 제미나이 검수(`gemini_turn.py`, 창 9226 — 모델 표시는 「자동 모드」로 나옴, 3.1 Pro 고정 아님): 프롬프트·답 `data/newdlg/TV/gemini_*_20261225_{a,b}.txt`. 프롬프트 만들기·고칠 줄 고르기는 Opus 5.6(`claude -p --model claude-opus-5-6`). 11줄 고침(02·05·06·07·08·09), 지적 40개는 이유를 적어 반영 안 함(가상 번호 0140 유지 포함).
- 20개 언어 번역 Opus 5.6: `data/i18n/content_tr/<코드>/tv_essential.json`(248문장씩). vi 화면 문구 「토크버스 필수 회화」도 채움.
- 올림: tv_01~05 를 Fable 판으로 교체 + tv_06~10 새로(R1 06·07, R2 08·09·10), 모두 `free`·`series`. 올리기 전 서버 사본 `data/backup/tv_server_rev26_20261225/`(되돌리기: 이 다섯 파일을 assets 에 넣고 tv_06~10 지운 뒤 다시 publish). 올린 뒤 서버에서 다시 읽어 10편 일치 확인.
- ⚠ `tools/free_episodes_de.py --write` 는 필수 회화를 일반 R1 편으로 쳐서 free 를 지운다 — 돌리면 tv_* 의 free 를 다시 켤 것(이번엔 돌린 뒤 되돌림, 다른 편 변화 없음).
- tv_07 은 du/Sie 편이라 app_map 의 flags 에 `duzen`. `tools/tv_rd_fix.py` 를 R1·R2 전체 tv 로 넓히고 읽기 고침 추가.
- 그림·음성은 아직 없음(새로 만드는 것은 승인 밖). 앱 빌드 안 함 — 깔린 앱은 rev 27 을 받아 필수 줄에 10편이 보여야 함(다음 일괄 빌드 때 화면 컷 확인).
- 아티팩트는 계정이 바뀌어 새 주소: https://claude.ai/artifact/TPCpWT8v9bpWGjztBQ4K6t (옛 QyL7bR8s… 는 world 계정 것, 옛 판).

## 12-21 필수 회화 tv_06~10 원고(Fable) · 그림 계획 87편
- 새 편 원고만 씀: `data/drafts/dialogue/final/tv_06~10.json` + `app_map_de.tsv` 5줄. 06 명사의 성(Mia) · 07 du/Sie(Herr Becker) · 08 격 wohin/wo(Felix) · 09 현재완료 haben/sein(Jonas) · 10 분리동사(Lena, 러브).
- **아직 안 한 것(사용자가 말할 때까지)**: dialogue_to_app 변환·assets·서버 올림·태그·빌드·번역·음성·그림 요청. 제미나이 검수 못 함(이 세션 크롬 없음).
- 변환할 때 볼 것: 새 편 twist 는 실제 반전 줄 번호(기존 5편은 끝줄 번호) — 변환기가 끝줄을 기대하면 고침. tv_09 2·8줄은 일부러 틀린 문장(음성·받아쓰기에 써도 되는지 정해야 함). tv_07 에서 Herr Becker 이름 Klaus·개 설정 새로 정함.
- **tv_01~05 도 Fable 에이전트로 다시 씀(12-21 밤, 초안만)**: 01 숫자(Jonas) · 02 시간(Lena) · 03 요일(Mia, 러브) · 04 돈(Felix) · 05 큰 숫자(Herr Becker). 10편 전부 Fable 작성. `notes_tv01_05_20261221.md` 는 옛 Opus 판 기준 메모.
- ⚠ **초안과 앱·서버가 다르다**: `assets/data/dialogues/R1/**/tv_01~05.json` 과 서버 원고는 아직 옛 Opus 판(변환·올림은 사용자가 말할 때). 인물이 바뀐 tv_01(Lena→Jonas)·tv_02(Felix→Lena)는 올릴 때 음성 배정·`READY/de_tv_scene_request_20261214.md`(옛 판 기준, 안 보냄)를 새로 써야 함. 변환 뒤 `tools/tv_rd_fix.py` 의 고정 치환도 새 대사에 맞는지 확인.
- 전화번호 0140 92 36 58 7 은 지어낸 번호(014x 는 휴대폰에 안 쓰는 대역으로 알고 고름 — 외부 확인은 못 함). TTS 가 긴 합성 숫자·「zwei und neunzig」를 어떻게 읽는지 미확인.
- 아티팩트 「독일어 필수 회화」 https://claude.ai/artifact/QyL7bR8sCWGgWZkP6qhuoS (10편, 생성 스크립트는 남기지 않음 — 원고에서 다시 만들면 됨).
- 회화 장면 그림 계획 87편: `~/talkverse/grammar-anim/anim/conv_new/plans_1221/de.json`(skip 0, cast 는 기존 de-art 그림 기준). 하위 에이전트는 12-21 부터 전부 Fable.

## 2026-12-14 — 토크버스 필수 회화 5편 + 태그를 읽는 빌드 (uk READY/TV_ESSENTIAL_ROLLOUT_20261214.md, 사용자 지시)
- **빌드 54**(619e0a7) https://apps.talkverse.uk/8itFp/1453 · PC 백업 · BUILD_DONE. 원고 **rev 26**. iOS 안 올림.
- 앱: 편 파일의 `series` 를 읽어(서버 원고) 회화 목록 맨 위 「⭐ 토크버스 필수 회화」 줄 + 줄마다 「★ 필수」(DialogueRow). 편 id 는 코드에 없음 — 서버 원고에서 series 를 빼면 내려감(test/essential_test.dart). 필수 편은 무료(free), 절반 규칙은 나머지 편으로(paywall_lock_test).
- 5편 `tv_01~05`(R1: 번호·halb acht·요일·Pfand·월세) — **Opus 로 쓴 판**, 제미나이 검수 1회 반영(`data/newdlg/TV/gemini_review_20261214.txt`). 초안 `data/drafts/dialogue/final/tv_0*.json` → `tools/dialogue_to_app.py tv_01 …` → **독음 고침 `python3 tools/tv_rd_fix.py`**(도구가 다시 만들면 Handy·Yoga·Cola·Felix 독음이 틀림) → check_dialogues.
- **사용자 지시 12-14 11:00: 필수 회화 원고는 Fable 하위 에이전트가 다시 쓴다** — 12-14 Fable 한도(12-19 13:00 풀림)로 실패, uk 에 알림. Opus 로 대신 쓰지 않음. 풀리면 같은 지시로 다시(편 구성은 새로 써도 됨 — 그림 요청서는 아직 안 보냄).
- 번역: 20개 언어 번역 정지(사용자 12-14) — 5편 뜻풀이 번역 안 함. 뱃지 「토크버스 필수 회화」는 vi 묶음 번역을 가져옴(vi 화면은 번역 남음). 「필수」는 원래 있음.
- 그림 요청서 `READY/de_tv_scene_request_20261214.md` = Opus 판 기준(보내지 않음, Fable 판이 나오면 고쳐 씀). 확인 컷 `READY/shots/de/essential1214/01_essential_ko_ko.png`.
- 제미나이 검수는 앞으로 Opus 하위 에이전트로(사용자 12-14).

## 2026-12-13 — 외부 앱 리뷰(26개 언어) 수정 + L0 상황 지도 (uk RELAY_from_uk_20261213.md, 사용자 지시)
- **빌드 53**(c63c41d) https://apps.talkverse.uk/8itFp/1389 · PC 백업 · BUILD_DONE. 원고 **rev 25**. iOS 는 올리지 않음(통합 앱 = uk). 커밋 326a1c5(수정 전부)·c63c41d(지도 핀 표 pubspec 누락 고침).
- 고침(high·mid): 결제 try/catch·복원 30초·기한 지난 구독은 「복원됨」 아님·영수증 400 만 버림 · 로그아웃/탈퇴 때 이용 기록 비움(공용 usage_log) · 계정 요청 15초 · 탈퇴 창 구독 해지 안내 · 이용권 화면 닫기 단추·실제 범위 문구(내부 코드 없앰)·환불 문구 · 말하기 연습 시작 전 안내→권한, 거절 뒤 다시 시도/설정 열기(실패 기억 안 함) · 안드로이드 자체 업데이트·설치 권한 뺌, Gradle 9.3.1·AGP 9.1.1·Kotlin 2.4.0 · 그림 내려받기 크기 보여 주고 「지금 받기/나중에」(나중에 = 멈춤), 못 받은 수·다시 받기, 본문 90초 제한 · 시작 원고 대기 15→6초, 준비 단계 실패해도 진행, 그림 목록 8초 · 홈 메뉴 내부 코드(L0~L4·TC·Gf·F 등) → 이름·그림 배지, 「절벽 단어」→「자주 쓰는 단어」 · 프로필 N일차 실제 날 수 · 맞춤 회화 서버 전송·로그인 안내, AI 표시·신고(메일), 30분 넘으면 「지연」 · iOS 권한 문구·앱 이름 21개 언어(InfoPlist.strings, 기본 영어) · 듀오 화면 여백(DisplayFeatureInset) · 스토어 초안(review_notes·data_safety) 지금 앱에 맞춤.
- 해당 없음 1: 발음 설명 570개 — 서버 뜻풀이 묶음으로 번역돼 나옴(12-10 영어 컷 확인).
- 남김 3: ① 로그인 버튼 네 개 다 보이는 것(구글·네이버·카카오 버튼은 건드리지 말라는 사용자 지시 11-02) ② 구독 만료를 거래일로 계산·안드로이드 구독 바꾸기 인자(서버 작업, ko·vi 도 안 함) ③ 스토어 콘솔 반영·PrivacyInfo.xcprivacy(콘솔 작업).
- **L0 상황 지도**: 233문장을 상황 묶음 20개(`assets/data/sentences/de_l0_bundles.json`, 10~12문장)로, 장소 10개(ko 와 같은 id·ix·iy, `assets/data/map_places.json`), 서버 독일 그림(초록 십자 판) `assets/images/map/l0_town.jpg`. 핀 44pt 이상, 폰에서는 지도를 520pt 로 두고 옆으로 밀기(오른쪽 화살표). 옛 「하루 20문장」 기록은 묶음 기록으로 한 번 옮김(l0_migrated_v2). 장소 이름·묶음 제목은 코드에 tr 글자로 있어 추출됨(l0_map.dart placeName, l0BundleTitles() — 묶음 표를 바꾸면 여기도). 확인 컷 `READY/shots/de/review1213/`(영어 홈·지도).
- 찍기: `tools/pane_shots.py` 를 flutter test 로 바꿈(NOTICES 12-13). 시뮬레이터 TV-iPhone 사용 뒤 끔.

## 2026-12-10 오후 2 — 영어 화면 네 곳 확인(uk READY/EN_SCREEN_CHECK.md, 사용자 지시)
- 컷 `READY/shots/de/en_check/`(12장 + en_check.jpg), 찍기 `python3 tools/shots_round.py --en`(integration_test/en_check_shots_test.dart).
- 고침: 문법 목록 「패턴 10 · 예문 30」(보간 안이라 안 뽑히던 것) · 글자 창 머리 한글 독음과 모음 그림의 한국어 점·범례는 한국어 화면에서만(제목 「📍 모음 위치」) · trf 가 수 1이면 뒤 낱말 단수(en·es·pt·fr·it·nl) · 언어감각 「Lesson 1」과 제목 사이 띄움.
- 커리큘럼 단계 이름·설명·편 수는 영어로 나옴(○). 어근·접사 사전 메뉴는 없음.
- 원고 rev 24, 빌드 51(767f560) https://apps.talkverse.uk/8itFp/1297 — 고친 뒤 다시 찍어 확인함. PC 백업은 PC 옮기는 중이라 미룸.

## 2026-12-10 오후 — 닫기 전 점검(uk 전달 사용자 지시 「번역 안 한 거 있으면 마저 해」)
- **번역**: 뜻풀이·문법 설명·언어감각 설명·글자 소리 설명·회화·코스 본문 = 20개 언어 모두 원고 있음(check_content 전부 통과, en·es 만 있는 설명 없음). 화면 문구 빈칸이던 한글독음 단추 「한」(fr·id·it·nl·vi) = 「KO」로 채움. 남은 미번역 키는 한국어 화면 전용 상수(인물 한글 이름·정규식)와 개발 로그뿐.
- **독음이 낱말 뜻으로 옮겨지던 것(ms 알림)**: 한글 독음을 보이는 4곳(낱말 창·글자 예시·회화 2곳)을 번역하지 않는 m.Text 로. 글자 창의 「한국어와 비교」·한글 글자 이름은 한국어 화면에서만. 독음과 글자가 같아 원본에서 빠지던 대사 뜻 3줄(「브레첼.」「오케이.」「미아? 👀」)은 `content_tr/<코드>/line_extra.json`(20개 언어)으로 묶음에 실음.
- **NOTICES 공통 건**: 화면 언어 바꾼 뒤 내려받기 화면 다시 나오던 것 = `SyncScreen.passed` 로 막음(00:55). 홈 타일 이름 낱말 중간 끊김 = 낱말 안 줄바꿈 금지 + 가장 긴 낱말에 맞춰 글자 줄임(00:40). 로그인 동의 문구·링크, 이용권 창 상품 받기·10초·다시 시도/닫기, 아래 탭 이름 tr(), 언어감각 S1~S10 은 이미 되어 있었음.
- 서버 원고 **rev 23**. 빌드 50(9888726) https://apps.talkverse.uk/8itFp/1244 · PC 백업 끝. (Zealot 1237 은 CI 가 끝나기 전 빌드 49 가 한 번 더 올라간 것 — 무시)

## 지금 상태 (2026-12-10, 세션 닫음 — uk 전달 사용자 지시 「화면 리뷰 끝난 세션은 일단 닫기」)
- **최종 빌드 49** (9832b72) — https://apps.talkverse.uk/8itFp/1220 · PC `D:\OneDrive\app project\german_universe\german_universe-latest.apk` · BUILD_DONE.tsv 에 있음. **화면 리뷰 통과**(uk, 5차 컷). 사람이 실제 기기에서 확인한 것은 아님 — 이용권 상품 목록은 시뮬레이터에서 안 와 아직 아무도 못 봄.
- **서버 원고 rev 24**(12-10 영어 화면 확인 뒤)(`assets/data/script_rev.json`) — 화면 문구 20개 언어 + 뜻풀이 묶음(`data/i18n/content_rev.json`) 올라가 있음. 그 뒤 원고 변경 없음.
- 커밋 안 된 파일 = 빌드 도구가 바꾸는 것뿐(xcconfig·generated_plugin·gradle.properties·analysis_options·ui_where.json·Podfile 등) — 일부러 안 올림.
- 컷: `~/talkverse/READY/shots/de/`(5차 37장 + sheet·README·REVIEW). 원본 PNG·build/ 는 지움.
- **남은 작은 것**: ① 영어 로그인 컷 한 장 — 찍기 목록에 더해 둠, 다음 찍기 때 같이(uk: 따로 줄 설 필요 없음) ② 동음이의어 낱말 뜻 중 mn·lo·km·my·kk 는 원어민 검수가 필요하다는 에이전트 의견 ③ 미얀마어 장면 설명 한 줄 오타로 보이는 곳(「မ တင်သည်」) 미확인 ④ 영어 언어감각 「Lesson 1」 글자가 칸에 맞춰 작게 보임(uk: 괜찮음).
- **다시 열면**: `~/logs/rc/start_de_lab.sh` → `~/talkverse/CHANGES.md`·`NOTICES.md` 에서 12-10 이후 공지 확인 → 빌드는 push(`[skip ci]` 없이) → CI 「Release APK」 → `bash tools/zealot_push.sh --ci "<한 줄>"` → scp PC 백업 → `rm -rf build/zealot build/i18n_content` → BUILD_DONE 줄. 원고를 바꾸면 `python3 tools/script_publish.py --publish` 뒤 `script_rev.json`·`content_rev.json` 커밋. 화면 찍기는 `python3 tools/shots_round.py` 한 명령(줄 서기 → 찍기 → 끄기 → done, 25분 제한).
- 정해진 것: 「동사 활용」은 만들지 않고 메뉴에서 숨긴 채 출시(사용자, 12-09) · 언어감각 이름은 S1~S10(VI_STANDARD §2) · 이용권 혜택 줄은 무료 한도 위에 실제 내용이 있는 항목만(지금 「언어감각 S6부터」), 한도 숫자는 서버 커리큘럼 값(바꾸려면 사용자 「커리큘럼 바꿔」) · 구독 그룹·묶음 이름 「Talkverse」는 그대로.

## 2026-12-10 — 화면 리뷰 2·3차 반영 · 빌드 46~48 · 4차 컷 (uk 리뷰)
- 빌드: 46(ae5e5ea 2차 리뷰) · 47(3ed558e 이용권 혜택 줄 규칙) · 48(83c481d 3차 컷에서 찾은 것). Zealot·PC 백업·BUILD_DONE. 사람이 기기에서 확인한 것은 아님.
- 2차 리뷰: 언어감각·이용권 이름 「단계」 통일(「S」「급」「스텝」 안 씀, 영어 Stage) · 이용권 혜택 줄은 **무료 한도 위에 실제 내용이 있는 항목만**(지금 「언어감각 6단계부터」, 문법은 강의 1개라 무료 범위 「문법 전부」 — 한도 숫자는 서버 커리큘럼 값, 바꾸려면 사용자 「커리큘럼 바꿔」) · 장면 설명 이름 한글(한국어 화면만, 조사 앞에서 붙임) · 뜻풀이 받은 뒤 탭 화면 다시 그림(UiLang.contentRev) · 동음이의어 낱말 뜻 29개를 「낱말<탭>뜻」 열쇠로(`content_tr/<코드>/word_homonym.json`, `UiLang.trWord(ko, word)`).
- 「동사 활용」: 사용자 결정(uk 전달 12-09) — 새로 만들지 않고 메뉴에서 숨긴 채 출시, 컷에도 안 넣음.
- 화면 찍기는 `python3 tools/shots_round.py` 한 명령(줄 서기 → 찍기 → 끄기 → done, 25분 제한). 줄 서기만 따로 걸어 두면 차례를 놓친다(12-09 uk 가 잠금을 풀고 줄 뒤로 보냄).
- **12-10 화면 리뷰 통과(uk, 5차 컷 · 빌드 49 9832b72).** 4차 리뷰: 언어감각은 S1~S10 이 맞음(VI_STANDARD §2, uk 정정 — 「1단계」로 바꾼 것 되돌림), 로그인 동의 문구·약관 링크, 이용권 머리 앱 이름(구독 그룹·묶음 이름 「Talkverse」는 그대로).
- 남은 것: 영어 로그인 컷은 다음 찍기 때 한 장(찍기 목록에 더함) · 영어 언어감각 「Lesson 1」 글자가 작게 줄어 보임 · 동음이의어 번역 중 mn·lo·km·my·kk 는 원어민 검수 필요(에이전트 의견).

## 2026-12-08 밤 — 화면 찍기 1·2차 · 빌드 42~45 (uk 공지 「화면별로 찍어 보내고 리뷰를 바로 고쳐」)
- 빌드: 42(417f2d5 공통 지적) · 43(28b4944 1차 컷에서 스스로 찾은 것) · 44(1b652fb uk 1차 리뷰) · 45(05de00d 장면 설명 「학습자」→「나」, 20개 언어 2인칭). 모두 Zealot·PC 백업·BUILD_DONE. 사람이 기기에서 확인한 것은 아님.
- 컷: `~/talkverse/READY/shots/de/`(37장 + sheet_1~4, README·REVIEW) — 2차 컷(빌드 45 기준)으로 덮어씀. 찍는 법 = `wait_turn.sh de` 로 차례 → 20초 뒤 시뮬레이터 켬 → `tools/pane_shots.py <UDID> <폴더> integration_test/first_run_shots_test.dart`(앱 지운 새 설치) → `…/review_shots_test.dart` → 시뮬레이터 끄고 `wait_turn.sh de done`.
- 고친 것: 회화 목록 빈 화면(말투 배지 너비 → IntrinsicWidth) · 옛 초안 5편 뺌(`data/dialogues_old/L1_draft.json`), 문장 말하기·문장 카드는 무료 회화 22편 176턴(`tools/build_l1_practice.py`, db 6 — 초안 문장 학습 기록 지워짐) · 첫 실행 내려받기 → 화면 언어 → 홈 · 영어 화면 한국어(이용권 결제 안내·턴 수·`{name}`) · R0 표시 숨김 · 메모 두 번 · 한국어 화면의 독일어 문구(진행·1일차·홈 카드 밑 글) · 성과 카드 11픽셀 넘침(07c4353, **아직 빌드에 안 들어감** — 다음 빌드에 실림).
- 남은 것: ① 2차 컷에 대한 uk 리뷰 대기 ② 화면 언어를 바꾼 직후 홈 카드 제목이 한국어로 남음(다시 그리면 영어) ③ 이용권 혜택 줄 「문법 3스텝 이후 · 언어감각 2급 이상」 이름 ④ 미얀마어 장면 설명 한 줄 오타로 보이는 곳(「မ တင်သည်」) 미확인.

## 2026-12-08 — 뜻풀이 20개 언어 끝 · 「동사 활용」 숨김 · 화면 찍기는 줄 서는 중 (uk 공지, 사용자 지시 「심사하고 필요한 거 있으면 빌드」)

- **뜻풀이 번역 20/20 끝**(`data/i18n/content_tr/<코드>/c1…c12.json`, 언어마다 6,191문장, Sonnet). 전부 `check_content.py` 통과, 서버(`script/de/`)에 올림. 원어민 검수는 없음 — 미얀마어가 가장 거칠다고 번역자가 적음.
  - 줄 밀림(옆 줄 번역이 한 칸씩 들어간 것)을 필리핀어 c4·인도네시아어 c5 에서 찾아 고침. 영어와 문장 끝 부호·로마자 낱말을 맞대 본 검사라, 로마자가 없는 평서 대사만 밀린 경우(my km lo th ja zh-Hant hi)는 못 잡는다.
  - 번역을 다시 돌릴 때: `tools/i18n/num_content.py show/merge`(번호로 주고받기), 끝난 언어만 묶기 `pack_content.py <코드…>`, 올리기 `script_publish.py --publish` 뒤 `data/i18n/content_rev.json` 커밋.
- **「동사 활용」 메뉴 숨김**(`lib/screens/main_screen.dart`). `assets/data/grammar/verbs_core.json` 의 동사가 0개라 로딩만 돌고, `verb_screen.dart` 는 스페인어 앱 그대로(-ar·-er·-ir 칩, Presente·Pretérito 표). 독일어 자료(약변화·강변화·혼합·불규칙, Präsens·Präteritum·Perfekt)로 다시 만든 뒤에 메뉴에 넣는다.
- **독일어 원문 4곳 고침**(r4_culture_b1 #5, r5_culture_b1 #11·#13·#16), r4_love_b1 #13 한국어 뜻 고침, 12+ 로 낱말 3개 숨김(betrunken·Club·nackt → 배우는 낱말 2,148개), 스토어 문서 평생권 65,000 — uk 판정 반영(빌드 40).
- **화면 찍기**: 테스트 `integration_test/review_shots_test.dart`(한국어 24컷 + 영어 8컷). 실행 `python3 tools/pane_shots.py <UDID> ~/talkverse/READY/shots/de integration_test/review_shots_test.dart`. 시뮬레이터는 `~/talkverse/READY/shots/.queue` 줄 서기(NOTICES 12-08 14:45) — `de` 를 줄에 넣어 둠. 찍은 뒤 JPG(긴 변 1,600)·모아 보기(`sheet_N.jpg`)·`README.md` 를 만들고 uk 에 한 줄. 숨긴 「동사 활용」 화면도 컷에 넣는다(테스트가 화면을 직접 연다).
- 남은 것: 화면 찍기 → uk 리뷰(`REVIEW.md`) 반영. `check_dialogues.py` 가 짚는 말투 섞임 2편(r4_culture_b1 12번째 줄 Sie, r5_work_b1 12번째 줄 du)은 예전부터 있던 것 — 고치지 않음.
- 커밋 안 된 13개 파일은 빌드 도구가 바꾼 것(gradle·xcconfig·플러그인 등록 파일) — uk 공통 규칙대로 그대로 둠.

## 2026-12-03 확정 구간을 앱에 반영 + 새 무료 범위 (사용자 승인, 커밋·푸시·빌드·서버 올리기는 아직 안 함)

- **절벽 단어 = L0~L4 다섯 단계**(화면에 L0A·L0B 없음): L0 1~70 · L1 71~399 · L2 400~720 · L3 721~1,444 · L4 1,445~2,504, 2,505위부터 학습범위 밖. 숫자 한 곳 `lib/core/cliff.dart`(`kCliffBands`·`kWordCliffs`).
  내부 키는 그대로 R1~R5 + L4 몫 **R6**(R1 1~53·R2 54~70 둘 다 화면 L0). 낱말 학습 기록(퀴즈 오답·외운 낱말)은 낱말 글자로 저장돼 단계가 바뀌어도 남는다.
- **단어표는 도구 출력**: `~/.venvs/de/bin/python tools/freq/app_wordlist_de.py` → `assets/data/freq/lang_de_top.csv`(2,504줄 + 학습범위 밖으로 남긴 옛 낱말 25줄, 칸 `ex` = 가르치지 않는 까닭). **CSV 를 손으로 고치지 말 것** — 뜻·표제어·제외·독음 고침은 `data/freq/app_gloss_de.txt`, 옛 뜻 원본은 `data/freq/app_wordlist_base_de.csv`, 제외 규칙은 `tools/freq/exclude_de.py`(진행률 페이지와 같이 씀).
  가르침 2,151 · 제외 353(L0 69/1 · L1 293/36 · L2 274/47 · L3 611/113 · L4 904/156). 새로 쓴 뜻 682개와 독음은 **검수 전**. 규칙이 Musik(52위)을 음향 자막으로 빼는 것은 진행률 페이지와 같게 둔 것 — 살리려면 exclude_de.py 의 CUE.
  앱은 ex 줄을 싣지 않는다(단어 화면·퀴즈·낱말 풀이·DB). `assets/data/version.json` db 5(단어 DB 다시 채움). 단어 그림은 낱말로만 찾는다(그림 목록의 순위가 옛 순위라서) — 그림 목록을 새 순위로 다시 내는 것은 uk.
- **무료 범위**(vi 12d7987 방식, 편 파일의 `"free": true` — `python3 tools/free_episodes_de.py [--write]`): R0 14편 전부 · R1 18편 중 앞 9편 · R2·R3 앞 5편씩 · R4·R5 는 4편뿐이라 전부 = 64편 중 41편. 「앞」 = 회화 목록 차례(주제 차례 → 파일 이름). 잠금은 `CurriculumService.dialogueFree` = 편의 free.
  **잠금은 편을 여는 화면이 직접 본다(12-03 저녁)** — `CurriculumService.dialogueLocked(d)` 한 규칙. 회화 편 화면(`DialogueScreen`)과 커리큘럼 연습 화면(`CurriculumPracticeScreen`)이 잠긴 편이면 본문 대신 자물쇠 + 「이용권 보기」(`widgets/episode_lock_notice.dart`)를 보이고 열람 기록·이어 보기를 남기지 않는다. 그래서 목록·커리큘럼·다른 길 어디로 와도 막힌다. 커리큘럼은 이용권이 없으면 잠긴 편을 아예 뺀다(vi cec7ff7 과 같음): `levelList` = 열 수 있는 편만 → 편 고르기·추천·연습·시험·단계 통과가 그것만 본다(단계의 편 전부는 `stageAll`). 시험은 코스에서 지금 열 수 있는 편을 다 연습하면 열린다(`examReady`) — 잠긴 편이 섞인 옛 코스도 막히지 않는다. 이용권을 사면 전부 들어온다. 커리큘럼 1단계의 `free`·JSON·rev 는 그대로(단계 = 들어갈 수 있나, 편 = 열 수 있나) — 1단계 32편 중 열림 23 · 잠김 9. 「내 맞춤 회화」 편은 이 규칙 밖.
  **제외 낱말은 한 곳** — `tools/freq/exclude_de.py`(규칙) + `data/freq/exclude_extra_de.tsv`(손으로 고른 295개: 순위·낱말·까닭). 앱 단어표 생성기와 진행률 도구가 같이 읽어 학습/제외 수가 같다(L0 69/1 · L1 293/36 · L2 274/47 · L3 611/113 · L4 904/156). `app_gloss_de.txt` 에는 이제 뜻·표제어·독음만. 같은 표제어가 앞 순위에 있으면 생성기가 멈춘다 → TSV 에 「겹침」으로 적는다.
  **진행률 페이지는 L0 한 구간** — `progress_de.py` 에서 L0A·L0B 를 없앰(`progress_de.json` 의 ends = L0 70 · L1 399 · L2 720 · L3 1444 · L4 2504). 「레벨별 낱말 목표」 아래에 구간별 덮임 표(낱말 수 · 회화·문장에 나온 수 · %)를 넣음. 페이지를 다시 만들었으나 **아티팩트로는 아직 안 올림**.
  화면 목록 `tool/usage_catalog.json` 97개: 무료 64 · 유료 33(전 55·42) — **uk 에 알려 올려야 함**.
- **서버 원고는 아직 안 올림**: `python3 tools/script_publish.py` 가 바뀜 43(회화 41편의 free + 전부터 안 올라간 grammar/lesson1.json·sense_course.json)을 보여 준다. 올리면 rev 12.
- 회화 단계 이름은 그대로(R1~R4 → L1~L4, R0·R5 는 번호 없이 한글 이름) — 편을 확정 구간으로 다시 나누는 일은 안 함.
- 테스트 69개 통과(전 63), analyze 깨끗. 문서 `docs/DIALOGUE_RULES_de.md`·`docs/APP_STRATEGY_de.md` 의 옛 상한(81·280·822·1,500)은 안 고침.

## 2026-12-03 밤 — 새 회화 앱 반영 · 빌드 39 (uk 전달 사용자 지시 「회화만 쓰고 마무리」)

- **새 회화 110편을 앱·서버에 넣음**: `python3 tools/dialogue_to_app.py`(final → `assets/data/dialogues/R1~R3/<주제>/l?_n??.json`, 주제·이모지·성별 표 `data/drafts/dialogue/app_map_de.tsv`). 회화 174편(R0 14·R1 58·R2 44·R3 50·R4 4·R5 4), 무료 61(전에 무료이던 편은 그대로 — `free_episodes_de.py` 가 이미 무료인 편을 먼저 둠). 화면 목록 207(무료 84·유료 123). 서버 원고 rev 15. `check_dialogues.py` 는 `dictation` 이 있는 편을 새 규칙으로 본다.
- **빌드**: Android Zealot 빌드 39 https://apps.talkverse.uk/8itFp/956 (PC 백업 끝) · iOS TestFlight 2612032030. `~/talkverse/BUILD_DONE.tsv`·`CONV_DONE.tsv` 에 적음. iOS 는 `LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8 bash tools/ios_release.sh` — 로캘 없이 돌리면 pod install 이 인코딩 오류로 멈춘다.
- **남은 것**: 새 편은 회화 목록에만 있고 정규과정 단계·시험(`assets/curriculum_de.json`)에는 안 넣음 · R2·R3 의 무료 다섯 편이 옛 편이라 잠긴 새 편 뒤에 놓임 · 새 편 독음 중 단어표 밖 낱말 약 900개는 규칙 생성(검수 전) · 새 편의 제목·뜻은 화면 언어 번역 없음(뜻풀이 추출을 다시 해야 함).
- **음성**: 녹음으로 만들 줄 1,847개를 `~/talkverse/train/moss_pending/de.tsv` 에 표시만(목소리 미정 1,242 — 학습자 줄·옛 편). 며칠 뒤 사용자가 말하면 uk 가 모아 돌림. 그때까지 기기 음성.
- 사용자 알림(푸시)은 보내지 않는다(12-03 밤) — 진행률 페이지 맨 위 두 줄(회화·빌드)을 바뀔 때마다 다시 올린다. 생성기의 `BUILD = (번호, 주소)`.

## 2026-12-03 밤 — 멈춤 (uk 전달 사용자 지시 「언어세션에 지금 하던 작업 다 멈추고」)

- 모든 작업을 멈추고 다음 지시를 기다린다. 멈춘 지점: 아래 절의 일은 전부 커밋·푸시·서버 올리기까지 끝난 상태(57999bb, 서버 원고 rev 14). 돌고 있는 하위 에이전트·뒤 작업·빌드 없음.
- 시작하지 않은 채 남은 것: 새 회화 110편을 앱에 넣기 · 뜻풀이 19개 언어 · vi 체크리스트 큰 항목 · 안드로이드·iOS 빌드(M6 여유 12GB).

## 2026-12-03 밤 — 새 회화 확정 · 글쓴이 표시 · 메뉴 다시 옮김 (uk·vi 전달 사용자 지시)

- **새 회화 110편 본문 확정**(「젬마를 돌리지 말고 우리걸로 그냥 써」): 바꿔쓰기 모델은 그만. 밑글 105편을 한 번 더 읽어 29줄 고치고 `python3 tools/dialogue_finalize.py` 로 `data/drafts/dialogue/final/` 에 확정(줄마다 src=base). 앞서 바꿔쓰기를 거친 l3_n01~05 는 그대로. 고친 것은 `json/` 에만 있다 — `tools/dialogue_parse.py` 로 `out/` 에서 다시 만들면 사라진다. **앱에는 아직 안 넣음**(L1~L3 새 틀·무료 범위와 함께 넣을 것). l3_n22 11번 줄 「unten→oben」은 판단으로 바꾼 것.
- **글쓴이 표시**: `written_by`(c·cg·x·h·?)는 새 회화 초안(`data/drafts/dialogue/json·final`)과 M6 `~/talkverse/train/written_by/de.tsv`(커밋 안 함)에만. 앱에 실리는 `assets/` 와 서버 원고에는 넣지 않는다 — `script_publish.py` 가 그 칸이 든 파일을 막는다. 새 회화를 앱에 넣을 때 칸을 뺄 것.
- **화면 문구 전부 다시 옮김**(「메뉴전부다시」, 메뉴 = 상위 모델): 538문구 × 20개 언어, 서버 rev 14. 뜻풀이는 영어만(먼저 한 것) — 나머지는 나중에 다른 모델로, 지금 번역하지 않는다. 뜻풀이가 없는 언어는 영어 → 한국어 순으로 대체, 한국어가 아닌 화면에서는 한글 독음·독음 단추·프로필 「한글 독음」 줄을 숨김(`UiLang.showsKoReading`).
- 요일 「일」은 주제 「일」과 키가 겹쳐 번역 화면에서는 「일요일」 키로 찾는다(`achievement_desk.dart` `_dayName`). 맞춤 회화 예시의 일본 장면을 독일 장면으로 바꿈.
- **독일어 음성**: 기기 음성 그대로. 녹음 음성은 차례가 오면 예시 몇 줄로 사용자와 다시 정한다(12-03).
- 진행률 페이지: `~/.venvs/de/bin/python tools/freq/progress_de.py` → 같은 주소로 다시 올림. 「앱 현황」(무료 범위·화면 언어·음성·그림·빌드·정할 것)이 들어 있고 빌드 줄·정할 것은 생성기 안의 글이라 바뀌면 손으로 고친다.
- **빌드는 여전히 대기**: M6 여유 12GB(12-03 밤). 30GB 가 되면 안드로이드·iOS 함께.

## 2026-12-03 화면 언어 고르기 (uk 전달, 베트남어 방식)

- **1단계 화면 문구 — 끝**: 처음 켤 때·프로필에서 21개(ko + en·ja·zh-Hant·th·id·ms·fil·my·km·lo·hi·uz·kk·mn·es·pt·fr·it·nl·vi, de 는 뺌) 중 고름. `lib/core/ui_lang.dart`·`tr_text.dart`·`screens/ui_lang_select_screen.dart`. 원문 `data/i18n/ui_src.json`(537), 번역 `data/i18n/tr/<코드>.json`, 묶음 `assets/data/i18n/` — 서버 원고 rev 13 으로 올림. 도구: `python3 tools/i18n/extract_ui.py` → 번역 → `check_tr.py` → `pack_ui.py` → `tools/script_publish.py --publish`.
- **2단계 학습 자료 뜻풀이 — 영어만 끝**: 원문 3,875개(`tools/i18n/extract_content.py` → `data/i18n/content_src/`·조각 `content_chunks/`), 번역 `data/i18n/content_tr/<코드>/c1…c7.json`, 검사 `check_content.py <코드>`, 묶음 `pack_content.py` → `build/i18n_content/` → `script_publish.py --publish`(rev 와 따로, 기준 `data/i18n/content_rev.json`). 영어 묶음 올림. 나머지 19개 언어는 아직(uk: 영어 먼저).
- 번역은 haiku 하위 에이전트(동시에 2개까지 — 한도는 전 세션 공용). 지침 `data/i18n/TRANSLATE_BRIEF.md`·`TRANSLATE_CONTENT_BRIEF.md`·`TRANSLATOR_TASK.md`. 원어민 검수 없음.
- 남은 점: 기기에서 안 돌려 봄 · 독음과 글자가 같은 뜻풀이 약 34개는 한국어로 남음(`data/i18n/content_skipped.json`) · 옛 中文(간체) 선택은 번체로 이어받음 · 로그인이 선택이라 고르기 화면은 처음 켤 때 나옴.
- **빌드 대기**: 12-03 의 변경(구간·무료 범위·화면 언어·건너뛰기 등)은 전부 푸시만 했고 빌드는 M6 디스크 여유 30GB 미만이라 미룸. 여유가 되면 안드로이드(CI → `tools/zealot_push.sh --ci`)와 iOS(`tools/ios_release.sh`)를 함께(사용자 12-03 「iOS도 함께」). CI 는 커밋에 [skip ci] 를 붙여 와서 마지막에 빈 커밋이나 [skip ci] 없는 커밋으로 한 번 돌릴 것.

## 2026-12-03 새 회화 프롬프트 — 섀도잉 구성 기준으로 처음부터 새로 씀 (전자책 세션이 전한 사용자 지시)

- **새로 쓴 것**: 규칙 `docs/DIALOGUE_PROMPT_de.md`(작가가 방 첫 메시지로 한 번 읽음) · 편 계획 `data/drafts/dialogue/plan_de.tsv`(첫 묶음 30편 = L1·L2·L3 각 10편) · 편별 요청문 `data/drafts/dialogue/prompts/<편id>.md`(도구 `tools/dialogue_prompts.py`) · 넣을 낱말 `data/freq/words_todo_de.json`(`tools/freq/progress_de.py` 가 내보냄).
- **기준으로 삼은 구성**(본문은 옮기지 않음, 참고한 책 이름은 공개 저장소라 적지 않는다): 한 편 = 두 사람의 한 장면 → 듣기 · 읽기(핵심 표현을 쉬운 대상어로 풀이 + 옮김) · 글 보며 동시에 따라 말하기 · 글 없이 따라 말하기 · 녹음, 묶음 끝에 받아쓰기. 그래서 작가 답에 `표현:`(풀이)·`받아쓰기:` 줄이 새로 생겼다.
- **지운 것**: `tools/prompts/rewrite_grok.md` · `docs/GROK_RULES_de.md` · `tools/rewrite_request.py` · `data/review/grok/*_prompt.md` 26개(옛 R0~R5 재작성 요청). 기록은 git 에 남음(직전 커밋 3612113).
- **아직 안 한 것**: ① 요청문으로 실제 회화를 쓰는 일 — 쓸 사람(Grok 정지 중 / Claude 초안)이 사용자 결정 전. ② 답(`제목·줄·표현·받아쓰기`)을 편 JSON 으로 옮기는 도구 — 옛 `tools/apply_rewrite.py` 는 `표현`·`받아쓰기` 줄을 모른다. ③ 옛 흐름 도구 `tools/grok_rewrite_run.sh`·`tools/make_drafts.py` 는 지운 `GROK_RULES_de.md` 를 가리켜 그대로는 못 돈다 — 새 흐름에 맞춰 고치거나 지울 것. ④ 앱 안 「AI 회화 작성」 프롬프트(`tools/prompts/custom_script.md`, 가동 중)는 손대지 않음. ⑤ 남은 편 계획(L1 30 · L2 20 · L3 30편).
- **알아둘 점**: 넣을 낱말을 순위순으로 편에 나눠서 장면과 안 맞는 낱말이 섞인다(작가가 빼고 끝에 적게 함). 30편에 L1 60/222 · L2 90/295 · L3 140/679 낱말이 들어간다 — 목표 편 수를 다 써도 L2·L3 는 낱말이 남는다. 앱의 섀도잉 5단계 화면은 없다(전 언어 일이라 uk 몫).

## 2026-12-02 절벽구간 확정 (사용자 「2,644 다음은 학습범위 제외라고 하자」)

- **확정: 상위 5,000 원형 분모 · 베트남어 방식(L0~L3)** — L4 끝은 아래 줄대로 2,504 로 다시 정함. 빈도표 `data/freq/de_lemma_freq_top20000.csv`, 계산값 `data/freq/progress_de.json`. 진행률 페이지 확정판으로 다시 게시.
- **L4 끝 2,504 확정**(12-02 밤 사용자 de 창 「추천은 안 1의 2,504」): uk 전달 「L3 뒤 1,200개는 베트남어만」에 따라 다시 고름 — L1 뒤 나머지의 80% 자리(it·es·pt 방식). **최종: L0A 1~53 · L0B 54~70 · L1 71~399 · L2 400~720 · L3 721~1,444 · L4 1,445~2,504, 2,505위부터 학습범위 밖.** 진행률 페이지 확정판. (위 줄의 2,644 는 이것으로 대신함.)
- 옛 회화 64편 분류(같은 기준): L1 6 · L2 1 · L3 3 · L4 54. 그 레벨까지 만나는 낱말/목표: L1 99/305 · L2 14/294 · L3 27/671.
- **남은 일**: L1~L3 새 회화(목표 40·30·40편) — 언어 세션 Grok 은 정지 중이라 쓸 사람·시작은 사용자 결정. L4 다섯 주제 나누기. 앱의 구간·단원·「절벽 단어」 화면(지금 R1~R5 = 81·111·280·822·1,500)은 uk 공지가 올 때까지 바꾸지 않음.

## 2026-12-02 저녁 — 학습자 이름 Alex·Stella, 리뷰 진행 구역 (uk 전달, 전 언어 확정)

- 4aa1e1b: 이름을 정하지 않은 학습자는 남 **Alex** · 여 **Stella**(○○ 대신, `LearnerPrefs.defaultName`), 이름 예시에서 「민준」 뺌. L0 「Ich komme aus Korea」 → 「Ich komme aus dem Ausland.」(나는 외국에서 왔어). AI 회화 작성 프롬프트에 「출신 나라 말하지 않기」. **옛 회화 대사는 이번엔 그대로.**
- 진행률 페이지에 「새 회화 리뷰 진행」 구역(L0 = 리뷰 없이 게시, L1~L3 = 초안 0편 → 「리뷰 페이지 없음」). 새 회화를 쓰기 시작하면 리뷰 페이지(편마다 판정·메모, db)를 만들고 `tools/freq/progress_de.py` 의 `REVIEW_PAGES` 에 주소를 넣는다.

## 2026-12-02 L0 「자주 쓰는 문장」 초안 (uk 전달 사용자 지시 「L0를 지금 바로 생성」)

- 9b37304: `data/drafts/l0/de_l0_sentences.tsv`(독일어·뜻, 손으로 고치는 원본) → `~/.venvs/de/bin/python tools/l0_build.py 92` → `de_l0_sentences.json`(233문장, 하루 20문장 12일차, 독음·뜻). L0 낱말(빈도표 1~92위, 음향 자막 Musik·활용형 hab 제외 90개) 중 문장에 나온 것 90/90.
- **게시함(12-02 사용자 「L0는 리뷰없이 바로 게시, 음성도 바로 반영」, uk 전달)**: 33f194c — 독음을 한 번 훑어 고침(`tools/l0_build.py` 의 RDFIX), 앱 파일 `assets/data/sentences/de_l0_sentences.json`, 화면 `lib/screens/l0_course_screen.dart`(vi 틀: 하루 20문장, 2일차부터 누적 복습 플래시카드, 달성률·칭찬만), 회화 메뉴 맨 앞, 전부 무료, 열람 기록 `l0/day<일차>`, usage_catalog 97개. 음성 = 기기 TTS(녹음 없음). **그림은 사용자가 de 창에서 말할 때까지 그리지 않음.** 문장을 고치면 tsv 를 고치고 l0_build.py → usage_catalog_de.py 순서로 다시 돌린다.

## 2026-12-01 절벽구간 이름 L0A·L0B·L1·L2·L3 (uk 전달 사용자 지시, VI_STANDARD §1)

- 6e2ce09: 화면 글자만 바꿈(내부 키·page id 그대로, usage_catalog 변동 없음). 11-29 때 일본어·중국어 안내문 변환이 일부만 돼 「R1・L1・L2・R4」로 섞여 있던 것(통합 앱 1.0.0+27 에 들어감)을 같이 고침. 회귀 테스트 `test/cliff_label_test.dart`.
- 회화 단계는 L1~L4 만: R1~R4 → L1~L4, R0(왕초보)·R5(절벽 밖)는 번호 없이 한글 이름만. 회화 R0~R5 여섯 묶음·커리큘럼 5단계를 네 단계로 어떻게 묶을지는 **사용자 확정 대기**(편은 옮기지 않음).
- 회화가 읽히는 비율(낱말 토큰, 표면형 또는 spaCy 기본형이 단어표에 있으면 읽힘 — 굴절형 처리가 거칠어 낮게 나올 수 있음), 누적 L0A/L0B/L1/L2/L3: R0 49/53/64/72/76 · R1 60/61/70/77/82 · R2 51/56/66/75/80 · R3 51/55/68/76/81 · R4 54/59/70/77/82 · R5 53/56/69/80/84 %. 단계가 올라가도 비율이 거의 같다 = 회화 단계와 구간이 맞물려 있지 않음.
- **절벽구간 분석 아티팩트(12-01, 사용자 「횟수표 다시 세」)**: https://claude.ai/artifact/V4xHpjHWxQi9PhtN5p1pvf (12-02 계정이 바뀌어 새 주소 — 옛 주소 6r2b8cjEusAidmBqHTAPcy 는 이전 계정 것) — 자국(독일·오스트리아·스위스, 원어 독일어) 영화·드라마 자막 26,368개·낱말 117,664,541개를 원형으로 다시 셈(74f3f23). 표 `data/freq/de_lemma_freq_top20000.csv`(word,freq,pos), 계산값 `data/freq/cliff_analysis_de.json`, 스크립트 `tools/freq/`(count_lemmas → clean_words → cliff_analyze, spaCy 중형 모델). 작업 폴더·전체 표(219,450 원형)·받는 법 메모는 **GX10 `~/de_freq/`**(README.local.md) — words_de.csv·lemma_pos_*.csv 는 지우지 말 것.
  - 끝 순위(L0A·L0B·L1·L2·L3·L4): 상위 2,000 분모 45·59·271·789·978·1,223 / 3,000 분모 49·64·325·1,050·1,326·1,701 / **5,000 분모 53·70·399·1,444·1,879·2,504** / 표 전체 66·92·773·4,495·7,088·12,694. **어느 분모로 끊을지는 사용자가 정함(대기). 앱 구간(R1~R5 = 81·111·280·822·1,500)은 안 바꿈.**
  - **아티팩트는 언어마다 한 개 「독일어 절벽구간과 진행률」**(12-02 uk 전달 사용자 지시): 위 주소를 그대로 쓴다. **12-02 베트남어 페이지와 같은 형식으로 다시 만듦(a8ba4e4)** — 생성 도구 `~/.venvs/de/bin/python tools/freq/progress_de.py` → `data/freq/artifact/index.html`(한 파일, 이것을 같은 주소로 올림. 머리 `tools/freq/progress_head.html`, 계산값 `data/freq/progress_de.json`). 차례: 레벨의 뜻과 회화 목표 → 레벨별 낱말 목표 → 구간 표·구간별 특징·고를 안·끊는 법 → 그래프 3개(3,000 낱말까지) → 낱말 목록. 위쪽 두 표는 **임시 안(5,000 분모·베트남어 방식: 53·70·399·720·1,444·2,644)** 으로 채우고 「확정 전」이라고 적음 — 확정되면 도구의 `DENOM`·`CONFIRMED` 만 고쳐 다시 돌린다. 임시 분류: 옛 회화 64편 → L1 6 · L2 1 · L3 3 · L4 54. 낱말(만난 것/목표): L1 99/305 · L2 14/294 · L3 27/671. 구간이 확정되면 같은 페이지 앞쪽에 ① 레벨의 뜻과 회화 목표 ② 레벨별 낱말 목표를 더한다(진행률 아티팩트를 따로 만들지 않음). **회화별(편마다) 커버율은 페이지에 넣지 않는다**(12-02 사용자 「회화별 절벽구간 낱말 커버율은 삭제」) — 회화 묶음별 표도 뺌. 남는 차례: 레벨의 뜻과 회화 목표 → 레벨별 낱말 목표 → 절벽구간 표·끊는 법 → 그래프 → 낱말 목록. 계산값은 `data/freq/cliff_analysis_de.json` 에 그대로 있음.
  - **12-02 베트남어 확정 방식**(L2·L3 = 나머지의 30·60%, L4 = 그 뒤 1,200개 — uk 공지)으로 낸 끝 순위도 아티팩트에 넣음: 2,000 분모 45·59·271·442·789·1,989 / 3,000 분모 49·64·325·555·1,050·2,250 / **5,000 분모 53·70·399·720·1,444·2,644** / 표 전체 66·92·773·1,656·4,495·5,695. 분모·방식 확정은 사용자 대기. 확정되면 옛 회화 64편 분류 → 진행률 아티팩트(NOTICES 12-02). 새 회화 Grok 작성·앱 화면 바꾸기는 기다림.
  - 예전 경계(원형+품사 89·130·317·1,084)와 같은 방식으로 재면 이번은 96·146·379·1,285(분석기 차이). 한계: 활용형이 따로 남은 줄(gefällt·könnt 등), 뜻은 앱 단어표 1,500개만.
- **오늘(화)이 문법 스텝 2~15 시작일** — 쓸 사람을 사용자에게 물음(언어 세션 Grok 은 12-01 에도 정지). 답 오면 시작.

## 2026-11-29 다시 열림 — 사용자 답 「1. 응 2. 화요일시작」 + VI_STANDARD

- **AI 회화 작성 공개(사용자 「응」)**: `kCustomScriptLive=true`(9915fef). 작성기 `tools/custom_script_worker.py`(일본어판을 옮김, claude-lab -p · 독음 rd_de · du/Sie 검사) + launchd **`com.talkverse.de.custom-script`**(5분, `~/Library/LaunchAgents`, doppler run, 로그 `~/logs/custom_script/`). 시험 1편 de-31m94aza(기기 test-de-worker-20261129) 30초에 ready. 독음 규칙이 이름·외래어를 틀림(Felix→페리크스, Cent→켄트) — rd_de 손볼 것. 끄려면 `launchctl bootout gui/501/com.talkverse.de.custom-script`.
- **문법 스텝 2~15(사용자 「화요일시작」)**: 화요일 12-01 에 작성 시작. 쓰는 쪽은 그때 확인(Grok 은 11-26 부터 전 세션 중지).
- **VI_STANDARD(기준 vi b4c72bf) 끝**: §1 화면 L 표기(절벽 R1~R5→L0~L4, 회화 R0~R5→L0~L5, 0ffd99e) · §2 언어감각 S1~S10 · §3 무료 S5 까지, 커리큘럼 JSON rev 4(098252f) · §4 열람 기록·「내 정보」 열람률·결제 화면 한 줄·화면 목록 `tool/usage_catalog.json` 85개(무료 43·유료 42, 71076b4 — 올리기는 uk) · §5 음성 = 기기 TTS(해당 없음).
- 독일어 출시 2027-10-15(uk 일정).
- **임시 파일 정리(11-29, uk 전달 사용자 지시)**: .dart_tool·ios/Pods·.wrangler·__pycache__·세션 scratchpad 지움, 약 25MB(build/ 는 업로드 직후 이미 지움). 지울 후보로 남김: `~/tts_work/de`(44MB, MOSS 시험 음성 — 독일어는 기기 TTS 로 정해져 안 씀, 사용자 확인 뒤 삭제).

## 세션 닫음 (2026-11-28, 사용자 지시: 베트남어·일본어만 남기고 언어 세션 닫음, uk 전달)

다시 열면 **`~/talkverse/CHANGES.md`(전 앱 변경 기록·uk 공지)를 가장 먼저** 읽는다 — uk 공지는 이제 메시지 대신 그 문서에 적힌다.

- **상태**: master 푸시 끝(이 줄을 적은 커밋까지). 마지막 배포 Zealot 빌드 31 https://apps.talkverse.uk/8itFp/675 (bb15ea4) · TestFlight 2611231205 (d6ead5d). 서버 원고 rev 11(66파일, 앱 파일과 같음 — 11-26 확인). 커리큘럼 rev 2(서버 `talkverse.uk/api/curriculum/de`).
- **돌던 작업 없음**: 백그라운드 음성·그림·빌드·루프 없음, 이 세션이 켠 크롬 없음(PC `Grok-Chrome-de-9258` 안 돎).
- **멈춤(사용자가 풀 때까지)**: 3090 음성 줄에서 빠짐 — 회화 음성은 기기 TTS(11-24). 단어 목록·단어 그림 작업 멈춤, 회화 그림은 공개 65편 것만(11-25). Grok 전 세션 중지(11-26). 단독 iOS 빌드 멈춤(통합 앱은 uk 가 빌드).
- **사용자에게 물을 것**: ① 「AI 회화 작성」 메뉴 공개 여부(지금 `kCustomScriptLive=false` 로 숨김) ② 문법 스텝 2~15 내용을 누가 쓸지(Grok 은 중지 중).
- **커밋 안 한 변경(이 세션 전부터 있던 것, 일부러 둠)**: Flutter 가 다시 만든 플랫폼 파일 65개 — 대부분 줄바꿈·공백 차이, 실제 내용 차이는 13개(analysis_options.yaml·android/gradle.properties·ios/macos xcconfig·Runner.xcscheme·plugin registrant 등). 추적 안 한 것: ios/Podfile(.lock)·macos/Podfile·swiftpm 폴더·.wrangler/·tools/**/__pycache__·data/review/art/ref_*.jpg. 커밋할지는 다음 세션이 diff 를 보고 정한다(지울 후보: __pycache__·.wrangler).

## 다음에 할 내용 (2026-11-09, 세션 종료 시점)

**현재 상태**: master `5fd0aca` 까지 푸시. 배포 = Zealot 빌드 16 https://apps.talkverse.uk/8itFp/426 · TestFlight 2611091216(같은 커밋). 이번에 들어간 것: 가격 확정표(uk 커밋 7423bac — lang_de_1m·3m·1y·life·all_1y·all_life, 결제 화면 규정 표기) · 스토어 차별화 문서 `docs/STORE_PRODUCTS.md`·`docs/store/review_notes.md` · 통합 앱 연결점(`lib/embed.dart`·`core/embed_env.dart`·`core/prefs.dart`, 패키지 `german_universe`, 콜백 `talkverse.de://auth`). 작업 트리의 남은 변경은 빌드 잡음뿐.

- ⚠ 이 빌드부터 설정 키·DB 파일·그림 폴더가 `de_` 이름으로 바뀐다(단독 앱은 처음 실행 때 옛 이름에서 한 번 옮김). 코드 확인·시뮬레이터 새 설치 실행만 했고 **옛 데이터가 있는 폰에서 업데이트 확인은 아직** — 학습 기록이 남는지 확인할 것.
- ⚠ 스토어 문서 작성 중 발견: 「동사 활용」 데이터 0개(화면이 계속 로딩), 「성·수」 준비 중 — 출시 전 채우거나 메뉴에서 뺀다(`docs/STORE_PRODUCTS.md` 체크리스트).
- 통합 앱(~/talkverse/talkverse-app) 연결은 talkverse-uk 가 한다 — 이 저장소에서 통합 앱을 고치거나 빌드하지 않는다.

**Grok 공지(2026-11-09, `~/logs/rc/RELAY_grok_20261109.md`)**: M4 uk 크롬(9231)에 옛 계정 재로그인(한도 남음, uk 방은 건드리지 말 것). 한자 세션 대행은 중단 — 이 세션이 자기 크롬(독일어 포트 미배정, 9233 예정)을 켜고 M4 에서 `/usr/bin/python3 ~/talkverse-uk/tools/grok_cookie_sync.py 9231 <자기 포트>`(ssh macmini4)로 쿠키를 맞춘 뒤 직접 처리. 요청 도구는 M6 `~/Hanja/tools/grok_req.py`·`grok_cdp.py` 를 복사해 쓴다. 크롬을 켜면 모델이 「전문가」인지 확인·전환: M4 `/usr/bin/python3 ~/talkverse-uk/tools/grok_mode.py <포트>`(확인만 `--check`) — 사용자 지시 2026-11-09.

**Grok 최소 프롬프트(사용자 지시 2026-11-09)**: 규칙은 `docs/GROK_RULES_de.md` 한 번, 방 첫 메시지 `python3 tools/rewrite_request.py --first`, 이후 편마다 파일 주소 한 줄(`data/review/grok/<편id>_prompt.md`). 그림이 처음과 달라지면 최초 통과 그림 기준(이미 만든 것은 그대로). 회화는 줄마다 감정 열 필수.

**멈춤(2026-11-25 사용자 지시, uk 전달)**: 첫 출시 언어가 베트남어로 바뀜(통합 앱) — 독일어는 단어 목록 새로 쓰기·늘리기와 단어 그림 요청을 멈춘다. 회화 그림은 공개 65편 것만, 그 밖은 단어 그림이 끝날 때까지 멈춤. Grok 도 독일어는 쓰지 않는다(짐프리·문법·베트남어·uk 만, 언어별 Grok 자리 배정 없음) — Grok 크롬을 켜지 말 것. **11-26 사용자 지시 「모든세션전달 그록 작업 중지」(uk 전달): 전 세션 Grok 중지** — 새로 보내지 않고 다시 시작은 사용자가 말할 때만. 11-26 확인: PC `Grok-Chrome-de-9258` 안 돎(다음 실행 없음, 마지막 11-22), 9258 안 열림, M4 de 크롬 0. 풀리는 것은 사용자가 말할 때.

**회화 원칙 추가(2026-11-09)**: 일상 장면 안에서 반전·러브·플러팅을 다 넣는다(줄이지 않음, 비현실적 설정만 금지 — `docs/DIALOGUE_RULES_de.md` §8). 음성 생성에 시간창은 없다(2026-11-09 「새벽 01:00~07:00 에만」 원칙은 2026-12-02 사용자 지시로 폐지). **2026-11-24 사용자 지시(uk 전달 「독일어는 TTS로 하라니까」): 독일어는 3090 MOSS 음성 줄에서 빠짐** — 회화 음성은 MOSS·VoxCPM 으로 만들지 않고 지금처럼 기기 TTS(`TtsService`, de_DE). 준비된 클라우드 TTS 없음. 시험 음성(trial.py)·모델 선택·「GPU 끝」 전달 모두 취소.

**PC Grok(사용자 지시 2026-11-09 "집필 시작 안 한 세션은 PC 에서", 작업 등록은 사용자 "허용")**: 포트 **9258**·프로필 `D:\chrome-grok-de`·작업 `Grok-Chrome-de-9258`(john), 포트표 uk c40e3a5a. ⚠ th 크롬도 9258 을 127.0.0.1 로 잡고 있어 de 크롬은 **::1 에만** 뜸 → 터널은 반드시 `ssh -fN -L '127.0.0.1:9258:[::1]:9258' pc`(M6), M4 도 같은 꼴(th 는 9259 로 옮길 예정, uk 31cd5148). 확인: `/json/list` 에 th 방(c/86e1…)이 보이면 잘못 붙은 것. 쿠키 `grok_cookie_sync.py 9231 9258`(M4), 모델 `grok_mode.py 9258` — 전문가 유지 확인(새 탭 OK). 회차: `zsh tools/grok_rewrite_run.sh [--chat <방>] <편id>...`(첫 메시지에 `docs/GROK_RULES_de.md`+편 JSON 첨부, 이후 `<id>.json` 한 줄+첨부; 결과 `data/review/grok/out/`). 2026-11-10 00:25 사용자 지시("작업 끄고 탭 닫고 대기")로 중단 — 26편 중 받은 것은 `data/review/grok/out/`(v1 = 재사용 금지 전 샘플). 이어서: 터널 다시 걸고(`::1` 꼴) `zsh tools/grok_rewrite_run.sh <남은 id...>`(있는 out 은 건너뜀), 3분 상한 적용됨. 그다음 받은 답 검토(초안 재사용 정도·레벨 문법) → final → apply_rewrite.

**남은 일(순서)**
1. **Grok 회화 재작성** — 11-09 13:30 재개(uk 공지), 사용자 지시 뒤. 준비물: 요청문 26편 `data/review/grok/<편id>_prompt.md`, 틀 `tools/prompts/rewrite_grok.md`, 반영 `tools/apply_rewrite.py`, 전송 `tools/grok_send.py` 등. 독일어 M4 Chrome 포트 미배정(기본값 9233) — 시작할 때 `~/talkverse/GROK_M4_LOGIN.md` 15행에 보태고 `~/chrome-grok-de` 생성. 샘플 1~2편 → 사용자 통과 → 본작업.
2. **사용자 결정 대기**: `docs/APP_STRATEGY_de.md` §7 결정 10개(M0 안드로이드 선행 여부·초안 노출·옛 L1 5편·학습 기록 보존 등), `docs/DIALOGUE_RULES_de.md` §3 세 가지(성별판 최소화·강세 부호 미표기·단어 상한 2,000 유지), 외계인 캐릭터 시트(A10).
3. **음성** — 독일어 음성 보류(사용자 지시), PC 순서 요청 금지. 재개되면 MOSS 개선판·VoxCPM2 중 사용자 선택 → `docs/AUDIO_QA_DE.md`.
4. **앱 M0 구조**(전략 §5) — 회화 R 폴더 로더·pubspec 주제 폴더·DB 시딩(학습 기록 보존 먼저)·레벨 선택·앱 소개 레벨표. 결정 1·2·5 뒤.
5. **알파벳과 발음 그림 교체** — `assets/images/ipa/` 는 출처 표기 없는 임시 그림(CC BY-SA). 출시 전 Grok 그림으로 바꿀 것.
6. 단어표 2,000위 확장(동결 해제됨, 원 말뭉치 재측정 필요) — 사용자 지시 뒤.

**주의**: 회화 28편은 모두 `draft: true`, 검사기 `tools/check_dialogues.py --align-rd`·`tools/level_grammar_check.py`·`tools/inflection_report.py`·`tools/tier_report.py`. 문법 배치 확정본 `docs/GRAMMAR_LEVELS_de.md`. 레마 도구 `tools/add_lemmas.py` 는 고치지 않는다(사용자 지시). 안드로이드·iOS 는 항상 같은 커밋으로 함께.

_2026-11-03 새로 씀. 앞 판(2026-10-11 메모·Zealot 확인 필요)은 이 판으로 대체 — 해결된 것은 지웠다._

## ⛔ 지금 지킬 것
- ~~새 학습 콘텐츠 작성 금지~~ — **2026-11-08 사용자 지시로 회화·회화 밖 콘텐츠 동결 모두 해제**(uk 전달 "둘 다 해제"). 회화 공통 원칙 링크·독일어 특이점은 CLAUDE.md 「화면 구성」.
- 아이콘은 talkverse.uk 세션 담당(`~/talkverse/branding/TONE.md`) — 아이콘 파일 직접 수정 금지.
- Grok 그림 요청은 한자 세션 경유(그림만, 글 시안은 이 세션이 직접). `~/talkverse/LANG_APP_REPLICATE_PROMPT.md` §9.
- **Grok·Gemini 를 직접 쓸 때(2026-11-03 사용자 지시)**: 사용자 지시가 있을 때만 켠다(M4 에 미리 켜 두지 않음). 쿠키 복사는 M4 안에서만(`~/chrome-grok` → `~/chrome-grok-de/Default/`), M4 에서 자기 포트(`GROK_CHROME_PORTS.md`)로 띄우고 M6 에서 `ssh -fN -L <로컬>:127.0.0.1:<포트> macmini4` 터널. 첨부는 M4 `/tmp/grok_att/de/`. 한 번에 한 작업, 연 탭은 끝나면 닫고 Chrome 도 끈다. 상세 `~/talkverse/GROK_M4_LOGIN.md`, 예 `~/talkverse/ko/tools/grok_base.py`.
  - 2026-11-03: M4 Grok 이 **새 계정**으로 로그인됨(원본 `~/chrome-grok`, 9222 — 예전 계정은 11/9 까지 한도, 새 계정엔 프로젝트·챗·GitHub 커넥터 없음). 시작할 때 순서: ① 쿠키를 M4 안에서 `~/chrome-grok` 에서 다시 복사 ② 샘플 1~2개 먼저 시험 ③ 결과를 사용자에게 알림(PushNotification)으로 통과 요청 ④ 통과 뒤 본작업. **사용자 지시 전엔 Grok 작업을 시작하지 않는다.**
  - Grok 회화 재작성·장면 컷 요청문 작성법: `/Users/talkverse/talkverse/GROK_PROMPT_GUIDE.md`(중국어앱이 돌려 통과한 방식 — 전문가 모델, 편마다 새 방, 답은 30초 뒤 다시 받기, 「판정 말고 재작성·모든 줄 새로」, 받은 재작성·컷은 그대로 쓰지 말고 리뷰, 컷은 한 요청에 1장). 틀 파일 `~/talkverse/zh/tools/`(prompts/rewrite_grok.md·rewrite_request.py·scene_prompts.py·grok_*.py)를 복사해 언어 코드만 바꾼다.
- **회화를 쓰게 되면(반전 비율, 원칙 §9)**: 카오스 30% 이상, 연애·플러팅 편마다 심쿵 한 줄(여성 주도 편 더 많이), 편마다 `twist_type`(chaos·slip·reveal·emotion·ignore), 새 편은 왕초보·초급 위주, 그림 = A·B 쌍 1컷(말풍선·글자 없음, `CHARACTERS.md` 첨부).

## 2026-11-04 추가 변경(일본어앱 8가지, 공통 프롬프터 §5-1) — 적용 상태
| # | 변경 | 이 앱 |
|---|---|---|
| ① | 말풍선 → 그림 아래 띠 | `SceneCut` `bubble` = `_LineStrip`(화자 이름표 + 한 줄), 재생 화면 컷엔 띠 없음(아래 캡션). du/Sie 배지는 작은 표식으로 그림 왼쪽 위에 남김 |
| ② | 그림 카드 앞면 한국어 | `dialogue_card_screen.dart` `_CardText` — 한국어 뜻 크게 + 「이 말을 독일어로 해 보세요」 |
| ③ | 문장 레마 ↔ 단어장 | `tools/add_lemmas.py`(spaCy 독일어 소형 모델, venv `~/.venvs/de`) → `L1.json` 턴 `lemmas`. 단어장 = `WordService`(번들 `assets/data/freq/lang_de_top.csv` 1,500 + `travel_words.json`), 칩 `lib/widgets/lemma_chips.dart` → `word_sheet.dart`. 내용어 94개 중 94% 단어장에 있음, 없는 5개 `data/review/write/missing_lemmas.csv`(Samstag·Apfelkuchen·Favorit·Museum·Okay → uk 세션) |
| ④ | 시작 때 그림 기기 내려받기 | `lib/services/content_sync.dart`(art/de), `lib/screens/sync_screen.dart`, `main.dart` `syncFirst`, 모든 그림 `artProvider()`. 장면 컷 조회는 `ContentSync.sceneIndex` 먼저 |
| ⑤ | DB 업데이트 번호 | `assets/data/version.json` `db: 3`(옛 `db_seeded_v2` 폐지). 번호가 다르면 단어·동사·회화 전부 다시 채움(`SeedLoader`). **데이터를 바꾸면 이 번호만 올린다** |
| ⑥ | 이름 없으면 묻기 | `lib/widgets/learner_setup_dialog.dart` `ensureLearnerName` — `{name}` 있는 편을 열 때. 지금 회화 5편은 이름이 고정(Minjun)이라 아직 안 뜸 |
| ⑦ | 여자 학습자 컷 | `ArtService.sceneCut` — 성별 여자면 `<편id>_f` 먼저. 컷은 아직 없음 |
| ⑧ | 조연 캐릭터 시트 | **미완** — 회화·반복 조연이 아직 없고 Grok 작업은 사용자 지시 전 대기. 회화가 생기면 Grok(한자 세션 경유)으로 2장 |
- 빈도 단어 화면: 그동안 비어 있던 `lang_es_top.csv` 를 지우고 절벽 1,500단어(`lang_de_top.csv`)를 `words` 표에 채움(region = R1~R5).

## 2026-11-07 단어·메뉴 개편(일본어앱 `docs/MENU_WORDS_2026-11-07.md` §1~§6) — 적용 상태
- **§1 절벽 단어**(`word_freq_screen.dart`): 20어 단원 · 네모 타일(순위·독음·그림·관사+단어·뜻, 탭=발음) · 「절벽구간 단어만 / 회화 단어 포함 (+6)」. 숫자는 `lib/core/cliff.dart` 한 곳. 회화 목록 `tools/conv_words.py` → `assets/data/freq/conv_words_de.json`.
  **R5 상한은 2,000(`kWordCap`)이지만 단어표는 1,500까지** — 1,501위 이후 새 단어는 콘텐츠 동결이라 쓰지 않았다. 동결이 풀리면 `lang_de_top.csv` 를 2,000위까지 늘리고 `kWordListEnd`·`kWordListEndPct`·앱 소개 문구를 고친다.
- **§2 문자 기준**: 일본어·중국어만 — 해당 없음.
- **§3 앱 소개**(`about_screen.dart`): 레일 맨 아래 + 프로필 → 정보. 단어 기준 · 산출 방식 · 쓰는 곳. 표는 앱 단어표 경계 81·111·280·822, 머리글·주석은 공식 89·130·317·1,084. 누적 끝값 약 84%(원 목록 약 1,950항목).
- **§4 메뉴**: 홈을 기초 → 문법 → 회화 → 단어 → 참고 묶음으로. 프로필에서 앱 업데이트 타일·TTS·변종·테마·Stack 삭제. **학습 탭(`ConversationScreen`)은 남겼다** — 빼면 탭 자리가 비고 「오늘의 학습」이 쓰는 화면이라 새 회화가 생길 때 정리. 「앱 업데이트」 화면 코드(`update_screen.dart`)는 남아 있고 타일만 없다 → CLAUDE.md §2·§6 의 폰 업데이트 설명은 옛 내용(Zealot 으로 받는다).
- **§5**: 「말하기」→「문장 말하기」, 부제 「한글 보고 독일어로」, 회화 바로 다음 칸. 단계 시간은 이 앱 값(10·5·2초) 그대로.
- **§6**: 회화 문장 내용어 탭 → 단어창(`GenderText` `lemmas`, 단어장에 있으면 밑줄). 한글 독음 전역 토글 `KoReadingPrefs` 기본 미표시, 켤 때 스낵바, 회화·카드·절벽 단어 앱바 + 프로필 설정. 길게 누르기(한자 시트)는 해당 없음.

## 2026-11-07 회화 초안(사용자 지시, uk 전달)

- 처음 지시는 전체 초안이었으나 **굴절어는 레벨별 1편만**으로 줄었다. 쓴 것 4편(`draft: true`): `r1_survival_s1`·`r2_love_b1`·`r3_life_b1`(du 전환 장면)·`r4_work_b1`. 더 쓰지 말고 uk 지시를 기다린다.
- 앱은 아직 `L1.json` 만 읽고 `R*/` 는 번들에 없어서 앱에 안 나온다. Grok 재작성은 주간 한도로 11-10 까지 막힘 — 사용자 지시 뒤 재작성.
- 새 도구: `tools/check_dialogues.py`, `tools/rd_de.py`(단어장 독음 우선, 규칙은 단어장과 74% 일치 — 독음은 손으로 쓰고 대조용으로 쓴다), 표현 풀 `data/expressions/top_expressions.csv`.
- 앞으로 쓰는 회화는 턴마다 `emotion`(`~/talkverse/ja/data/tts/PLAN_GUIDE.md` 의 16개), 감정이 바뀌는 턴은 `segs` 를 함께 쓴다(사용자 지시, uk 전달). 초안 4편은 `data/tts/plan/` 에 감정 계획이 있다.
- 감정 계획은 손으로 쓰지 않는다: 회화 파일의 `emotion`·`segs` → `tools/tts/make_plan.py` → `data/tts/plan/`(run_all 이 시작할 때 부름). 고정 인물·조연의 목소리는 `data/tts/voices.json` 의 `cast`. 검사기가 감정 없는 턴을 오류로 잡는다.
- 음성: 4편 86조각 생성 끝(100줄, 약 347초), R2 에만 올렸고 D1 `audio_lines` 에는 넣지 않았다(`NO_DB=1`, 초안이라서). 넣으려면 `tools/tts/pack.py <wav폴더> <편id>... --upload`. 작업 폴더 `~/tts_work/de`.
- 사용자 청취 "독일어 품질 안좋아" → 점검 결과·개선안 `docs/AUDIO_QA_DE.md`. 전편·재생성 순서는 uk 가 잡는다. 11번 재생성 "지금 시작" 도 이 개선안 결정 뒤로 본다.
- 개선 시험 끝(2026-11-08): `r1_survival_s1` 은 MOSS·VoxCPM2 두 판, r2 11번 재생성 완료. 사용자 청취로 모델을 고른 뒤 r2~r4 를 `TTS_OUT` 을 나눠 다시 만든다(`make_plan.py` 가 문장 단위로 쪼개므로 옛 wav 와 이름이 다르다).
- 레마는 `tools/add_lemmas.py` 그대로(사용자 지시로 고치지 않음). 소형 모델 오류(Taß·Hättest·Gute)가 남아 있다.

## 2026-11-08 알파벳과 발음(공통 프롬프터 §5-3)

- 홈 「기초」 첫 칸 `lib/screens/alphabet_screen.dart` + `lib/widgets/alphabet_sound_sheet.dart`·`de_vowel_chart.dart`, 데이터 `lib/services/de_phonetics.dart`(6묶음 57단위, 예시 단어는 단어장 그대로). 글자 탭 = 1초 뒤 기기 TTS·다시 듣기·IPA·조음 위치·모음 비교·한국어 비교.
- `assets/images/ipa/` 두 장은 일본어앱에서 복사한 **임시 그림 — 출처 표기 없음(사용자 지시 "출처표기삭제 어차피 출시전 삭제")**. 출시 전에 Grok 그림으로 바꿀 것(CC BY-SA 그림이라 표기 없이 출시하면 안 된다).

## 2026-11-08 회화 전편 초안 · 음성 보류 · Grok 준비

- 회화 초안 28편(레벨 0~5, `docs/DIALOGUE_RULES_de.md` §5·§6), 리뷰 페이지 REVIEW_de 게시(uk). 앱 빌드 전략 `docs/APP_STRATEGY_de.md`(Fable) — 결정 10개 대기.
- **독일어 음성은 보류(사용자 지시 2026-11-08) — PC 순서 요청도 하지 않는다.** MOSS 개선판·VoxCPM2 비교본은 R2 에 있음(`docs/AUDIO_QA_DE.md`).
- Grok 재작성 준비 끝(실행은 사용자 지시 뒤, 주간 한도 11-10): 틀 `tools/prompts/rewrite_grok.md`, 요청문 26편 `data/review/grok/<편id>_prompt.md`(`tools/rewrite_request.py`), 반영 `tools/apply_rewrite.py`, 전송 `tools/grok_send.py`·`grok_fetch.py`·`grok_wait.py`(중국어앱 복사). 독일어용 M4 Chrome 포트는 아직 배정 전 — 스크립트 기본값 9233(비어 있음), 시작할 때 `GROK_M4_LOGIN.md` 15행에 보태고 M4 `~/chrome-grok-de` 를 만든다. 순서: 샘플 1~2편 → 사용자 통과 → 본작업, 편마다 새 대화방, 「전문가」 모델.

## 현재 상태 (2026-11-03 00:50)
| 항목 | 상태 |
|---|---|
| 캐릭터 시안 ① | **통과** 2026-11-03 — `data/review/art/chars_de_v1.jpg`, 고정 인물표 `data/review/art/CHARACTERS.md`(레나·미아·요나스·펠릭스 + 학습자 남녀, 베를린) |
| UX/UI 시안 ② | **통과** 2026-11-03 — 글 `data/review/uxui/sian_de_01.md`(직접 작성), 그림 `sian_de_01.jpg`. 일본어앱 시안 02 + 독일어 칸 2개(명사 성 점·단어 시트 / du·Sie 배지) |
| 아이패드 빌드 ③ | **완료** — 두 화면(레일·왼쪽 칸·오른쪽 칸), 만화책 읽기형 회화 리더, 그림 카드, 진행 탭 성과 데스크, 프로필 학습자 이름·성별. iPad Air 13 스크린샷 9장 넘침 0·예외 0(`integration_test/dialogue_pane_test.dart`, `tools/pane_shots.py`) |
| Talkverse ID 로그인·평생 이용권 | 코드 들어감(`lib/data/account.dart`·`purchase.dart`·`entitlement.dart`, 로그인·잠금 시트, 프로필 계정 칸). client_id `de`, 딥링크 `talkverse.de://auth`, 상품 iOS `com.talkverse.germanUniverse.lifetime` / Android `lang_de`. **잠긴 콘텐츠 없음** |
| Android | CI 빌드 16(`5fd0aca`, 가격표·통합 앱 연결점) → Zealot https://apps.talkverse.uk/8itFp/426 , PC 백업. 그 전 14 /8itFp/371(알파벳과 발음), 13 /8itFp/349
| iOS | TestFlight **2611091216**(`5fd0aca`, Apple 로그인 entitlement 확인). 그 전 2611081703(알파벳과 발음) |
| 서명 키 | 원래 키 그대로(SHA-1 `9C:C4:…`), PC `D:\keys\talkverse-de\` 백업, Doppler `SIGNKEY_*` |
| 저작권 | 출처 이름 든 파서·주석 삭제(`2db89c2`). 과거 이력 9커밋에 이름이 남아 있음 — 정리 안 함 |
| 태그 | `pre-grok-uxui` = UX 시안 적용 전(`75cc18b`) |

## 다음 할 일 (순서대로)
1. ~~단어 그림 리스트~~ — **완료 2026-11-03**: `talkverselab/talkversehanja` `talkverse_art/words/de.csv`(1,500단어, 실측 기준으로 교체)·`de_food.csv`(음식 50). 아래 「절벽 구간」 참고.
2. 사용자 결정 대기:
   - 평생 이용권이 무엇을 여는지(없으면 App Store 심사 3.1.1 거절 위험). 정해지면 `Entitlement.premium` 으로 잠그고 `docs/store/review_notes.md` 의 구매 위치 문구 수정.
   - 과거 커밋 이력 정리(filter-repo + 강제 push) 여부.
   - 스토어 인앱 상품 등록(사용자) — 등록 전엔 결제 시트가 「스토어에 연결하는 중…」.
3. 회화 작업이 풀리면: 새 구조(R0~R4·주제별 편 JSON) + 턴 `nouns`·편 `register` 칸을 채우면 UX 칸 1·2 가 켜진다(`lib/services/dialogue_service.dart` NounInfo·registerAt). du/Sie 규칙·독음 표기표는 CLAUDE.md.
4. 장면 컷: 회화 편이 생기면 편당 4컷(§10) — `CHARACTERS.md` 첨부. 앱은 `/art/de/scene/manifest` 를 자동으로 읽는다.

## 절벽 구간 (2026-11-03, 사용자 지시 "실측값으로 바꿔")
- **실측**: 독일·오스트리아·스위스에서 만든 영화·드라마(번역 더빙·외국 작품 제외) 자막 28,337개, 1억 2,746만 토큰을 레마+품사 단위로 센 값 — 러시아어앱 세션이 만든 분석(`~/talkverse/ru/_opus_build/analysis_de_domestic/`: `cliff_summary.txt`·`top5000_lemma.csv`). 자국 작품은 작품 번호를 제작 국가 정보로 거꾸로 조회해 걸렀다(방법은 러시아어앱 세션, 출처 이름은 파일에 적지 않는다).
- **공식 경계(레마+품사, 원 순위)**: R1 89(55%) · R2 130(60%) · R3 317(70%) · R4 1,084(80%). /cliff/ 사이트 값으로 쓸 것은 이 숫자.
- **그림용 목록 `de.csv`**(talkversehanja `talkverse_art/words/de.csv`): 원 목록 상위 1,960항목의 자동 레마 오류를 고치고(komm→kommen, mir→ich, 명사 대문자·성), 이름·외국어·감탄음을 빼고 같은 레마를 합친 1,500단어. 수준은 원 경계의 **빈도 문턱**(89위 217,803회 · 130위 124,937회 · 317위 38,199회 · 1,084위 8,423회) 이상이면 그 구간 → **R1 1~81 · R2 82~111 · R3 112~280 · R4 281~822 · R5 823~1,500(절벽 밖)**. 같은 레마를 합쳐서 원 순위보다 앞당겨진다. 그림 가능 Y 504.
- 처음 낸 Opus 추정치(R1 103·R2 159·R3 512)는 이 실측값으로 대체.

## 배포 절차 요약
- Android: master 푸시 → CI(빌드 번호 = 실행 번호) → `tools/zealot_push.sh --ci "변경 한 줄"` → PC 백업. `**.md`·`tools/**`·`ios/**` 만 바뀐 푸시는 빌드 안 함.
- iOS: `bash tools/ios_release.sh`(백그라운드, 8~12분, 빌드 번호 = KST yymmddHHMM) → 끝나면 ipa 를 풀어 `codesign -d --entitlements :-` 에 `applesignin` 확인.
- 빌드 뒤 잡음(xcconfig·xcscheme·Podfile·swiftpm·launch_background 등 CRLF)은 커밋하지 않는다.

### 운영 사실 (2026-12-02 CLAUDE.md 에서 옮김 — 지금도 맞는 것만)
- **이름**: Zealot 앱이름 「독일어유니버스」(고정). Android applicationId `com.talkverse.german_universe`, iOS 번들 ID `com.talkverse.germanUniverse`. 저장소 `talkverselab/talkverse-de`(공개).
- **서명 키**: `android/app/signing-key.jks` + `android/key.properties`(둘 다 커밋 금지, `.gitignore`). SHA-1 `9C:C4:BC:93:26:38:BE:43:A3:98:2D:F2:0B:71:C4:75:02:88:47:6B` — 폰에 깔린 앱과 같은 키. CI 는 리포 시크릿 `ANDROID_DEBUG_KEYSTORE_BASE64` 를 복원해 서명(`Restore signing key` 단계를 지우거나 release 서명을 debug 로 되돌리지 말 것 — 러너가 매번 새 키를 만든다).
  - **새 키스토어를 만들지 말고 `signing-key.jks` 를 지우거나 덮어쓰지 말 것** — 서명이 바뀌면 앱을 지우고 다시 깔아야 해 학습 기록이 사라진다. M4·M6 의 `~/.android/debug.keystore` 는 **다른 키**라 복사해 쓰면 안 된다.
  - 없어지면 Doppler `keys/prd` 의 `SIGNKEY_*`(어느 이름인지는 `SIGNKEY_INDEX`) 또는 PC `D:\keys\talkverse-de\` 에서 복원.
  - 설치가 `INSTALL_FAILED_UPDATE_INCOMPATIBLE` 이면 앱을 지우지 말고 `apksigner verify --print-certs <apk> | grep SHA-1` 부터.
- **로컬 빌드**: `flutter build apk --release --build-number=<N>`(N 은 `latest.json` 의 `build`·직전 Zealot 빌드보다 큰 수 — pubspec 은 `+1` 이라 안 주면 설치 거부). `tools/zealot_push.sh` 는 서명 SHA-1 이 다르면 올리지 않는다.
- **앱 안 업데이트**: master 푸시 → CI 가 서명 APK·`latest.json` 을 `latest` 릴리스에 올림 → 앱 설정 「앱 업데이트」(Android 전용, iOS 는 TestFlight).
- **케이블 설치**: `adb -s <기기> install --user 0 -r <apk>` — 프로필을 안 주면 듀얼 메신저 프로필에도 깔려 아이콘이 둘 생긴다.
- **공개 저장소**: 자막·말뭉치 제공처, 책·드라마·영화 이름, 저작권 있는 원문을 코드·에셋·문서·파일명 어디에도 넣지 않는다.
- **음성학·조음 자료(문법 세션, 12-02)**: `~/talkverse/grammar-anim/phon/`(읽기만, 안내 `phon/data/README.md`) — 22개 언어 음소 목록(자동 추출·검수 전, 독일어 항목은 쓰기 전에 검수), 입 단면 조음도 SVG(`src/commons/sagittal_cc0/` CC0 우선, `articulation_named/` 는 출처 표시 필요). 「알파벳과 발음」·독음 규칙(`rd_de`)을 고칠 때 참고.
- **출시국 43개국 — `~/talkverse/LAUNCH_COUNTRIES.md`**(12-02 확정, uk 전달 12-03). 첫 출시는 한국 1개국, 중국 본토 제외, 스토어 등록 때 이 43개국만, 인도는 현지 가격. 독일어에 걸리는 점: 유럽은 독일·프랑스·이탈리아·네덜란드 4개국뿐 — **오스트리아·스위스는 출시국이 아니다**(스토어 설명문·등록 문서에 넣지 않는다, 앱 변이도 표준 독일어 `de_DE` 한 판). 지금 `docs/store/` 문서에는 나라 이름이 없어 고칠 것 없음.
- **코드 규칙**: 화면 문구는 `tr()`/`trf()` + `lib/core/l10n_dict.dart` 세 사전, 플랫폼 판단은 `lib/core/platform.dart`, 아래 고정 버튼은 `bottomInset(context)`, iOS 재생 카테고리·마이크 권한 문구는 지우지 않는다. 대상어 칸 이름 `es` 는 템플릿 흔적.

## 2026-11-10 종료 상태 (사용자 지시 "M6 꽉 참 — 정리 후 세션 닫기")
- 정리: build/·.dart_tool/·android/.gradle·ios/Pods·tools/__pycache__ 삭제(약 4.2GB). 다시 빌드할 땐 `flutter pub get` → iOS 는 `pod install`.
- Grok 재작성: 26편 중 14편(R0~R2) 답 `data/review/grok/out/`, 남은 12편(R3~R5, r3_friends_b1 포함). Grok 주간 한도 11/16 초기화 — 그 뒤 재개. 터널은 `ssh -fN -L '127.0.0.1:9258:[::1]:9258' pc`(th 가 9259 로 옮겼으면 일반 꼴도 됨, `/json/list` 로 de 방인지 확인).
- 다음 할 일: ① 받은 14편 검토(초안 재사용·레벨 문법) → `data/review/final/` → `apply_rewrite.py` → `check_dialogues.py --fix-rd --align-rd` ② 남은 12편 재작성 ③ 자산 DB 업로드 — 공용 `talkverse-db` 에 회화·문장·음성·단어표 표가 없어 uk 세션이 표 이름·칸을 정해 주면 올림(그림은 uk). IPA 임시 그림은 올리지 않음.
- 지울 후보(애매해 남김): 없음.

## 2026-11-18 통합 앱 iOS 심사 준비 — 일본어앱 수준 맞추기 (일본어앱 세션 전달, 사용자 지시)
전달문 `~/talkverse/ja/docs/RELAY_2026-11-18_ja_parity.md`. 심사 준비 기준 = 회화 급마다 30%(일본어앱 기준 R0 14·R1 21·R2 17·R3 13·R4 1, 합 65 안팎) · 단어 그림은 공용 DB · 장면 컷 10장 · 원고 서버 받기.
- **완료 — 원고 서버 받기**(`0a045d3`): `lib/services/script_sync.dart`(ja 이식, root `art/script/de`, 기기 `Application Support/de/script/`), `embedInit` 에서 그림 내려받기 앞에 refresh(15초), `DialogueService` 가 R0~R5 편 파일을 `ScriptSync.load` 로 읽음(그전엔 옛 L1 5편만 읽고 R 초안 28편은 화면에 안 나왔음 — 이제 나옴. L1 은 그대로). 서버 R2 `talkverse-art/script/de/` 에 rev 1(28편 파일 + index.json) 올림, 실제 서버로 받기 시험 통과. 원고를 고치면 `python3 tools/script_publish.py --publish` → `assets/data/script_rev.json` 커밋. 편 id·턴 번호 잠금 `data/review/turn_lock_de.json`(`tools/turn_lock.py`).
- **남은 것(일본어앱 수준)**: ① 회화 28 → 65편 안팎(급마다 분산, R0 이 2편뿐이라 가장 부족) — Grok 재작성 14편 반영 + 남은 12편 + 새 편 ② 언어감각 과정(de 에는 화면·데이터 없음 — ja `sense_course_screen.dart`·`grammar/sense_course.json` 꼴로 독일어 걸림돌 순서 10급 × 외울 대화 10줄 + 참고) ③ 단어 복습 4지선다 퀴즈(ja `gairaigo_quiz_screen.dart` 를 단어 복습에 재사용 — 독일어는 외래어 표기가 따로 없음) ④ 회화 첫 화면 카드 이름 표시(ja 111) 확인 ⑤ 장면 컷 10장 ⑥ 단어 그림은 공용 DB(`/art/de/manifest`) 그대로. 한자 연습·높임말 급은 해당 없음.
- 통합 앱에 알릴 것: 패키지 `german_universe`, 새 에셋 `assets/data/script_rev.json`, 새 의존성 없음(crypto·http 원래 있음), 서버 원고 rev 1.
- **회화 원칙(uk 전달, 사용자 지시 2026-11-18)**: Claude 는 초안(상황·인물·반전·단어 배치)까지만 쓴다. 대사는 Grok 「빠른」 모드가 모든 줄을 새로 쓰고, 그 답을 그대로 붙인다(Claude 는 다듬지 않음). Claude 가 손대는 것은 형식(JSON·독음·감정·단어 칩)·검사기·12+ 점검뿐. Grok 은 시작 전에 uk 에 「N편」을 알리고 순서를 받는다. uk 에 보고함: Grok 안 거친 편 33(R 초안 28 서버 rev 1 + L1 5) — 다시 쓸지는 사용자 결정 대기. Grok 12편(R3~R5) 순서 요청함.
- **Grok 답 13편 반영(서버 원고 rev 2)**: R0~R2 13편을 Grok 문장 그대로(`data/review/final/<편>.txt` = Grok 답의 번호 줄 그대로) → `apply_rewrite.py` → `check_dialogues.py --fix-rd --align-rd` → `add_lemmas.py` → `script_publish.py --publish`. 앱 새 빌드 없이 받는다. `r1_culture_a1` 은 Grok 답이 3줄에서 끊겨(3분 상한) 반영하지 않음 → 다음 Grok 차례에 다시. **Grok 순서 = uk 기준 3번, 「de 시작」을 받으면 13편(R3~R5 12 + r1_culture_a1)**, PC 크롬 9258. 남은 검사기 경고 2(r1_survival_s1 Sie·r2_love_b1 Wir, Grok 전 초안). 배포: Zealot 빌드 18 https://apps.talkverse.uk/8itFp/496 (PC 백업) · TestFlight 2611181430.
- **새 회화 36편 초안(대사 없음, 사용자 선택 「회화 65편 먼저」 2026-11-18)**: 목표 R0 14·R1 18·R2 14·R3 10·R4 4·R5 4 = 64(ja 30% 분배를 de 6급에 맞춤) → 새로 R0 12·R1 10·R2 8·R3 6. `tools/make_drafts.py` 표 → `data/drafts/<R>/<주제>/<편>.json`(턴마다 `beat`·`emotion`, 편 `words`, `outline: true`, es·ko 비움 — 앱에 안 실림). 카오스 12/36. Grok 답 받으면: `grep -E '^([0-9]+ [A-Z]: |추천 표현:)' data/review/grok/out/<편>.md > data/review/final/<편>.txt` → `apply_rewrite.py <편>`(초안이면 assets 로 옮기고 추천 표현을 expressions 로) → `check_dialogues.py --fix-rd --align-rd` → `tools/clean_notes.py`(메모의 작성용 표시 지움) → `~/.venvs/de/bin/python tools/add_lemmas.py` → 12+ 점검 → `script_publish.py --publish`. 새 주제 폴더(R0/life 등)도 서버 받기(`added`)로 새 빌드 없이 나간다 — 다음 빌드 때 pubspec 에 폴더를 더할 것.
- Grok 모드: `tools/grok_text.py` 검사를 「빠른」으로 바꿈(사용자 지시 11-18). Grok 전체 대기 = 13(재작성) + 36(새 편) = 49편, uk 순서 3번.
- **Grok 순서(uk 11-18)**: 두 번으로 나눔. ① 「de 시작」 → 재작성 13편만 → uk 에 「Grok 끝」 ② 새 편 36편은 pt·my·es·th·mn 뒤, tr 62편 앞 순번으로 uk 가 따로 「de 시작」. 그 전엔 시작하지 말 것. 긴 방에서 3분 TIMEOUT 은 오판일 수 있음 — 다시 요청하기 전에 방의 답을 먼저 읽고, 방은 20~30편마다 새로.
- **Grok 다시 쓰기 13편 반영(2026-11-18 22:15, 서버 원고 rev 3, f43000d)**: R3~R5 12 + r1_culture_a1. 첨부는 대사 비운 뼈대(`tools/grok_brief.py` → `data/review/grok/brief/`). Grok 이 화자를 이름(Lena)으로 쓰므로 final 만들 때 이름 → 글자 변환(speakers 역매핑)하고 턴 번호·화자 순서를 원본과 대조. 검사기 경고 r4_culture_b1(Sie=그녀)·r5_work_b1(친구에게 du)은 오판. 9258 로그인 풀리면 헝가리어앱(M4 9231 쿠키), 모드는 uk `grok_mode.py` 를 「빠른」으로 바꿔 씀. uk 에 「Grok 끝」 보냄. Claude 작성 남은 편 7(R 2 + L1 5). 다음 = 새 36편, uk 두 번째 「de 시작」 대기.
- **새 36편 반영(2026-11-19 02:30, rev 4, 0000197) → 64편**: R0 14·R1 18·R2 14·R3 10·R4 4·R5 4. 배포: Zealot 빌드 21 https://apps.talkverse.uk/8itFp/511 (PC 백업) · TestFlight 2611190230. 남은 검사 31편(표현 풀 <2, 그중 4편 R0~R2 복수) → 초안 손질 끝(`tools/fix_drafts.py`, 4056814), uk 「de 고침 시작」 대기(아랍어·영어 뒤). 돌릴 때: `data/review/grok/fix_ids_20261119.txt` 의 편들 out/<편>.md 를 out/<편>.v1.md 로 옮긴 뒤 `grok_rewrite_run.sh`(방 20편 이하) → `tools/grok_final.py` → apply_rewrite … publish.
- **고침 31편 반영(2026-11-19 05:20, rev 5, 28d12e3)**: 표현 풀·R0~R2 단수 경고 모두 해소. 검사기 남은 4 = 오판 2(r4_culture_b1 Sie=그녀, r5_work_b1 친구에게 du) + Grok 전 Claude 초안 2(r1_survival_s1·r2_love_b1, 사용자 결정 대기). 3분 상한 끊김 5편은 새 방에서 다시 받음(옛 답 `out/<편>.cut.md`, 첫 판 `.v1.md`). Grok 메모 칸의 작업 표시(새로 씀/작성·필수)는 앱에 💡로 보여 지움 — 다음 반영 때도 같은 처리. uk 에 「Grok 끝」 보냄. 앱은 자료만 바뀌어 서버 받기로 나감(새 빌드 불필요).
- **Claude 작성 남은 7편 Grok 다시 쓰기(2026-11-19 20:20, 사용자 지시 「그록 다시 써」, rev 7, 64ba6c7)**: r1_survival_s1·r2_love_b1 + 옛 L1 5편. 초안(beat·words·must)은 `data/drafts/R1/survival/`·`R2/love/`·`L1/l1/l1_ep*.json`, 점원도 Sie 대신 주어 없는 가게 표현. L1 은 `tools/apply_l1.py`(L1.json 번들 — 서버 받기 아님, 새 빌드로 나감). **version.json db 는 올리지 않음** — 올리면 SeedLoader 가 user_progress 를 지워 학습 기록이 사라진다. 그래서 문장 카드(DB turns)에는 옛 L1 문장이 남고, 회화 화면(L1.json 직접 읽음)은 새 문장. 이제 Claude 가 대사를 쓴 편 0. 검사기 남은 2 = 오판(r4_culture_b1·r5_work_b1). Grok 대사에서 눈에 띈 어색함(손대지 않음): r1_survival_s1 8 「Stimmt so」 ko 「맞아요」(실제 뜻 「잔돈은 됐어요」), l1_ep4 6 「Wo siehst du mich?」, r2_love_b1 8 「Nein, ich einfach so.」, l1_ep5 5 「Mit dir ist der Film nett.」. 배포: Zealot 빌드 24 https://apps.talkverse.uk/8itFp/518 (PC 백업) · TestFlight 2611192018.

## 2026-11-22 심사 준비 마무리 (사용자 「감각 과정·컷 10장 — 당연히 진행」, 「막힌 것은 각자 판단대로 완료」 — uk 전달)
- **언어감각 과정**: 화면 `lib/screens/sense_course_screen.dart`(ja 이식, 키 who·de·rd·ko, `{조각|번호}` 색 짝), 데이터 `assets/data/grammar/sense_course.json` = `tools/build_sense.py`. 10급(관사와 성 → 동사 끝 → V2 → 분리동사 → 조동사·끝 동사 → 4격 → 3격 → 현재완료 → 부문장 → du/Sie). 외울 대화 10줄은 Grok 「빠른」 답 그대로(`data/sense/out/L*.md`, 규칙 `docs/GROK_SENSE_de.md`, 요청 `tools/grok_sense_run.sh`), 참고는 설명(내가 씀) + 예문은 앱 회화 줄에서 정규식으로 골라 옴. 서버 원고에 포함(rev 8). `video_player` 의존성은 넣지 않음(영상 자리는 「영상 준비 중」). L8 은 haben/sein 에 한국어 짝이 없어 마커 짝이 한쪽만 — 그대로 둠.
- **단어 복습 4지선다**: `lib/screens/word_quiz_screen.dart`(ja gairaigo 퀴즈 이식) — 단어→뜻 / 뜻→단어, 10문제, 틀린 단어 먼저(`Prefs` `word_quiz_wrong`). 홈 단어 묶음에 「단어 복습 퀴즈」.
- **장면 컷 10장(심사 기준 「회화 그림 10장」)**: 고른 방식 = 10편 × 1컷(반전 턴 순간), 급마다 분산(R0 3·R1 3·R2~R5 1씩): r0_love_a3·r0_life_a1·r0_friends_a5·r1_friends_a2·r1_life_a2·r1_love_a4·r2_love_b1·r3_love_b1·r4_culture_b1·r5_culture_b1. 컷 하나면 앱이 모든 턴에 그 컷을 씀. 인물 시트 `data/review/art/chars_de_v1.jpg`(Grok, Mia·Lena·Felix·Jonas·학습자 남) — 앞으로 컷은 이 시트 첨부. 요청문 `tools/scene_prompts_de.py`, 받기 `tools/grok_image_pc.py`(생성 그림은 URL 에 `/generated/` — 첨부 미리보기와 구분), 원본 `~/talkverse/de-art/scene/de/<편>/cut1.jpg`(저장소 밖), 올리기 `tools/scene_upload.py`(R2 + D1 art_scenes lang=de, 2026-11-22 10장 올림, 매니페스트 10 확인). 여자 학습자판(_f)은 없음 — 앱은 기본 컷으로 대신.
- **Grok 어색한 대사 4편 다시 받음(rev 9)**: r1_survival_s1·r2_love_b1·l1_ep4·l1_ep5 초안 must 에 「문법 맞는 실제 문장·번역은 실제 뜻」 추가 → 새 방. Stimmt so=잔돈은 됐어요로 바로잡힘. l1_ep5 5번 「Mit dir ist der Film nett.」는 Grok 이 또 같게 씀 — 그대로 둠(대사 손대지 않는 원칙).
- 크롬 9258 은 작업 끝에 끔(사용자 크롬 규칙 2026-11-22).
- 배포(2026-11-22): Zealot 빌드 25 https://apps.talkverse.uk/8itFp/539 (PC 백업) · TestFlight 2611221644. 서버 원고 rev 9. 심사 준비 기준(회화 30%·단어 그림 공용 DB·장면 컷 10장·원고 서버 받기) + ja 수준(언어감각·4지선다) 모두 끝. 남은 것: 독일어 음성(보류, 사용자 지시) · 전략 §7 결정들.
- 심사 정리(2026-11-22 18:00, uk 판단 전달): 빈 「성·수」 타일 삭제, 언어감각 영상 칸 숨김, 편 없는 회화 급 숨김(0b2eb75). 로그인 구글·네이버·카카오 「준비 중」 단추는 사용자 지시(버튼 순서)라 그대로 — uk 가 사용자께 여쭙는 중. 배포: Zealot 빌드 27 https://apps.talkverse.uk/8itFp/548 · TestFlight 2611221801. **PC 작업 잠시 멈춤(사용자 11-22 19시, uk 전달)** — 풀린 뒤(18:33) APK·IPA(2611221801) PC 백업 끝.
- **음성 보류 해제(2026-11-22 19:48, 사용자 「니가 판단해 진행」 → uk 판단)**: 모델 3090 MOSS(bf16), 순서 = 3090 음성 줄 맨 끝(uk 가 비면 「de 지금 시작」). 준비 끝: 조연 목소리 5명 배정(`data/tts/voices.json` cast — Frau Schulz=woman_o, Kellner·Kontrolleur·Herr Wagner=man_m, Apothekerin=woman_m), 감정 계획 64편(R0~R5, 오류 0 — 옛 L1 5편은 번들이라 제외), `run_all.py` 에 3090 사용 8GB 이하일 때만 보내는 문(`gpu_free`). 시작 명령: `~/.venvs/de/bin/python tools/tts/run_all.py <작업폴더>`. **앱에는 아직 생성 음성 재생이 없다**(`AudioService` 는 정의만, 회화 화면은 기기 TTS) — 음성이 나오기 전에 ja 처럼 서버 음성 받기·재생을 이어야 함(심사 뒤에, 지금은 녹음 없는 줄 = 기기 TTS 지시대로). 진행 상태는 `~/bin/tv-progress de <상태> …` 로 출시 체크리스트 페이지에.

## 2026-11-22 밤 — 토크버스 커리큘럼(전 언어 공통, uk 전달)
- 기준 `~/talkverse/CURRICULUM_SPEC.md`. ja ceb91c3 을 옮김(fedf451) + 칩 줄 Wrap(b3972d5). 저장 `de_curriculum_v1`. 홈 카드 + 정규과정 첫 타일.
- 사용자 결정 「넣어야지」 → 심사 빌드에 커리큘럼 보임. AI 회화 작성(custom_script_*)은 이식만, `kCustomScriptLive=false` 숨김(공개 여부 사용자 결정 대기, 작성기는 uk 공용).
- 빌드: Zealot 28 https://apps.talkverse.uk/8itFp/618 · TestFlight 2611222155. PC 백업 끝.

## 2026-11-23 새벽 — 문법 서버 받기(사용자 지시, uk·문법 세션 전달)
- 문법 스텝 = 원고 목록(`ScriptSync.files`)의 `grammar/lessonN.json` 전부 — 개수 고정 없음, 서버에서 더하면 보이고 빼면 사라짐, 못 받으면 묶음 목록, 빈 스텝 숨김. 언어감각은 sense_course.json 의 급 목록(빈 급 숨김). `script_publish.py` 에 grammar/lesson*.json 포함, 서버 rev 10(a0b4d48).
- 내용 있는 스텝: 문법 1/15, 언어감각 10/15. lesson2~15 작성 담당은 uk 에 물음(Claude 로, 12+ 점검 뒤 서버로만 올리면 앱 재출시 불필요).
- 빌드: Zealot 29 https://apps.talkverse.uk/8itFp/637 · TestFlight 2611222331. M6 디스크 규칙(uk): iOS 빌드 전 df 10GB↑·다른 xcodebuild 없음 확인(`pgrep -x xcodebuild` — `pgrep -f` 는 대기 셸 자신에 걸림), 올린 뒤 build/ 바로 삭제.

## 2026-11-23 낮 — 커리큘럼 §12(1~5단계, 내용은 서버 DB)
- 단계·편 목록 = `assets/curriculum_de.json`(uk 기본값, 64편 id 모두 일치) → 서버 `GET https://talkverse.uk/api/curriculum/de`(배포 전 404) rev 가 높으면 받아 Prefs `curriculum_plan` 에 두고 씀. 없는 편 건너뜀·빈 단계 숨김, 옛 R 진도 → 단계, JSON 실패 → 회화 레벨. pick·pass·daily·title·desc 모두 JSON(없으면 3·5·10/80/1·2·3). d6ead5d · b2f0514.
- 빌드: Zealot 30 https://apps.talkverse.uk/8itFp/663 · TestFlight 2611231205(d6ead5d 기준 — b2f0514 덧붙임은 다음 빌드).
- 음성 받아쓰기 검사 캐시 버그 고침 90a643f(이름+원고 해시+파일 시각).

## 2026-11-23 오후 — 심사 수정·이용권(uk 출시 점검, 사용자 「심사막을 부분 다 수정」「1 2 모두 진행」)
- bb15ea4: 이메일 로그인 괄호 뺌 · 결제 문구 플랫폼별 스토어만 · 앱 이름 Talkverse · 원고 작업 기록 칸(review·draft) 제거(서버 rev 11, script_publish 가 남으면 거부) · 단어표 비속어 6개 제거.
- 이용권(`~/talkverse/PAYWALL_SPEC.md`): 무료 = 커리큘럼·회화 1단계, 문법 2스텝, 언어감각 1급(서버 커리큘럼 JSON rev 2 의 free·freeSteps·freeSenseLevels). 잠긴 곳은 자물쇠 → `Entitlement.gate` → 결제 화면. 가격은 스토어 값만, 못 받으면 다시 시도+닫기. 저장 `de_entitlement_v1`·`all_entitlement_v1`. 시작 때 복원 조회는 안드로이드만(86656d7, iOS 는 단추).
- 로그인 버튼: 그대로(네 개 모두 동작, uk 확인).
- **단독 iOS(TestFlight) 빌드는 당분간 멈춤**(uk 2026-11-23, M6 디스크 빠듯 — 출시는 통합 앱 1.0.0+15 를 uk 가 묶음). 단독은 Android CI·Zealot 만.

## 2026-12-03 밤 — 메뉴 표 반영 끝, 뜻풀이 번역은 중지(토큰 부족)
사용자가 uk 창에서 「지금 에이전트만 마무리하고 추가 작업은 중지」. 다시 시작은 사용자가 말할 때.
- 화면 문구: uk 번역표(`~/talkverse/_shared/menu/`) 반영 끝 — `tools/i18n/apply_menu.py --write`, 마지막 커밋 458f883, MENU_DONE.tsv 기록. 서버에는 아직 안 올림.
- 뜻풀이(새로 뽑음 6,191문장, 묶음 c1…c12): en·ja 끝(커밋됨), zh-Hant·es 는 돌던 에이전트가 끝나면 커밋. 나머지 16개(th id ms fil my km lo hi uz kk mn pt fr it nl vi) 안 함.
- 이어 할 때: `python3 tools/i18n/extract_content.py`(묶음은 커밋 안 됨) → 언어마다 Sonnet 에이전트(동시 2개, `data/i18n/TRANSLATE_CONTENT_BRIEF.md`, `tools/i18n/num_content.py`) → check_content → pack_content → `tools/script_publish.py --publish` → 빌드·Zealot·TestFlight → TR_DONE.tsv.
- 번역 중 발견한 독일어 원고 오류(안 고침, 옛 편): r4_culture_b1 「Der Brezel, der nie wegging」(die Brezel), r5_culture_b1 「den Remote」 두 곳(die Fernbedienung)·「Der Mörder hat die Trennung nicht gemacht」, r4_love_b1 한국어 뜻에 영어 「somehow」.
- 12-11 문법 세션: 새 회화 170편 음성을 2060 VoxCPM2 로(후처리 2단계). 조연 10명 목소리 추가(voices.json cast), 진행기 vox 모드·TTS_EPS·PAUSE, pack.py TTS_POST·engine/post 기록. 작업 폴더 M6 ~/tts_work/de/run_1211(go.sh).
- 12-22 06:45 문법 세션(2060 VoxCPM2, 사용자 「모두 진행해」 12-21): 옛 초안 4편(r1_survival_s1·r2_love_b1·r3_life_b1·r4_work_b1, 서버 원고 rev 26 판) 음성 — qa.py 숫자 읽기(numread.py), run_all 은 TTS_EPS 편만 계획 — 4/4편 서버에 올림(후처리 2단계), 마지막 QA 나쁨 0조각(가장 나은 판 씀). 작업 폴더 ~/tts_work/de/run_1221
