#!/usr/bin/env python3
"""(기본형, 품사) 횟수 표 → 원형 하나에 한 줄인 낱말 표(word,freq,pos). python clean.py <all|de>
- 같은 원형은 품사를 합친다(명사는 대문자라 소문자 말과 따로).
- 고유명사·기타(PROPN·X)로 붙은 것: 같은 글자의 일반 낱말이 있으면 거기로, 명령형(komm·mach)이면 동사 원형으로 합치고, 나머지(사람·땅 이름·외국어·깨진 글자)는 뺀다.
- 글자가 깨졌거나 한 글자짜리·숫자 섞인 것·분석기가 문장부호로 본 것은 뺀다."""
import collections, csv, re, sys
m = sys.argv[1]
R = [(r['word'], r['pos'], int(r['freq'])) for r in csv.DictReader(open(f'lemma_pos_{m}.csv', encoding='utf-8'))]
OK = re.compile(r"^[A-Za-zÄÖÜäöüß]+(?:-[A-Za-zÄÖÜäöüß]+)?$")
ONE = {'a', 'o'}  # 한 글자 낱말은 없다(감탄 a·o 도 뺀다)
EN = set('the you to is and of it that what for this are not have my me your be with do we on know no was he all can so but just get yes okay ok don like i\'m they she his her out up about there one got right here now go how if want well see think come why who will or at from when as an by had would been were did time back us good going them him then could more some our make take way into only over really tell need mean say let look too'.split())
EN -= {'so', 'was', 'an', 'will', 'hat', 'not', 'die', 'war', 'bin', 'in', 'gut', 'man', 'also', 'all', 'her', 'see', 'he', 'mean'} | {'on'}
main = collections.Counter(); pos = collections.defaultdict(collections.Counter); prop = []
for w, p, f in R:
    if not OK.match(w) or len(w) == 1: continue
    if p in ('PROPN', 'X'): prop.append((w, f)); continue
    if p in ('PUNCT', 'SYM', 'SPACE'): continue
    main[w] += f; pos[w][p] += f
pc = collections.Counter()
for w, f in prop: pc[w] += f
names = {w for w in main if w[0].isupper() and pc[w] > 3 * main[w] and main.get(w.lower(), 0) < 50}   # 고유명사로 훨씬 자주 붙은 대문자 말 = 이름
for w in names: prop.append((w, main[w])); del main[w]; del pos[w]
verbs = {w for w in main if pos[w]['VERB'] + pos[w]['AUX'] > 0.5 * main[w]}
low = {}
for w in sorted(main, key=main.get, reverse=True): low.setdefault(w.lower(), w)
# 분석기가 문장 첫머리에서 고유명사로 잘못 본 흔한 일반 낱말(빠진 것 상위 700개를 눈으로 보고 고름)
KEEP = {'Hallo': 'hallo', 'Tja': 'tja', 'Hi': 'hi', 'hi': 'hi', 'Schluss': 'Schluss', 'Servus': 'servus', 'Moin': 'moin', 'Mami': 'Mami', 'Papi': 'Papi',
        'SMS': 'SMS', 'Keks': 'Keks', 'Kekse': 'Keks', 'Cola': 'Cola', 'Kokosnuss': 'Kokosnuss', 'Baronin': 'Baronin', 'Major': 'Major', 'Pst': 'pst', 'pst': 'pst'}
POSK = {'hallo': 'INTJ', 'tja': 'INTJ', 'hi': 'INTJ', 'servus': 'INTJ', 'moin': 'INTJ', 'pst': 'INTJ'}
merged = dropped = 0; drop = collections.Counter()
for w, f in prop:
    l = w.lower(); t = None
    if w in KEEP:
        k = KEEP[w]; main[k] += f; pos[k][POSK.get(k, 'NOUN')] += f; merged += f; continue
    if w in main and main[w] >= 50: t = w
    elif l in low and low[l] in main and main[low[l]] >= 50 and w not in names: t = low[l]
    else:
        for c in (l + 'en', l + 'n', l[:-1] + 'en' if l.endswith('e') else None, l[:-2] + 'en' if l.endswith('st') else None, l[:-1] + 'en' if l.endswith('t') else None):
            if c and c in verbs and main[c] >= 2000: t = c; break
    if t: main[t] += f; merged += f
    else: dropped += f; drop[w] += f
for w in list(main):
    if w.lower() in EN and w.lower() == w and main[w] < 3000: dropped += main[w]; drop[w] += main[w]; del main[w]
rows = sorted(main.items(), key=lambda x: -x[1])
with open(f'words_{m}.csv', 'w', newline='', encoding='utf-8') as o:
    c = csv.writer(o); c.writerow(['rank', 'word', 'freq', 'pos'])
    for i, (w, f) in enumerate(rows, 1):
        if f < 3: break
        c.writerow([i, w, f, pos[w].most_common(1)[0][0]])
tot = sum(main.values())
print(m, '낱말 종류', len(rows), '표 합', f'{tot:,}', '합친 고유명사 표기', f'{merged:,}', '뺀 것', f'{dropped:,}', f'({dropped / (tot + dropped) * 100:.1f}%)')
print("DROP", " ".join(f"{w}:{n}" for w, n in drop.most_common(700)))
print('상위 40', [w for w, _ in rows[:40]])
print('2000~2040', [w for w, _ in rows[2000:2040]])
print('4960~5000', [w for w, _ in rows[4960:5000]])
