#!/usr/bin/env python3
"""「독일어 절벽구간과 진행률」 페이지를 만든다 — 베트남어 페이지(vi tools/review/progress_vi.py)와 같은 차례·표·그래프.
  ~/.venvs/de/bin/python tools/freq/progress_de.py            → data/freq/artifact/index.html (아티팩트로 올린다)
차례: ① 레벨의 뜻과 회화 목표 ② 레벨별 낱말 목표 ③ 구간 표·구간별 특징·고를 안·끊는 법 ④ 그래프 3개(3,000 낱말까지) ⑤ 낱말 목록.
구간이 사용자 확정 전이라 ①② 는 임시 안(상위 5,000 원형 분모 · 베트남어 확정 방식)으로 채우고 「확정 전」이라고 적는다. 확정되면 DENOM·CONFIRMED 만 고친다.
옛 회화 분류 기준(vi 와 같음): 낱말의 90% 이상을 알고 그 레벨 밖 낱말이 4종류 이하이면서, 그 레벨 구간의 낱말을 L2 는 3종류, L3 는 4종류 이상 쓰는 편만 L1~L3 에 남기고 나머지는 L4."""
import collections, csv, datetime, glob, html, json, re, sys
from pathlib import Path
import spacy
ROOT = Path(__file__).resolve().parent.parent.parent
sys.path.insert(0, str(ROOT / 'tools'))
from rd_de import rd
e = html.escape
DENOM, CONFIRMED = 5000, True   # 2026-12-02 사용자 「2,644 다음은 학습범위 제외라고 하자」 — 5,000 분모·베트남어 방식 확정
# L4 끝 다시 산정(12-02 밤 사용자 uk 창 「L3 뒤 1,200개는 베트남어만 쓰는 방식」): L0A~L3 끝은 그대로, L4 끝만 사용자가 de 창에서 다시 고른다.
L4_RECALC = False     # 2026-12-02 사용자 de 창 「추천은 안 1의 2,504」 — L1 뒤 나머지의 80% 자리(it·es·pt 방식의 L4 끝)
L4_END = 2504
LV = ['L0', 'L1', 'L2', 'L3', 'L4']; SEG = ['L0A', 'L0B', 'L1', 'L2', 'L3', 'L4']
col = {'L0': 'c0', 'L0A': 'c0', 'L0B': 'c1', 'L1': 'c2', 'L2': 'c3', 'L3': 'c5', 'L4': 'c6', '밖': 'c4'}
GOAL = {'L0': ('화자들이 가장 많이 쓰는 문장', '자주 쓰는 문장', None), 'L1': ('챗으로 갈 수 있는 교두보', '짧은 채팅(8줄)', 40), 'L2': ('친구를 만들 수 있는 교두보', '연애 위주의 긴 채팅·대화(8~12줄)', 30),
        'L3': ('일상 회화 가능', '장면 회화(12~16줄)', 40), 'L4': ('원하는 분야의 이야기 가능', '다섯 주제로 나눔', None)}   # 2026-12-02 사용자 확정(전 언어). 편 수는 기준일 뿐
PCT = 95
n = lambda x: f'{x:,}'

# ── 빈도표와 구간 ─────────────────────────────────────────────────────────────
ALL = list(csv.DictReader(open(ROOT / 'data/freq/de_lemma_freq_top20000.csv', encoding='utf-8')))
A = json.load(open(ROOT / 'data/freq/cliff_analysis_de.json', encoding='utf-8'))
R = ALL[:DENOM]; F = [int(r['freq']) for r in R]; TOT = sum(F)
V = [dict(o) for o in A['variants'][f'vi_top{DENOM}']]; ENDS = [o['to'] for o in V]          # L0A·L0B·L1·L2·L3·L4 끝
if L4_END:
    F0 = [int(r['freq']) for r in ALL[:DENOM]]; T0 = sum(F0); V[5].update(to=L4_END, words=L4_END - V[4]['to'], share=round(sum(F0[V[4]['to']:L4_END]) / T0 * 100, 2), cum=round(sum(F0[:L4_END]) / T0 * 100, 2))
    V[5]['per100'] = round(V[5]['share'] / V[5]['words'] * 100, 2); ENDS[5] = L4_END
END = ENDS[-1]
seg_of = lambda rank: next((s for s, t in zip(SEG, ENDS) if rank <= t), '밖')
lv_of = lambda rank: {'L0A': 'L0', 'L0B': 'L0'}.get(seg_of(rank), seg_of(rank))
app = {}
for r in csv.DictReader(open(ROOT / 'assets/data/freq/lang_de_top.csv', encoding='utf-8')): app.setdefault(r['word'].lower(), (r['reading'], r['ko']))

