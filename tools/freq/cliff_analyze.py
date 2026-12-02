#!/usr/bin/env python3
"""절벽구간 끝 순위(분모 4가지)와 회화 커버율. 끊는 법은 vi tools/freq/cliff_levels.py 와 같다(문턱을 넘기 직전 순위)."""
import csv, json, re, collections, spacy
R = list(csv.DictReader(open('words_de_top20000.csv', encoding='utf-8')))
F = [int(r['freq']) for r in R]; W = [r['word'] for r in R]
TOTAL = sum(int(r['freq']) for r in csv.DictReader(open('words_de.csv', encoding='utf-8')))
NAMES = ['L0A', 'L0B', 'L1', 'L2', 'L3', 'L4']


def ends(f, start, base, targets):
    s, out, ti = 0, [], 0
    for i in range(start, len(f)):
        s += f[i]
        while ti < len(targets) and s / base * 100 >= targets[ti]: out.append(i); ti += 1
    return out + [None] * (len(targets) - len(out))


def levels(f, total, vi=False):
    a, b = ends(f, 0, total, [55, 60])
    (l1,) = ends(f, b, total - sum(f[:b]), [55])
    if vi:   # 12-02 베트남어 확정 방식: L2·L3 = 나머지의 30·60%, L4 = 그 뒤 1,200개(표 끝을 넘지 않게)
        l2, l3 = ends(f, l1, total - sum(f[:l1]), [30, 60]); l4 = min(l3 + 1200, len(f))
    else:
        l2, l3, l4 = ends(f, l1, total - sum(f[:l1]), [60, 70, 80])
    return [a, b, l1, l2, l3, l4]


def table(f, total, vi=False):
    e = levels(f, total, vi); prev = 0; out = []
    for n, end in zip(NAMES, e):
        sh = sum(f[prev:end]) / total * 100
        out.append({'level': n, 'from': prev + 1, 'to': end, 'words': end - prev, 'share': round(sh, 2), 'cum': round(sum(f[:end]) / total * 100, 2), 'per100': round(sh / (end - prev) * 100, 2)})
        prev = end
    return out


res = {'total_tokens': TOTAL, 'types': 219450, 'variants': {}}
for key, f, tot in (('whole', F, TOTAL), ('top5000', F[:5000], sum(F[:5000])), ('top3000', F[:3000], sum(F[:3000])), ('top2000', F[:2000], sum(F[:2000]))):
    res['variants'][key] = table(f, tot); print(key, [o['to'] for o in res['variants'][key]], [o['cum'] for o in res['variants'][key]])
    res['variants']['vi_' + key] = table(f, tot, True); print('vi_' + key, [o['to'] for o in res['variants']['vi_' + key]], [o['cum'] for o in res['variants']['vi_' + key]])
# 그래프용 누적 곡선(순위 1~8000, 전체 표 분모)
cum = []; s = 0
for i, x in enumerate(F[:8000], 1):
    s += x
    if i <= 200 or i % 10 == 0: cum.append([i, round(s / TOTAL * 100, 3)])
res['curve'] = cum
res['freq'] = F[:8000]

# 회화: 원형으로 순위에 맞춘다
nlp = spacy.load('de_core_news_md', exclude=['parser', 'ner', 'senter'])
rank = {}
for i, w in enumerate(W, 1): rank.setdefault(w, i); rank.setdefault(w.lower(), i) if w.lower() not in rank else None
D = json.load(open('dlg.json')); names = set()
for d in D:
    for n in d['names']: names |= {x.lower() for x in re.findall(r'[A-Za-zÄÖÜäöüß]+', n)}
names -= {'frau', 'herr', 'kellner', 'verkäuferin', 'apothekerin', 'schaffnerin', 'kontrolleur', 'personalerin'}
LET = re.compile(r'[A-Za-zÄÖÜäöüß]')
lines = []  # (region, [rank or None])
for d in D:
    for t in d['turns']:
        rs = []
        for k in nlp(re.sub(r'\{\w+\}', '', t)):
            if not LET.search(k.text) or k.text.lower() in names: continue
            lem = k.lemma_ if k.pos_ in ('NOUN', 'PROPN') else k.lemma_.lower()
            c = [rank[x] for x in (lem, lem.lower(), k.text, k.text.lower(), k.text.capitalize()) if x in rank]
            rs.append(min(c) if c else None)
        if rs: lines.append((d['region'], rs))
res['dialogue'] = {'episodes': len(D), 'lines': len(lines), 'tokens': sum(len(r) for _, r in lines), 'unknown': sum(1 for _, r in lines for x in r if x is None)}
used = {x for _, r in lines for x in r if x}
for key in res['variants']:
    for o in res['variants'][key]:
        e = o['to']
        o['known'] = round(sum(1 for _, r in lines for x in r if x and x <= e) / res['dialogue']['tokens'] * 100, 1)
        o['full_lines'] = round(sum(1 for _, r in lines if all(x and x <= e for x in r)) / len(lines) * 100, 1)
        o['held'] = round(sum(1 for x in used if o['from'] <= x <= e) / o['words'] * 100, 1)
    print(key, [(o['level'], o['known'], o['full_lines'], o['held']) for o in res['variants'][key]])
byr = {}
for reg in sorted({r for r, _ in lines}):
    L = [r for g, r in lines if g == reg]; n = sum(len(r) for r in L)
    byr[reg] = {'lines': len(L), 'tokens': n, 'known': [round(sum(1 for r in L for x in r if x and x <= o['to']) / n * 100, 1) for o in res['variants']['whole']]}
res['by_region'] = byr; print(byr); print(res['dialogue'])
json.dump(res, open('analysis.json', 'w'), ensure_ascii=False)
