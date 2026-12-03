#!/usr/bin/env python3
"""「독일어 절벽구간과 진행률」 페이지를 만든다 — 베트남어 페이지(vi tools/review/progress_vi.py)와 같은 차례·표·그래프.
  ~/.venvs/de/bin/python tools/freq/progress_de.py            → data/freq/artifact/index.html (아티팩트로 올린다)
차례: ① 레벨의 뜻과 회화 목표 ② 레벨별 낱말 목표 ③ 구간 표·구간별 특징·고를 안·끊는 법 ④ 그래프 3개(3,000 낱말까지) ⑤ 낱말 목록.
구간은 2026-12-02 확정(상위 5,000 원형 분모): L0 1~70 · L1 ~399 · L2 ~720 · L3 ~1,444 · L4 ~2,504. L0 는 한 구간이다(L0A·L0B 로 나누지 않는다 — 12-03).
가르치지 않을 낱말은 tools/freq/exclude_de.py 한 곳(앱 단어표 생성기와 같은 것)이라 학습·제외 수가 앱 단어표와 같다.
옛 회화 분류 기준(vi 와 같음): 낱말의 90% 이상을 알고 그 레벨 밖 낱말이 4종류 이하이면서, 그 레벨 구간의 낱말을 L2 는 3종류, L3 는 4종류 이상 쓰는 편만 L1~L3 에 남기고 나머지는 L4."""
import collections, csv, datetime, glob, html, json, re, sys
from pathlib import Path
import spacy
ROOT = Path(__file__).resolve().parent.parent.parent
sys.path.insert(0, str(ROOT / 'tools'))
from rd_de import rd
e = html.escape
DENOM, CONFIRMED = 5000, True   # 2026-12-02 사용자 「2,644 다음은 학습범위 제외라고 하자」 — 5,000 분모·베트남어 방식 확정
# L4 끝 = 2,504(2026-12-02 사용자 「추천은 안 1의 2,504」 — L1 뒤 나머지의 80% 자리)
L4_END = 2504
LV = ['L0', 'L1', 'L2', 'L3', 'L4']; SEG = LV
col = {'L0': 'c0', 'L1': 'c2', 'L2': 'c3', 'L3': 'c5', 'L4': 'c6', '밖': 'c4'}
GOAL = {'L0': ('화자들이 가장 많이 쓰는 문장', '자주 쓰는 문장', None), 'L1': ('챗으로 갈 수 있는 교두보', '짧은 채팅(8줄)', 40), 'L2': ('친구를 만들 수 있는 교두보', '연애 위주의 긴 채팅·대화(8~12줄)', 30),
        'L3': ('일상 회화 가능', '장면 회화(12~16줄)', 40), 'L4': ('원하는 분야의 이야기 가능', '다섯 주제로 나눔', None)}   # 2026-12-02 사용자 확정(전 언어). 편 수는 기준일 뿐
PCT = 95
n = lambda x: f'{x:,}'

# ── 빈도표와 구간 ─────────────────────────────────────────────────────────────
ALL = list(csv.DictReader(open(ROOT / 'data/freq/de_lemma_freq_top20000.csv', encoding='utf-8')))
A = json.load(open(ROOT / 'data/freq/cliff_analysis_de.json', encoding='utf-8'))
R = ALL[:DENOM]; F = [int(r['freq']) for r in R]; TOT = sum(F)
V = [dict(o) for o in A['variants'][f'vi_top{DENOM}']]; ENDS = [o['to'] for o in V]          # 분석 파일은 L0 를 둘로 나눠 적어 여섯 줄 — 아래에서 L0 한 줄로 합친다
if L4_END:
    F0 = [int(r['freq']) for r in ALL[:DENOM]]; T0 = sum(F0); V[5].update(to=L4_END, words=L4_END - V[4]['to'], share=round(sum(F0[V[4]['to']:L4_END]) / T0 * 100, 2), cum=round(sum(F0[:L4_END]) / T0 * 100, 2))
    V[5]['per100'] = round(V[5]['share'] / V[5]['words'] * 100, 2); ENDS[5] = L4_END