# 가르치지 않을 낱말(지우지 않고 이유를 적는다)
CUE = {'Musik', 'Stimmengewirr', 'melancholisch', 'spannungsvolle', 'bedrohlich', 'düstere', 'geheimnisvoll', 'rhythmisch', 'Seufze', 'Ratter'}
TWO = set('ab an am da du er es im in ja je ob so um wo zu na eh ok oh ah Ei Öl Uhr'.split())
EN = set('the you to is and of it that what for this are not have my me your be with do we on know no he all can but just get yes okay she his her out up about there one got right now go how if want well see think come why who or at from when as by had would been were did time back us good going them him then could more some our make take way into only over really tell need mean say let look too happy love baby'.split()) \
    - set('so was an will hat not die war bin in gut man also all her see he mean baby okay'.split())
rank = {}; pos = {}
for i, r in enumerate(R, 1): rank.setdefault(r['word'], i); pos[r['word']] = r['pos']
verbs = {w for w, p in pos.items() if p in ('VERB', 'AUX')}


def why(w, i):
    if w in CUE: return '음향 자막'
    if w == 'hab' or w in ('habn', 'mussn', 'hättn', 'is', 'warn', 'net', 'ne', 'nee'): return '줄인 말·활용형'
    if len(w) <= 2 and w not in TWO: return '감탄음·조각'
    if w.islower() and w in EN: return '외국어'
    if w.islower() and pos[w] not in ('NOUN',):
        for suf, add in (('st', 'en'), ('sen', 'en')):   # 2인칭 활용형(glaubst)·잘못 만든 원형(trinksen)만 — -t·-e 는 형용사를 잘못 잡아서 뺐다
            if w.endswith(suf) and len(w) > len(suf) + 2:
                c = w[:-len(suf)] + add
                if c in verbs and rank[c] < i and w not in verbs: return '활용형'
    return ''


EX = {w: why(w, i) for w, i in rank.items() if i <= END}
learn = {l: [w for w, i in rank.items() if i <= END and lv_of(i) == l and not EX[w]] for l in LV}
total = {l: sum(1 for w, i in rank.items() if i <= END and lv_of(i) == l) for l in LV}

# ── 회화·L0 문장을 낱말(원형)로 ───────────────────────────────────────────────
nlp = spacy.load('de_core_news_sm', exclude=['parser', 'ner'])
low = {}
for w, i in rank.items(): low.setdefault(w.lower(), w)
LET = re.compile(r'[A-Za-zÄÖÜäöüß]')


def toks(text, names=()):
    out = []
    for t in nlp(re.sub(r'\{\w+\}', '', text)):
        if not LET.search(t.text) or t.text.lower() in names: continue
        lem = t.lemma_ if t.pos_ in ('NOUN', 'PROPN') else t.lemma_.lower()
        c = [x for x in (lem, low.get(lem.lower()), t.text, low.get(t.text.lower())) if x in rank]
        out.append(min(c, key=rank.get) if c else None)
    return out


EP = []
for f in sorted(glob.glob(str(ROOT / 'assets/data/dialogues/R*/*/*.json'))):
    d = json.load(open(f, encoding='utf-8'))
    names = {x.lower() for s in d['speakers'].values() for x in re.findall(r'[A-Za-zÄÖÜäöüß]+', s)} - {'frau', 'herr'}
    T = [w for t in d['turns'] for w in toks(t['es'], names)]
    EP.append({'id': d['id'], 'region': d['region'], 'island': d.get('island', ''), 'toks': T})


def classify(T):
    """쓸 만한 옛 회화만 L1~L3 에 남긴다(문서 머리의 기준). 아니면 L4."""
    for k, l in enumerate(('L1', 'L2', 'L3'), 2):
        e_ = ENDS[k]; known = sum(1 for w in T if w and rank[w] <= e_)
        out = {w for w in T if w and rank[w] > e_}; unk = sum(1 for w in T if w is None)
        inl = {w for w in T if w and ENDS[k - 1] < rank[w] <= e_}
        if T and known / len(T) >= .9 and len(out) + unk <= 4 and len(inl) >= {'L1': 0, 'L2': 3, 'L3': 4}[l]: return l
    return 'L4'


for x in EP: x['cliff'] = classify(x['toks'])
cnt = collections.Counter(x['cliff'] for x in EP)
# 새 회화(레벨에 맞춰 새로 쓴 편) — 저장본(final)이 있으면 그것, 없으면 밑글(json). 레벨은 쓴 그대로.
NEW = []
for f in sorted(glob.glob(str(ROOT / 'data/drafts/dialogue/json/*.json'))):
    g = Path(f.replace('/json/', '/final/')); d = json.load(open(g if g.exists() else f, encoding='utf-8'))
    names = {x.lower() for s_ in d['speakers'].values() for x in re.findall(r'[A-Za-zÄÖÜäöüß]+', s_)} - {'frau', 'herr'}
    NEW.append({'id': d['id'], 'cliff': d['level'], 'final': g.exists(), 'toks': [w for t in d['turns'] for w in toks(t['es'], names)]})
ncnt = collections.Counter(x['cliff'] for x in NEW); nfin = collections.Counter(x['cliff'] for x in NEW if x['final'])
S = json.load(open(ROOT / 'assets/data/sentences/de_l0_sentences.json', encoding='utf-8'))
l0n = sum(len(s['sentences']) for s in S['sets'])
l0seen = {w for s in S['sets'] for x in s['sentences'] for w in toks(x['de']) if w}
seen = {l: {w for x in EP + NEW if x['cliff'] == l for w in x['toks'] if w} for l in LV}
allseen = l0seen.union(*seen.values()); cum = set(l0seen); WS = {}
for l in LV:
    cum |= seen[l]; L = learn[l]
    WS[l] = dict(total=total[l], learn=len(L), ex=total[l] - len(L), upto=sum(w in cum for w in L), any=sum(w in allseen for w in L))
# 새 회화에 넣을 낱말(레벨마다 아직 못 만난 학습 낱말, 순위순) — tools/dialogue_prompts.py 가 읽는다
_c = set(l0seen); TODO = {}
for l in LV:
    _c |= {w for x in EP if x['cliff'] == l for w in x['toks'] if w}
    if l in ('L1', 'L2', 'L3'): TODO[l] = [{'w': w, 'rank': rank[w], 'ko': app.get(w.lower(), ('', ''))[1]} for w in learn[l] if w not in _c]