# L0 는 한 구간(1~70위) — 분석 파일의 앞 두 줄을 합친다
_a, _b = V[0], V[1]
V = [dict(_b, level='L0', **{'from': _a['from'], 'words': _a['words'] + _b['words'], 'share': round(_a['share'] + _b['share'], 2), 'per100': round((_a['share'] + _b['share']) / (_a['words'] + _b['words']) * 100, 2)})] + V[2:]
ENDS = [o['to'] for o in V]          # L0·L1·L2·L3·L4 끝
END = ENDS[-1]
seg_of = lambda rank: next((s for s, t in zip(SEG, ENDS) if rank <= t), '밖')
lv_of = seg_of
app = {}   # 순위 → (앱 단어표의 표제어, 독음, 뜻). 표제어는 학습자에게 보이는 꼴(빈도표의 잘못 잡힌 원형을 고친 것)
for r in csv.DictReader(open(ROOT / 'assets/data/freq/lang_de_top.csv', encoding='utf-8')):
    if r['level'] != 'X': app[int(r['rank'])] = (r['word'], r['reading'], r['ko'])

# 가르치지 않을 낱말(지우지 않고 이유를 적는다)
sys.path.insert(0, str(Path(__file__).resolve().parent))
from exclude_de import make_why   # 규칙 본문은 exclude_de.py(앱 단어표 생성기와 같이 씀)
rank = {}; pos = {}
for i, r in enumerate(R, 1): rank.setdefault(r['word'], i); pos[r['word']] = r['pos']
verbs = {w for w, p in pos.items() if p in ('VERB', 'AUX')}


why = make_why(R)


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
    for k, l in enumerate(('L1', 'L2', 'L3'), 1):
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
    if l in ('L1', 'L2', 'L3'): TODO[l] = [{'w': w, 'rank': rank[w], 'ko': app.get(rank[w], ('', '', ''))[2]} for w in learn[l] if w not in _c]
json.dump(TODO, open(ROOT / 'data/freq/words_todo_de.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=0)
alltok = [w for x in EP for w in x['toks']]
known_cum = [sum(1 for w in alltok if w and rank[w] <= t) / len(alltok) * 100 for t in ENDS]

# ── ① 레벨의 뜻과 회화 목표 ───────────────────────────────────────────────────
meter = lambda a, b, c: f'<div class="mt"><span class="{c}" style="width:{min(100, a / b * 100 if b else 0):.0f}%"></span></div><span class="mv">{a}/{b} · {(a / b * 100 if b else 0):.0f}%</span>'


def drow(l):
    g = GOAL[l]
    if l == 'L0': return f'<tr><th><span class="dot {col[l]}"></span>L0</th><td class="tx">{g[0]}</td><td class="tx">{g[1]}</td><td>문장 {l0n}개</td><td class="m">—</td><td class="tx">기기 음성으로 읽음</td></tr>'
    goal = meter(ncnt[l], g[2], col[l]) if g[2] else '—'
    return f'<tr><th><span class="dot {col[l]}"></span>{l}</th><td class="tx">{g[0]}</td><td class="tx">{g[1]}</td><td>{cnt[l] + ncnt[l]}편<span class="sub">옛 {cnt[l]} · 새 {ncnt[l]}(확정 {nfin[l]})</span></td><td class="m">{goal}</td><td class="tx">기기 음성으로 읽음</td></tr>'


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
rng = f'L0 1~{ENDS[0]}위 · L1 ~{n(ENDS[1])} · L2 ~{n(ENDS[2])} · L3 ~{n(ENDS[3])} · L4 ~{n(ENDS[4])}위'
now = datetime.datetime.now().strftime('%Y년 %-m월 %-d일 %H:%M')
out = ['<!DOCTYPE html><html lang="ko"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">', open(ROOT / 'tools/freq/progress_head.html', encoding='utf-8').read(), '</head><body><main>']
out.append(f'<header><h1>독일어 절벽구간과 진행률</h1><p class="mut">{now} 기준입니다. ' + (f'확정한 절벽구간 다섯 단계({rng}, 원형 단위)로 회화와 낱말이 어디까지 됐는지 정리했고, 아래쪽에 구간을 끊은 방법과 그래프, 낱말 목록을 붙였습니다. ' + f'{n(END)}위 다음은 학습범위에서 제외합니다. ' + f'회화는 {len(EP)}편입니다.' if CONFIRMED else f'절벽구간은 아직 {state}입니다. 위쪽 두 표는 상위 {n(DENOM)} 원형을 분모로, 베트남어에서 확정한 끊는 법으로 낸 다섯 단계({rng}, 원형 단위)로 채웠습니다. 다른 안은 아래 「고를 안」 표에 있습니다. 회화는 {len(EP)}편입니다.') + '</p></header>')
# 맨 위 두 줄(12-03 uk 전달 사용자 지시) — 빌드가 끝나면 BUILD 를 (번호, 설치 주소)로 바꾸고 다시 올린다.
BUILD = None
_nw = len(list((ROOT / 'data/drafts/dialogue/final').glob('l[123]_n*.json'))); _goal = sum(GOAL[l][2] for l in ('L1', 'L2', 'L3'))
out.append('<section><p style="font-size:17px;margin:0"><b>회화:</b> ' + (f'다 씀 {_nw}편' if _nw >= _goal else f'쓰는 중 {_nw}/{_goal}') + '</p>'
           '<p style="font-size:17px;margin:8px 0 0"><b>빌드:</b> ' + (f'{BUILD[0]} 끝 (<a href="{BUILD[1]}">{BUILD[1]}</a>)' if BUILD else '아직') + '</p></section>')
if not CONFIRMED:
    out.append('<p class="note"><b>확정 전입니다.</b> 구간이 정해지면 위쪽 두 표의 편 수와 낱말 수가 그 구간으로 다시 계산됩니다. 앱의 구간·단원은 바꾸지 않았습니다.</p>')
out.append('<section><h2>레벨의 뜻과 회화 목표</h2><div class="tw"><table><thead><tr><th>레벨</th><th style="text-align:left">뜻</th><th style="text-align:left">형식</th><th>지금 있는 것</th><th style="text-align:left">새로 쓰는 회화 / 목표</th><th style="text-align:left">음성</th></tr></thead><tbody>'
           + ''.join(drow(l) for l in LV) + '</tbody></table></div>'
           f'<p class="mut" style="margin-top:10px">옛 회화 {len(EP)}편은 장면(여행·생활·연애 등)을 먼저 정하고 쓴 것이라 대부분 L4에 두었습니다. 그중 쓸 만한 편만 L1~L3에 남겼습니다. 낱말의 90% 이상을 알고 그 레벨 밖 낱말이 4종류 이하이면서, 그 레벨 구간의 낱말을 L2는 3종류 이상, L3는 4종류 이상 쓰는 편입니다. L1~L3의 나머지는 절벽구간 낱말에 맞춰 새로 씁니다. 「새로 쓰는 회화 / 목표」는 절벽구간 낱말에 맞춰 새로 쓴 편 수와 목표 편 수입니다. 목표 편 수(L1 40 · L2 30 · L3 40)는 기준일 뿐이라 조금 적거나 많아도 됩니다. 새 회화 {sum(ncnt.values())}편은 모두 본문을 확정했습니다. 아직 앱에는 넣지 않았습니다. L4를 다섯 주제로 나누는 일은 남아 있습니다.</p></section>')
# 구간별로 가르치는 낱말이 회화·문장에 얼마나 나왔나(L0 문장 + 옛 회화 + 새 회화 어디에든)
_tl = sum(WS[l]['learn'] for l in LV); _ta = sum(WS[l]['any'] for l in LV)
cover = ('<h2 style="margin-top:22px">구간별 낱말이 회화·문장에 나온 정도</h2><div class="tw"><table><thead><tr><th>구간</th><th>낱말 수(가르치는 낱말)</th><th>회화·문장에 나온 수</th><th style="text-align:left">%</th></tr></thead><tbody>'
         + ''.join(f'<tr><th><span class="dot {col[l]}"></span>{l}</th><td>{n(WS[l]["learn"])}</td><td>{n(WS[l]["any"])}</td><td class="m">{meter(WS[l]["any"], WS[l]["learn"], col[l])}</td></tr>' for l in LV)
         + f'<tr><th>모두</th><td>{n(_tl)}</td><td>{n(_ta)}</td><td class="m">{meter(_ta, _tl, "c2")}</td></tr></tbody></table></div>'
         f'<p class="mut" style="margin-top:10px">L0 문장 {l0n}개, 옛 회화 {len(EP)}편, 새 회화 {len(NEW)}편(확정 {sum(nfin.values())}편) 가운데 어디에든 한 번이라도 나온 낱말을 셌습니다. 낱말 수는 제외 낱말을 뺀 수입니다.</p>')
out.append('<section><h2>레벨별 낱말 목표</h2><div class="tw"><table><thead><tr><th>레벨</th><th>회화 편 수(지금)</th><th>회화 편 수(예정)</th><th>학습 낱말</th><th>제외</th><th>목표(95%)</th><th style="text-align:left">그 레벨까지 배우면서 만나는 낱말 / 목표</th><th>더 넣을 낱말</th><th style="text-align:left">전체 회화 어디에든 나오는 낱말</th></tr></thead><tbody>'
           + ''.join(wrow(l) for l in LV) + '</tbody></table></div>'
           f'<p class="mut" style="margin-top:10px">「그 레벨까지 배우면서 만나는 낱말」은 이런 뜻입니다. 예를 들어 L1 줄은, L0 문장과 L1 회화를 모두 공부한 사람이 L1 낱말 {n(WS["L1"]["learn"])}개 가운데 실제로 한 번이라도 본 낱말 수입니다. 목표는 학습 낱말의 95%입니다. 「더 넣을 낱말」이 목표까지 남은 수이고, 새 회화로 채웁니다. L4는 주제별로 골라 배우는 단계라 낱말 목표를 두지 않습니다. 오른쪽 칸은 레벨과 상관없이 앱의 어느 회화나 L0 문장에든 나오는 낱말 수입니다. 학습 낱말과 제외 수는 앱 단어표와 같은 기준입니다.</p>'
           + cover + '</section>')

# ── 새 회화 검수 진행 · 앱 현황(12-03 uk 전달 「진행률 아티팩트 모두 업데이트」) ──
# 공개 페이지라 도구·자료 이름은 쓰지 않는다(「바꿔쓰기 모델」「검수 모델」).
DD = ROOT / 'data/drafts/dialogue'
def _cnt(sub, ext):
    return collections.Counter('L' + p.name[1] for p in (DD / sub).glob(f'l[123]_n*.{ext}'))
dbase, dpara, dfin = _cnt('json', 'json'), _cnt('para_raw', 'json'), _cnt('final', 'json')
rrows = f'<tr><th><span class="dot c0"></span>L0</th><td>문장 {l0n}개</td><td class="tx">검수 없이 게시(사용자 12-02)</td><td>{l0n}</td></tr>'
dcg = collections.Counter()
for p in (DD / 'final').glob('l[123]_n*.json'):
    dcg['L' + p.name[1]] += any(t.get('src') != 'base' for t in json.load(open(p, encoding='utf-8'))['turns'])
rrows += ''.join(f'<tr><th><span class="dot {col[l]}"></span>{l}</th><td class="m">{meter(dfin[l], GOAL[l][2], col[l])}</td><td>{dcg[l]}</td><td>0</td></tr>' for l in ('L1', 'L2', 'L3'))
out.append('<section><h2>새 회화 확정 진행</h2><div class="tw"><table><thead><tr><th>레벨</th><th style="text-align:left">밑글 확정 / 목표</th><th>그중 바꿔쓰기 모델을 거친 편</th><th>앱에 넣은 편</th></tr></thead><tbody>'
           + rrows + '</tbody></table></div>'
           f'<p class="mut" style="margin-top:10px">새 회화는 밑글을 쓰고 한 번 더 읽어 어색한 줄만 고친 뒤 그대로 본문으로 확정합니다(12월 3일부터 바꿔쓰기 모델은 쓰지 않음). {sum(dfin.values())}편을 모두 확정했고, 그중 {sum(dcg.values())}편은 그 전에 바꿔쓰기 모델을 거친 편입니다. 아직 앱에는 넣지 않았습니다.</p></section>')

def _art():
    """서버의 낱말 그림·장면 컷 목록에서 수를 센다. 못 받으면 지난번에 센 값을 쓴다."""
    import urllib.request
    cache = ROOT / 'data/freq/art_count_de.json'
    try:
        get = lambda u: json.load(urllib.request.urlopen(urllib.request.Request(u, headers={'User-Agent': 'curl/8'}), timeout=20))
        keys = {x['word'].lower() for x in get('https://auth.talkverse.uk/art/de/manifest')['items']}
        sc = get('https://auth.talkverse.uk/art/de/scene/manifest')['items']
        lv = {'R1': 'L0', 'R2': 'L0', 'R3': 'L1', 'R4': 'L2', 'R5': 'L3', 'R6': 'L4'}
        tot, has = collections.Counter(), collections.Counter()
        for r in csv.DictReader(open(ROOT / 'assets/data/freq/lang_de_top.csv', encoding='utf-8')):
            if r['ex'] or r['level'] not in lv:
                continue
            w = r['word'].lower(); w2 = w.split(' ', 1)[-1]
            tot[lv[r['level']]] += 1; has[lv[r['level']]] += (w in keys or w2 in keys)
        d = {'tot': dict(tot), 'has': dict(has), 'all': len(keys), 'scene_ep': len({x['episode'] for x in sc}), 'scene_cut': len(sc)}
        cache.write_text(json.dumps(d, ensure_ascii=False), encoding='utf-8')
        return d
    except Exception as ex:
        print('그림 목록을 못 받아 지난 값을 씀:', ex, file=sys.stderr)
        return json.loads(cache.read_text(encoding='utf-8'))
ART = _art()
_dl = {'R0': '왕초보', 'R1': 'L1', 'R2': 'L2', 'R3': 'L3', 'R4': 'L4', 'R5': '절벽 밖'}
_ep = collections.Counter(); _fr = collections.Counter(); _ln = 0
for p in glob.glob(str(ROOT / 'assets/data/dialogues/R*/*/*.json')):
    d = json.load(open(p, encoding='utf-8')); r = Path(p).parts[-3]
    _ep[r] += 1; _fr[r] += bool(d.get('free')); _ln += len(d.get('turns') or [])
_pg = collections.Counter(p['tier'] for p in json.load(open(ROOT / 'tool/usage_catalog.json', encoding='utf-8'))['pages'])
_ui = json.load(open(ROOT / 'data/i18n/ui_src.json', encoding='utf-8'))
_uin = len(_ui['s']) + len(_ui.get('t', {}))
_uil = len(glob.glob(str(ROOT / 'assets/data/i18n/*.json')))
_cn = sum(len(json.load(open(p, encoding='utf-8')).get('s', json.load(open(p, encoding='utf-8')))) for p in glob.glob(str(ROOT / 'data/i18n/content_tr/en/c*.json')))
_cl = len(glob.glob(str(ROOT / 'data/i18n/content_tr/*/')))
frow = ''.join(f'<tr><th>{_dl[r]}</th><td>{_ep[r]}</td><td class="m">{meter(_fr[r], _ep[r], "c2")}</td></tr>' for r in sorted(_ep))
frow += f'<tr><th>모두</th><td>{sum(_ep.values())}</td><td class="m">{meter(sum(_fr.values()), sum(_ep.values()), "c2")}</td></tr>'
prow = ''.join(f'<tr><th><span class="dot {col[l]}"></span>{l}</th><td>{n(ART["tot"][l])}</td><td class="m">{meter(ART["has"][l], ART["tot"][l], col[l])}</td><td>{n(ART["tot"][l] - ART["has"][l])}</td></tr>' for l in LV)
_pt, _ph = sum(ART['tot'].values()), sum(ART['has'].values())
prow += f'<tr><th>모두</th><td>{n(_pt)}</td><td class="m">{meter(_ph, _pt, "c2")}</td><td>{n(_pt - _ph)}</td></tr>'
T = lambda head, rows: f'<div class="tw"><table><thead><tr>{head}</tr></thead><tbody>{rows}</tbody></table></div>'
H = lambda t: f'<h2 style="margin-top:22px">{t}</h2>'
out.append('<h1 style="margin-top:14px">앱 현황</h1><section><h2>무료 범위와 화면 목록</h2>'
           + T('<th>회화 단계</th><th>앱에 든 편</th><th style="text-align:left">무료로 열리는 편</th>', frow)
           + f'<p class="mut" style="margin-top:10px">무료 범위는 L0 전부, L1 절반, L2~L4 다섯 편씩입니다. L0 「자주 쓰는 문장」 {l0n}개와 왕초보 회화는 모두 무료입니다. 절벽 밖 4편을 모두 무료로 둔 것은 임시 판단입니다. 사용 기록에 쓰는 화면 목록은 {sum(_pg.values())}개(무료 {_pg["free"]} · 유료 {_pg["pro"]})입니다.</p>'
           + H('화면 언어')
           + T('<th>무엇</th><th>원문 수</th><th style="text-align:left">번역을 마친 언어</th><th style="text-align:left">상태</th>',
               f'<tr><th>화면 문구</th><td>{n(_uin)}</td><td class="m">{meter(_uil, 20, "c2")}</td><td class="tx">서버에 올림</td></tr>'
               f'<tr><th>학습 자료 뜻풀이</th><td>{n(_cn)}</td><td class="m">{meter(_cl, 20, "c3")}</td><td class="tx">영어만 서버에 올림, 나머지 19개 언어는 대기</td></tr>')
           + '<p class="mut" style="margin-top:10px">한국어 말고 20개 언어 가운데 화면 언어를 고를 수 있습니다. 뜻풀이는 회화 번역·낱말 뜻·L0 문장·문법 설명·언어감각·글자와 발음입니다. 번역은 모두 기계 번역이고 원어민 검수 전입니다. 번역이 없는 곳은 한국어로 나옵니다.</p>'
           + H('음성')
           + T('<th>무엇</th><th>줄 수</th><th>녹음 있는 줄</th><th>기기 음성으로 읽는 줄</th><th>녹음 대기</th>',
               f'<tr><th>회화(앱에 든 {sum(_ep.values())}편)</th><td>{n(_ln)}</td><td>0</td><td>{n(_ln)}</td><td>0</td></tr>'
               f'<tr><th>L0 자주 쓰는 문장</th><td>{l0n}</td><td>0</td><td>{l0n}</td><td>0</td></tr>'
               f'<tr><th>낱말</th><td>{n(_pt)}</td><td>0</td><td>{n(_pt)}</td><td>0</td></tr>')
           + '<p class="mut" style="margin-top:10px">독일어는 녹음 파일을 만들지 않고 모두 기기 음성으로 읽기로 했습니다. 그래서 녹음 대기도 없습니다.</p>'
           + H('그림')
           + T('<th>구간</th><th>가르치는 낱말</th><th style="text-align:left">그림 있음</th><th>그림 없음</th>', prow)
           + f'<p class="mut" style="margin-top:10px">낱말 그림은 서버 목록 {n(ART["all"])}장을 낱말 이름으로 맞춰 셌습니다. 회화 장면 컷은 {sum(_ep.values())}편 가운데 {ART["scene_ep"]}편({ART["scene_cut"]}장)에 있습니다. L0 문장 그림은 아직 없습니다(사용자가 시작을 말할 때까지 그리지 않음). 낱말 그림 작업은 멈춰 있습니다.</p>'
           + H('마지막 빌드와 정할 것')
           + T('<th>무엇</th><th style="text-align:left">상태</th>',
               '<tr><th>안드로이드</th><td class="tx">빌드 31 (11월 23일)</td></tr>'
               '<tr><th>iOS</th><td class="tx">시험 배포 2611231205 (11월 23일)</td></tr>'
               '<tr><th>그 뒤 고쳤지만 빌드가 안 된 것</th><td class="tx">L0 자주 쓰는 문장 · L0~L4 구간과 새 낱말 목록 · 새 무료 범위와 편 잠금 · 화면 언어 고르기 · 문장 말하기 건너뛰기 · 학습자 기본 이름</td></tr>'
               '<tr><th>빌드를 미룬 까닭</th><td class="tx">개발 기계 디스크 여유가 30GB에 못 미침. 넘으면 안드로이드와 iOS를 함께 올림</td></tr>')
           + '<p style="margin-top:10px"><b>사용자가 정할 것</b></p><ul style="margin:6px 0 0 18px">'
             '<li>L3 낱말이 회화에 나온 정도가 목표(95%)에 많이 못 미칩니다. L3 보충 회화를 더 쓸지.</li>'
             '<li>L4 회화를 다섯 주제로 나누는 방법.</li>'
             '<li>문법 2~15단계 원고를 누가 쓸지.</li>'
             '<li>L0 문장 그림을 언제 시작할지.</li>'
             '<li>절벽 밖 회화 4편을 계속 무료로 둘지.</li></ul></section>')

# ── ③ 구간 표 · 특징 · 고를 안 ────────────────────────────────────────────────
out.append('<h1 style="margin-top:14px">절벽구간</h1><section><h2>구간 — L0 · L1 · L2 · L3 · L4</h2>')
bars = '<div class="bars" style="margin-top:6px"><span class="lab">낱말 수</span><div class="bar">' + ''.join(f'<span class="{col[o["level"]]}" style="flex:{o["words"]}" title="{o["level"]}"></span>' for o in V) + '</div><span class="lab">덮는 몫</span><div class="bar">' \
    + ''.join(f'<span class="{col[o["level"]]}" style="flex:{o["share"]:.1f}" title="{o["level"]}"><b>{o["level"]}</b></span>' for o in V) + f'<span class="rest" style="flex:{100 - V[-1]["cum"]:.1f}"></span></div></div>'
rows = ''.join(f'<tr><th><span class="dot {col[o["level"]]}"></span>{o["level"]}</th><td>{n(o["from"])}~{n(o["to"])}위</td><td>{n(o["words"])}</td><td>{o["share"]:.1f}%p</td><td>{o["cum"]:.1f}%</td><td>{o["per100"]:.1f}</td><td class="grp">{k:.1f}%</td></tr>' for o, k in zip(V, known_cum))
out.append(bars + f'<div class="tw" style="margin-top:14px"><table><thead><tr><th>구간</th><th>빈도 순위</th><th>낱말 수</th><th>덮는 몫</th><th>전체 누적</th><th>낱말 100개당 %p</th><th class="grp">지금 회화 {len(EP)}편에서 아는 낱말(누적)</th></tr></thead><tbody>{rows}</tbody></table></div>')
fr = lambda s: (int(R[V[SEG.index(s)]['from'] - 1]['freq']), int(R[V[SEG.index(s)]['to'] - 1]['freq']))
man = lambda x: f'{x / 10000:,.0f}만' if x >= 10000 else n(x)
share = lambda s, p: round(sum(1 for r in R[V[SEG.index(s)]['from'] - 1:V[SEG.index(s)]['to']] if r['pos'] in p) / V[SEG.index(s)]['words'] * 100)
FEAT = [('L0', '말의 뼈대', '관사·대명사·전치사와 sein·haben·können 같은 조동사, 부정·대답, 3격·소유 대명사와 묻는 말. 거의 다 한두 음절이고 명사는 손에 꼽습니다. 여기까지가 「자주 쓰는 문장」으로 배우는 범위입니다.', 'der · sein · ich · nicht · und · was · können · kein · dir · wissen · sollen · wer'),
        ('L1', '기본 동사·형용사', '몸으로 하는 동작과 생각, 가족·시간·수, 기분을 말하는 낱말. 분리동사(anrufen)가 나오기 시작합니다.', 'denken · finden · kennen · Mutter · fahren · verstehen · gestern · Frage · Bruder · anrufen'),
        ('L2', '생활 낱말', '약속·돈·일터·몸, 사람 사이의 일을 말하는 낱말. ver-·er- 같은 접두사 동사가 늘어납니다.', 'verkaufen · versprechen · erklären · entscheiden · Büro · zahlen · Termin · Oma · Laden · kaputt'),
        ('L3', '장면 낱말', '결혼·음식·감정·사건처럼 장면마다 다른 낱말과 추상 명사(-heit·-ung). 한 편에 한두 번만 나옵니다.', 'Hochzeit · beweisen · schwanger · Garten · Sicherheit · planen · Hoffnung · Verbindung · Freiheit'),
        ('L4', '분야 낱말', '일·학교·취미·집안일 같은 분야에 들어가야 쓰는 낱말. 절반 가까이가 명사이고 합성어가 많습니다.', 'Projekt · Sprache · Werkstatt · Ausbildung · Unterschrift · Kühlschrank · Gutachten · Wäsche')]
frows = ''.join(f'<tr><th><span class="dot {col[s]}"></span>{s}</th><td class="tx"><b>{t}</b></td><td class="tx">{d} 명사 {share(s, ("NOUN",))}% · 동사 {share(s, ("VERB", "AUX"))}%. 낱말 하나가 {man(fr(s)[0])}~{man(fr(s)[1])}번 나옵니다.</td><td class="tx" lang="de">{x}</td></tr>' for s, t, d, x in FEAT)
out.append(f'<h2 style="margin-top:22px">구간별 특징</h2><div class="tw"><table><thead><tr><th>구간</th><th style="text-align:left">성격</th><th style="text-align:left">어떤 낱말인가</th><th style="text-align:left">보기</th></tr></thead><tbody>{frows}</tbody></table></div>')
out.append(f'<p class="mut" style="margin-top:10px">학습 범위는 1~{n(END)}위이고, 그 뒤는 학습범위 밖입니다. 횟수는 자막 낱말 1억 1,766만 개 가운데 나온 수입니다.</p>'
           '<p class="mut" style="margin-top:6px">끊는 법: L0는 전체의 60%까지. L1은 L0를 뺀 나머지의 55%. L2 · L3는 L0 · L1을 뺀 나머지의 60%까지를 덮는 몫이 같게 둘로 나눈 것. L4는 L1 뒤 나머지의 80% 자리까지(2026-12-02 확정).</p>')
VN = {'top2000': '상위 2,000 원형', 'top3000': '상위 3,000 원형', 'top5000': '상위 5,000 원형', 'whole': '표 전체(219,450 원형)'}
orow = ''
for m, mn in (('vi_', '베트남어 확정 방식'), ('', '12-01 방식(60·70·80%)')):
    for k, kn in VN.items():
        pk = ' class="pick"' if (m == 'vi_' and k == f'top{DENOM}') else ''
        orow += f'<tr><th{pk}>{mn}</th><td class="tx"{pk and " style=\"background:color-mix(in srgb,var(--c2) 18%,transparent)\""}>{kn}</td>' + ''.join(f'<td{pk}>{n(o["to"])}</td>' for o in A['variants'][m + k][1:]) + '</tr>'   # 첫 줄(L0 안의 55% 자리)은 보이지 않는다 — L0 는 한 구간
out.append('<h2 style="margin-top:22px">' + ('다른 안과 견줌' if CONFIRMED else '고를 안') + '</h2><div class="tw"><table class="opt"><thead><tr><th>끊는 법</th><th style="text-align:left">분모</th>' + ''.join(f'<th>{s} 끝</th>' for s in SEG) + f'</tr></thead><tbody>{orow}</tbody></table></div>'
           '<p class="mut" style="margin-top:10px">끝 순위는 표를 어디까지 100%로 보느냐에 따라 달라집니다. 자료가 클수록 드문 낱말이 뒤에 길게 붙어 뒤 구간이 밀리기 때문입니다. 칠한 줄이 ' + ('확정한 안(2026-12-02)' if CONFIRMED else '이 페이지 위쪽 표에 쓴 임시 안') + '입니다. L0 · L1은 두 끊는 법이 같습니다.</p></section>')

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
out.append(f'<section><h2>그래프 1 — L0 포함, 전체 낱말로</h2>{graph("L0 포함", 0, [("L0", ENDS[0])], "그 뒤")}<p class="mut" style="margin-top:8px">세로는 전체 대사에서 차지하는 누적 몫입니다. 낱말 {ENDS[0]}개가 {c(0):.0f}%를 덮습니다.</p></section>')
out.append(f'<section><h2>그래프 2 — L0 제외, {ENDS[0] + 1}위부터 남은 낱말로</h2>{graph("L0 제외", ENDS[0], [("L1", ENDS[1])], "그 뒤")}<p class="mut" style="margin-top:8px">L0가 덮는 {c(0):.0f}%를 빼고 남은 {100 - c(0):.0f}%를 100%로 놓았습니다. 그 55%에 닿는 {n(ENDS[1])}위가 L1의 끝입니다.</p></section>')
out.append(f'<section><h2>그래프 3 — L0 · L1 제외, {ENDS[1] + 1}위부터 남은 낱말로</h2>{graph("L0·L1 제외", ENDS[1], [("L2", ENDS[2]), ("L3", ENDS[3]), ("L4", ENDS[4])], "학습범위 밖")}<p class="mut" style="margin-top:8px">L0 · L1이 덮는 {c(1):.0f}%를 빼고 남은 {100 - c(1):.0f}%를 100%로 놓았습니다. 30%와 60%에서 끊어 L2 · L3가 되고, 80%에 닿는 {n(ENDS[4])}위까지가 L4입니다.</p></section>')

# ── ⑤ 낱말 목록 ───────────────────────────────────────────────────────────────
nex = sum(1 for w in EX if EX[w])
out.append(f'<section><h2>낱말 목록 — {n(END)}위가 기준</h2><p class="mut">학습 범위 안에서 가르치지 않을 낱말 {nex}개는 지우지 않고 「○○로 제외」라고 적었고, {n(END + 1)}위부터는 「학습범위 밖」으로 두었습니다. 제외한 것은 음향 자막에서 온 말, 줄인 말과 활용형, 감탄음과 조각, 외국어, 앞 순위와 겹치는 말, 비속어입니다. 규칙으로 잡은 것에 손으로 고른 것을 더했고, 앱 단어표와 같은 목록입니다. 잘못 잡힌 원형은 학습자에게 보일 꼴로 고쳐 적었습니다. 새로 쓴 뜻과 독음은 아직 검수 전입니다.</p><div style="margin-top:14px">')


def tile(i, w):
    a = app.get(i); x = EX.get(w, '')
    if x: return f'<li class="x"><span class="rk">{i}</span><span class="vi" lang="de">{e(w)}</span><span class="ko">{x}{'으로' if (ord(x[-1]) - 0xAC00) % 28 not in (0, 8) else '로'} 제외</span></li>'
    return f'<li><span class="rk">{i}</span><span class="vi" lang="de">{e(a[0] if a else w)}</span><span class="rd">{e(a[1] if a else rd(w))}</span><span class="ko">{e(a[2]) if a else ""}</span></li>'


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