json.dump(TODO, open(ROOT / 'data/freq/words_todo_de.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=0)
alltok = [w for x in EP for w in x['toks']]
known_cum = [sum(1 for w in alltok if w and rank[w] <= t) / len(alltok) * 100 for t in ENDS]

# ── ① 레벨의 뜻과 회화 목표 ───────────────────────────────────────────────────
meter = lambda a, b, c: f'<div class="mt"><span class="{c}" style="width:{min(100, a / b * 100 if b else 0):.0f}%"></span></div><span class="mv">{a}/{b} · {(a / b * 100 if b else 0):.0f}%</span>'


def drow(l):
    g = GOAL[l]
    if l == 'L0': return f'<tr><th><span class="dot {col[l]}"></span>L0</th><td class="tx">{g[0]}</td><td class="tx">{g[1]}</td><td>문장 {l0n}개</td><td class="m">—</td><td class="tx">기기 음성으로 읽음</td></tr>'
    goal = meter(ncnt[l], g[2], col[l]) if g[2] else '—'
    return f'<tr><th><span class="dot {col[l]}"></span>{l}</th><td class="tx">{g[0]}</td><td class="tx">{g[1]}</td><td>{cnt[l] + ncnt[l]}편<span class="sub">옛 {cnt[l]} · 새 {ncnt[l]}(젬마 확정 {nfin[l]})</span></td><td class="m">{goal}</td><td class="tx">기기 음성으로 읽음</td></tr>'


def plan(l):
    if l == 'L0': return f'문장 {l0n}개'
    g = GOAL[l][2]
    return f'{cnt[l] + g}편<span class="sub">옛 {cnt[l]} + 새 {g}</span>' if g else f'{cnt[l]}편<span class="sub">그대로</span>'


def wrow(l):
    w = WS[l]; c = col[l]; now = f'문장 {l0n}개' if l == 'L0' else f'{cnt[l] + ncnt[l]}편'
    if l == 'L4':
        return f'<tr><th><span class="dot {c}"></span>L4</th><td>{now}</td><td>{plan(l)}</td><td>{n(w["learn"])}</td><td>{w["ex"]}</td><td>—</td><td class="m"><span class="mv">{w["upto"]}개 · 목표 없음</span></td><td>—</td><td class="m">{meter(w["any"], w["learn"], c)}</td></tr>'
    goal = round(w['learn'] * PCT / 100)
    return (f'<tr><th><span class="dot {c}"></span>{l}</th><td>{now}</td><td>{plan(l)}</td><td>{n(w["learn"])}</td><td>{w["ex"]}</td><td>{n(goal)}</td>'
            f'<td class="m">{meter(w["upto"], goal, c)}</td><td>{max(0, goal - w["upto"])}</td><td class="m">{meter(w["any"], w["learn"], c)}</td></tr>')


state = '사용자 확정' if CONFIRMED else '확정 전 — 임시 안'
rng = f'L0 1~{ENDS[1]}위 · L1 ~{n(ENDS[2])} · L2 ~{n(ENDS[3])} · L3 ~{n(ENDS[4])} · L4 ~{n(ENDS[5])}위'
now = datetime.datetime.now().strftime('%Y년 %-m월 %-d일 %H:%M')
out = ['<!DOCTYPE html><html lang="ko"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">', open(ROOT / 'tools/freq/progress_head.html', encoding='utf-8').read(), '</head><body><main>']
out.append(f'<header><h1>독일어 절벽구간과 진행률</h1><p class="mut">{now} 기준입니다. ' + (f'확정한 절벽구간 다섯 단계({rng}, 원형 단위)로 회화와 낱말이 어디까지 됐는지 정리했고, 아래쪽에 구간을 끊은 방법과 그래프, 낱말 목록을 붙였습니다. ' + (f'<b>L4 끝은 다시 산정 중입니다</b>(아래 「L4 끝 후보」) — 표의 L4는 옛 값 {n(END)}위로 둔 것입니다. ' if L4_RECALC else f'{n(END)}위 다음은 학습범위에서 제외합니다. ') + f'회화는 {len(EP)}편입니다.' if CONFIRMED else f'절벽구간은 아직 {state}입니다. 위쪽 두 표는 상위 {n(DENOM)} 원형을 분모로, 베트남어에서 확정한 끊는 법으로 낸 다섯 단계({rng}, 원형 단위)로 채웠습니다. 다른 안은 아래 「고를 안」 표에 있습니다. 회화는 {len(EP)}편입니다.') + '</p></header>')
if L4_RECALC:
    T_ALL = A['total_tokens']; FA = [int(r['freq']) for r in ALL]; c5 = lambda e: sum(F[:e]) / TOT * 100; ca = lambda e: sum(FA[:e]) / T_ALL * 100
    CAND = [(1879, 'L1 뒤 나머지의 70% 자리(이탈리아어·스페인어·포르투갈어 방식의 L3 끝)'), (2504, 'L1 뒤 나머지의 80% 자리(이탈리아어·스페인어·포르투갈어 방식의 L4 끝)'),
            (2562, '자막 낱말 전체의 90%를 덮는 자리'), (2644, 'L3 끝 + 1,200개(베트남어만 쓰는 방식 — 거둠)')]
    crow = ''.join(f'<tr><th>{n(e)}위</th><td class="tx">{why}</td><td>{n(e - ENDS[4])}</td><td>{c5(e):.1f}%</td><td>{ca(e):.1f}%</td><td>{n(F[e - 1])}</td></tr>' for e, why in CAND)
    out.append('<section><h2>L4 끝 후보 — 다시 고를 것</h2><p class="mut">L0A~L3 끝(53 · 70 · 399 · 720 · 1,444위)은 확정한 그대로입니다. L4 끝만 다시 고릅니다.</p><div class="tw" style="margin-top:10px"><table><thead><tr><th>L4 끝</th><th style="text-align:left">근거</th><th>L4 낱말 수</th><th>상위 5,000 중 누적</th><th>자막 낱말 전체 중 누적</th><th>그 순위의 횟수</th></tr></thead><tbody>' + crow + '</tbody></table></div>'
               '<p class="mut" style="margin-top:8px">낱말 100개를 더할 때 늘어나는 몫이 0.1%p 아래로 떨어지는 자리는 4,384위라, 변곡점으로 끊으면 L4가 3,000개 가까이 됩니다.</p>'
               '<h2 style="margin-top:22px">전 구간을 이탈리아어 방식으로 다시 낸 안</h2><p class="mut">러시아어가 12-02 밤 고른 방식입니다. 사람 이름 · 사전 밖 말 · 감탄음 · 활용형을 뺀 원형 상위 N개를 모집단으로, L0A · L0B는 55 · 60%, L1은 L0 뒤 나머지의 55%, L2 · L3 · L4는 L1 뒤 나머지의 60 · 70 · 80%에서 끊습니다. 순위는 이 페이지 낱말 목록의 순위(뺀 말 포함)로 바꿔 적었습니다.</p>'
               '<div class="tw" style="margin-top:10px"><table><thead><tr><th>안</th><th>L0A 끝</th><th>L0B 끝</th><th>L1 끝</th><th>L2 끝</th><th>L3 끝</th><th>L4 끝</th></tr></thead><tbody>'
               '<tr><th>지금 확정(L4만 다시)</th><td>53</td><td>70</td><td>399</td><td>720</td><td>1,444</td><td>?</td></tr>'
               '<tr><th>이탈리아어 방식 · 모집단 2,500</th><td>46</td><td>61</td><td>300</td><td>940</td><td>1,178</td><td>1,498</td></tr>'
               '<tr><th>이탈리아어 방식 · 모집단 3,000</th><td>47</td><td>63</td><td>323</td><td>1,063</td><td>1,344</td><td>1,731</td></tr>'
               '</tbody></table></div></section>')
if not CONFIRMED:
    out.append('<p class="note"><b>확정 전입니다.</b> 구간이 정해지면 위쪽 두 표의 편 수와 낱말 수가 그 구간으로 다시 계산됩니다. 앱의 구간·단원은 바꾸지 않았습니다.</p>')
out.append('<section><h2>레벨의 뜻과 회화 목표</h2><div class="tw"><table><thead><tr><th>레벨</th><th style="text-align:left">뜻</th><th style="text-align:left">형식</th><th>지금 있는 것</th><th style="text-align:left">새로 쓰는 회화 / 목표</th><th style="text-align:left">음성</th></tr></thead><tbody>'
           + ''.join(drow(l) for l in LV) + '</tbody></table></div>'
           f'<p class="mut" style="margin-top:10px">옛 회화 {len(EP)}편은 장면(여행·생활·연애 등)을 먼저 정하고 쓴 것이라 대부분 L4에 두었습니다. 그중 쓸 만한 편만 L1~L3에 남겼습니다. 낱말의 90% 이상을 알고 그 레벨 밖 낱말이 4종류 이하이면서, 그 레벨 구간의 낱말을 L2는 3종류 이상, L3는 4종류 이상 쓰는 편입니다. L1~L3의 나머지는 절벽구간 낱말에 맞춰 새로 씁니다. 「새로 쓰는 회화 / 목표」는 절벽구간 낱말에 맞춰 새로 쓴 편 수와 목표 편 수입니다. 목표 편 수(L1 40 · L2 30 · L3 40)는 기준일 뿐이라 조금 적거나 많아도 됩니다. 새 회화는 아직 쓰기 전입니다. L4를 다섯 주제로 나누는 일도 구간이 확정된 뒤에 합니다.</p></section>')
out.append('<section><h2>레벨별 낱말 목표</h2><div class="tw"><table><thead><tr><th>레벨</th><th>회화 편 수(지금)</th><th>회화 편 수(예정)</th><th>학습 낱말</th><th>제외</th><th>목표(95%)</th><th style="text-align:left">그 레벨까지 배우면서 만나는 낱말 / 목표</th><th>더 넣을 낱말</th><th style="text-align:left">전체 회화 어디에든 나오는 낱말</th></tr></thead><tbody>'
           + ''.join(wrow(l) for l in LV) + '</tbody></table></div>'
           f'<p class="mut" style="margin-top:10px">「그 레벨까지 배우면서 만나는 낱말」은 이런 뜻입니다. 예를 들어 L1 줄은, L0 문장과 L1 회화를 모두 공부한 사람이 L1 낱말 {n(WS["L1"]["learn"])}개 가운데 실제로 한 번이라도 본 낱말 수입니다. 목표는 학습 낱말의 95%입니다. 「더 넣을 낱말」이 목표까지 남은 수이고, 새 회화로 채웁니다. L4는 주제별로 골라 배우는 단계라 낱말 목표를 두지 않습니다. 오른쪽 칸은 레벨과 상관없이 앱의 어느 회화나 L0 문장에든 나오는 낱말 수입니다. 뜻풀이는 지금 앱 단어표에 있는 1,500개 남짓에만 붙어 있습니다.</p></section>')

# ── 새 회화 리뷰 진행(12-02 저녁 전 언어, 사용자 「진행률 아티팩트에 리뷰진행률도 올려 아티팩트 링크도 달아주고」) ──
# REVIEW_PAGES 에 리뷰 아티팩트 주소를 넣으면 링크가 붙는다. 새 회화 원고는 data/drafts/new/<레벨>/*.json, 리뷰 판정은 리뷰 페이지 db 에서 셈.
REVIEW_PAGES = []   # [(이름, 주소)]
newd = {l: len(glob.glob(str(ROOT / f'data/drafts/new/{l}/*.json'))) for l in ('L1', 'L2', 'L3')}
reviewed = {l: 0 for l in newd}; inapp = {l: 0 for l in newd}
rrows = ''.join(f'<tr><th><span class="dot {col[l]}"></span>{l}</th><td class="m">{meter(newd[l], GOAL[l][2], col[l])}</td><td>{reviewed[l]}</td><td>{inapp[l]}</td></tr>' for l in newd)
rrows = f'<tr><th><span class="dot c0"></span>L0</th><td>문장 {l0n}개</td><td class="tx">리뷰 없이 게시(사용자 12-02)</td><td>{l0n}</td></tr>' + rrows
links = ' · '.join(f'<a href="{e(u)}">{e(t)}</a>' for t, u in REVIEW_PAGES) if REVIEW_PAGES else f'리뷰 페이지 없음 — 초안 {sum(newd.values())}편'
out.append('<section><h2>새 회화 리뷰 진행</h2><div class="tw"><table><thead><tr><th>레벨</th><th style="text-align:left">쓴 편 수 / 목표</th><th>사용자 리뷰를 마친 편</th><th>앱에 넣은 편</th></tr></thead><tbody>'
           + rrows + f'</tbody></table></div><p style="margin-top:10px">리뷰 페이지: {links}</p>'
           '<p class="mut" style="margin-top:6px">L1~L3 새 회화는 절벽구간이 확정된 뒤 씁니다. 언어 세션의 Grok은 지금 멈춰 있어서, 쓰기 시작하면 Claude 초안을 먼저 리뷰 페이지에 올리고 편마다 판정·메모를 받습니다. L0 「자주 쓰는 문장」은 사용자 지시로 리뷰 없이 바로 앱에 넣었습니다.</p></section>')

# ── ③ 구간 표 · 특징 · 고를 안 ────────────────────────────────────────────────
out.append('<h1 style="margin-top:14px">절벽구간</h1><section><h2>구간 — L0 · L1 · L2 · L3 · L4</h2>')
bars = '<div class="bars" style="margin-top:6px"><span class="lab">낱말 수</span><div class="bar">' + ''.join(f'<span class="{col[o["level"]]}" style="flex:{o["words"]}" title="{o["level"]}"></span>' for o in V) + '</div><span class="lab">덮는 몫</span><div class="bar">' \
    + ''.join(f'<span class="{col[o["level"]]}" style="flex:{o["share"]:.1f}" title="{o["level"]}"><b>{o["level"]}</b></span>' for o in V) + f'<span class="rest" style="flex:{100 - V[-1]["cum"]:.1f}"></span></div></div>'
rows = ''.join(f'<tr><th><span class="dot {col[o["level"]]}"></span>{o["level"]}</th><td>{n(o["from"])}~{n(o["to"])}위</td><td>{n(o["words"])}</td><td>{o["share"]:.1f}%p</td><td>{o["cum"]:.1f}%</td><td>{o["per100"]:.1f}</td><td class="grp">{k:.1f}%</td></tr>' for o, k in zip(V, known_cum))
out.append(bars + f'<div class="tw" style="margin-top:14px"><table><thead><tr><th>구간</th><th>빈도 순위</th><th>낱말 수</th><th>덮는 몫</th><th>전체 누적</th><th>낱말 100개당 %p</th><th class="grp">지금 회화 {len(EP)}편에서 아는 낱말(누적)</th></tr></thead><tbody>{rows}</tbody></table></div>')
fr = lambda s: (int(R[V[SEG.index(s)]['from'] - 1]['freq']), int(R[V[SEG.index(s)]['to'] - 1]['freq']))
man = lambda x: f'{x / 10000:,.0f}만' if x >= 10000 else n(x)
share = lambda s, p: round(sum(1 for r in R[V[SEG.index(s)]['from'] - 1:V[SEG.index(s)]['to']] if r['pos'] in p) / V[SEG.index(s)]['words'] * 100)
FEAT = [('L0A', '말의 뼈대', '관사·대명사·전치사와 sein·haben·können 같은 조동사, 부정·대답. 거의 다 한두 음절이고 명사는 손에 꼽습니다.', 'der · sein · ich · nicht · und · was · können · jetzt · doch · kein'),
        ('L0B', '뼈대 마무리', '3격·소유 대명사와 묻는 말, wissen·sollen·geben·sehen. 여기까지가 「자주 쓰는 문장」으로 배우는 범위입니다.', 'dir · nein · bei · wissen · sollen · dein · man · wer · oder · als'),
        ('L1', '기본 동사·형용사', '몸으로 하는 동작과 생각, 가족·시간·수, 기분을 말하는 낱말. 분리동사(anrufen)가 나오기 시작합니다.', 'denken · finden · kennen · Mutter · fahren · verstehen · gestern · Frage · Bruder · anrufen'),
        ('L2', '생활 낱말', '약속·돈·일터·몸, 사람 사이의 일을 말하는 낱말. ver-·er- 같은 접두사 동사가 늘어납니다.', 'verkaufen · versprechen · erklären · entscheiden · Büro · zahlen · Termin · Oma · Laden · kaputt'),
        ('L3', '장면 낱말', '결혼·음식·감정·사건처럼 장면마다 다른 낱말과 추상 명사(-heit·-ung). 한 편에 한두 번만 나옵니다.', 'Hochzeit · beweisen · schwanger · Garten · Sicherheit · planen · Hoffnung · Verbindung · Freiheit'),
        ('L4', '분야 낱말', '일·학교·취미·집안일 같은 분야에 들어가야 쓰는 낱말. 절반 가까이가 명사이고 합성어가 많습니다.', 'Projekt · Sprache · Werkstatt · Ausbildung · Unterschrift · Kühlschrank · Gutachten · Wäsche')]
frows = ''.join(f'<tr><th><span class="dot {col[s]}"></span>{s}</th><td class="tx"><b>{t}</b></td><td class="tx">{d} 명사 {share(s, ("NOUN",))}% · 동사 {share(s, ("VERB", "AUX"))}%. 낱말 하나가 {man(fr(s)[0])}~{man(fr(s)[1])}번 나옵니다.</td><td class="tx" lang="de">{x}</td></tr>' for s, t, d, x in FEAT)
out.append(f'<h2 style="margin-top:22px">구간별 특징</h2><div class="tw"><table><thead><tr><th>구간</th><th style="text-align:left">성격</th><th style="text-align:left">어떤 낱말인가</th><th style="text-align:left">보기</th></tr></thead><tbody>{frows}</tbody></table></div>')
out.append(f'<p class="mut" style="margin-top:10px">L0는 L0A와 L0B 둘로 나뉩니다. 이 안에서 학습 범위는 1~{n(END)}위이고, 그 뒤는 학습범위 밖입니다. 횟수는 자막 낱말 1억 1,766만 개 가운데 나온 수입니다.</p>'
           '<p class="mut" style="margin-top:6px">끊는 법: L0A · L0B는 전체의 55 · 60%. L1은 L0를 뺀 나머지의 55%. L2 · L3는 L0 · L1을 뺀 나머지의 60%까지를 덮는 몫이 같게 둘로 나눈 것. L4는 L1 뒤 나머지의 80% 자리까지(2026-12-02 확정).</p>')
VN = {'top2000': '상위 2,000 원형', 'top3000': '상위 3,000 원형', 'top5000': '상위 5,000 원형', 'whole': '표 전체(219,450 원형)'}
orow = ''
for m, mn in (('vi_', '베트남어 확정 방식'), ('', '12-01 방식(60·70·80%)')):
    for k, kn in VN.items():
        pk = ' class="pick"' if (m == 'vi_' and k == f'top{DENOM}') else ''
        orow += f'<tr><th{pk}>{mn}</th><td class="tx"{pk and " style=\"background:color-mix(in srgb,var(--c2) 18%,transparent)\""}>{kn}</td>' + ''.join(f'<td{pk}>{n(o["to"])}</td>' for o in A['variants'][m + k]) + '</tr>'
out.append('<h2 style="margin-top:22px">' + ('다른 안과 견줌' if CONFIRMED else '고를 안') + '</h2><div class="tw"><table class="opt"><thead><tr><th>끊는 법</th><th style="text-align:left">분모</th>' + ''.join(f'<th>{s} 끝</th>' for s in SEG) + f'</tr></thead><tbody>{orow}</tbody></table></div>'
           '<p class="mut" style="margin-top:10px">끝 순위는 표를 어디까지 100%로 보느냐에 따라 달라집니다. 자료가 클수록 드문 낱말이 뒤에 길게 붙어 뒤 구간이 밀리기 때문입니다. 칠한 줄이 ' + ('확정한 안(2026-12-02)' if CONFIRMED else '이 페이지 위쪽 표에 쓴 임시 안') + '입니다. L0A · L0B · L1은 두 끊는 법이 같습니다.</p></section>')

# ── ④ 그래프 3개(가로축 3,000 낱말까지) ───────────────────────────────────────
XMAX = 3000; X0, X1, Y0, Y1 = 44, 706, 266.0, 16.0


def graph(label, start, parts, tail):
    """start = 건너뛰는 낱말 수. parts = [(구간 이름, 끝 순위)], tail = 그 뒤 이름."""
    base = sum(F[start:]); N = XMAX - start
    X = lambda r: X0 + (r - start) / N * (X1 - X0); Y = lambda p: Y0 - p / 100 * (Y0 - Y1)
    cumv = [0.0]; s = 0
    for i in range(start, XMAX):
        s += F[i]; cumv.append(s / base * 100)
    g = [f'<svg viewBox="0 0 720 300" role="img" aria-label="{e(label)}">']
    for p in (0, 20, 40, 60, 80, 100):
        g.append(f'<line x1="{X0}" x2="{X1}" y1="{Y(p):.1f}" y2="{Y(p):.1f}" class="g"/><text x="38" y="{Y(p) + 4:.1f}" class="ax" text-anchor="end">{p}%</text>')
    step = max(1, N // 700); prev = start; lasty = None
    for name, end_ in parts + [(tail, XMAX)]:
        pts = [f'{X(prev):.1f},{Y0}'] + [f'{X(r):.1f},{Y(cumv[r - start]):.1f}' for r in list(range(prev, end_, step)) + [end_]] + [f'{X(end_):.1f},{Y0}']
        g.append(f'<polygon points="{" ".join(pts)}" fill="var(--{col.get(name, "c4")})" opacity=".8"/>')
        if end_ < XMAX:
            y = Y(cumv[end_ - start]); ty = y - 4 if lasty is None or abs(y - lasty) > 12 or X(end_) - X(prev) > 60 else y - 16
            g.append(f'<line x1="{X(end_):.1f}" x2="{X(end_):.1f}" y1="{y:.1f}" y2="{Y0}" class="cut"/><text x="{min(X(end_) + 2, 650):.1f}" y="{ty:.1f}" class="ax" text-anchor="{"start" if X(end_) < 120 else "middle"}">{n(end_)}위 · {cumv[end_ - start]:.0f}%</text>')
            lasty = y
        prev = end_
    line = ' '.join(f'{X(r):.1f},{Y(cumv[r - start]):.1f}' for r in list(range(start, XMAX, step)) + [XMAX])
    g.append(f'<polyline points="{line}" fill="none" stroke="var(--fg)" stroke-width="1.6"/>')
    for r in [start + 1] + [x for x in (1000, 2000, 3000) if x > start + 200]:
        g.append(f'<text x="{X(r if r != start + 1 else start):.1f}" y="288" class="ax" text-anchor="middle">{n(r)}위</text>')
    leg = ''.join(f'<span><span class="dot {col.get(nm, "c4")}"></span>{nm}</span>' for nm, _ in parts) + f'<span><span class="dot c4"></span>{tail}</span>'
    return '<div class="fig">' + ''.join(g) + f'</svg><div class="leg">{leg}</div></div>'


c = lambda i: V[i]['cum']
out.append(f'<section><h2>그래프 1 — L0 포함, 전체 낱말로</h2>{graph("L0 포함", 0, [("L0A", ENDS[0]), ("L0B", ENDS[1])], "그 뒤")}<p class="mut" style="margin-top:8px">세로는 전체 대사에서 차지하는 누적 몫입니다. 낱말 {ENDS[1]}개가 {c(1):.0f}%를 덮습니다.</p></section>')
out.append(f'<section><h2>그래프 2 — L0 제외, {ENDS[1] + 1}위부터 남은 낱말로</h2>{graph("L0 제외", ENDS[1], [("L1", ENDS[2])], "그 뒤")}<p class="mut" style="margin-top:8px">L0가 덮는 {c(1):.0f}%를 빼고 남은 {100 - c(1):.0f}%를 100%로 놓았습니다. 그 55%에 닿는 {n(ENDS[2])}위가 L1의 끝입니다.</p></section>')
out.append(f'<section><h2>그래프 3 — L0 · L1 제외, {ENDS[2] + 1}위부터 남은 낱말로</h2>{graph("L0·L1 제외", ENDS[2], [("L2", ENDS[3]), ("L3", ENDS[4]), ("L4", ENDS[5])], "학습범위 밖")}<p class="mut" style="margin-top:8px">L0 · L1이 덮는 {c(2):.0f}%를 빼고 남은 {100 - c(2):.0f}%를 100%로 놓았습니다. 30%와 60%에서 끊어 L2 · L3가 되고, 80%에 닿는 {n(ENDS[5])}위까지가 L4입니다.</p></section>')

# ── ⑤ 낱말 목록 ───────────────────────────────────────────────────────────────
nex = sum(1 for w in EX if EX[w])
out.append(f'<section><h2>낱말 목록 — {n(END)}위가 기준</h2><p class="mut">학습 범위 안에서 가르치지 않을 낱말 {nex}개는 지우지 않고 「○○로 제외」라고 적었고, {n(END + 1)}위부터는 「학습범위 밖」으로 두었습니다. 제외 표시는 음향 자막에서 온 말, 줄인 말과 활용형, 외국어, 조각을 규칙으로 잡은 것이라 사람 이름과 일부 활용형은 아직 남아 있습니다. 뜻이 비어 있는 낱말은 아직 뜻풀이를 만들지 않은 것이고, 독음은 규칙으로 만든 것이라 외래어는 틀릴 수 있습니다.</p><div style="margin-top:14px">')


def tile(i, w):
    a = app.get(w.lower()); x = EX.get(w, '')
    if x: return f'<li class="x"><span class="rk">{i}</span><span class="vi" lang="de">{e(w)}</span><span class="ko">{x}{'으로' if (ord(x[-1]) - 0xAC00) % 28 not in (0, 8) else '로'} 제외</span></li>'
    return f'<li><span class="rk">{i}</span><span class="vi" lang="de">{e(w)}</span><span class="rd">{e(a[0] if a else rd(w))}</span><span class="ko">{e(a[1]) if a else ""}</span></li>'


for o in V:
    ws = [(i, R[i - 1]['word']) for i in range(o['from'], o['to'] + 1)]; ln = sum(1 for _, w in ws if not EX.get(w))
    exs = f' · 제외 {len(ws) - ln}개' if len(ws) != ln else ''
    out.append(f'<details class="lv"><summary><span class="dot {col[o["level"]]}"></span><b>{o["level"]}</b><span class="sm">{n(o["from"])}~{n(o["to"])}위 · 학습 {n(ln)}개{exs}</span></summary><ul class="tiles">' + ''.join(tile(i, w) for i, w in ws) + '</ul></details>')
rest = ALL[END:END + 400]
out.append(f'<details class="lv"><summary><span class="dot c4"></span><b>학습범위 밖</b><span class="sm">{n(END + 1)}위~ · 지우지 않고 둠(앞 400개만 보임)</span></summary><ul class="tiles">' + ''.join(f'<li class="x"><span class="rk">{END + 1 + k}</span><span class="vi" lang="de">{e(r["word"])}</span></li>' for k, r in enumerate(rest)) + '</ul></details>')
out.append('</div></section></main></body></html>')
dst = ROOT / 'data/freq/artifact/index.html'; dst.write_text('\n'.join(out), encoding='utf-8')
json.dump({'provisional': not CONFIRMED, 'denom': DENOM, 'ends': dict(zip(SEG, ENDS)), 'episodes': {x['id']: x['cliff'] for x in EP}, 'words': WS}, open(ROOT / 'data/freq/progress_de.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
print('옛 회화', dict(cnt), '| 낱말', {l: (WS[l]['learn'], WS[l]['ex'], WS[l]['upto'], WS[l]['any']) for l in LV}, '| 제외', nex, '| 아는 낱말 누적', [round(k, 1) for k in known_cum], '| 크기', dst.stat().st_size)
