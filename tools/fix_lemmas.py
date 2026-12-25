#!/usr/bin/env python3
"""회화 JSON 의 낱말 칩을 data/review/lemma_fix.tsv 대로 바로잡는다(12-26). 형태소 분석을 다시 돌리지 않아 다른 칩은 그대로다.
  python3 tools/fix_lemmas.py [--check]"""
import csv, glob, json, sys
from pathlib import Path
ROOT = Path(__file__).resolve().parent.parent
FIX = {}
for line in open(ROOT / 'data/review/lemma_fix.tsv', encoding='utf-8'):
    if line.startswith('#') or not line.strip(): continue
    a = line.rstrip('\n').split('\t'); FIX[tuple(a[:3])] = a[3]
rd, low = {}, {}  # 가르치는 낱말만(ex 빈 줄) — 앱이 찾는 것과 같게
any_rd = {}
for r in csv.DictReader(open(ROOT / 'assets/data/freq/lang_de_top.csv', encoding='utf-8')):
    any_rd.setdefault(r['word'], r['reading'])
    if (r['ex'] or '').strip(): continue
    rd.setdefault(r['word'], r['reading']); low.setdefault(r['word'].lower(), r['word'])
for t in json.load(open(ROOT / 'assets/data/vocab/travel_words.json', encoding='utf-8'))['themes']:
    for s in t['sections']:
        for w in s['words']: rd.setdefault(w['tx'], w.get('rd', '')); low.setdefault(w['tx'].lower(), w['tx'])
n = drop = case = files = 0; used = set()
for f in sorted(glob.glob(str(ROOT / 'assets/data/dialogues/**/*.json'), recursive=True)):
    d = json.load(open(f, encoding='utf-8')); ch = False
    for ep in d.get('episodes') or ([d] if 'turns' in d else []):
        for t in ep.get('turns', []):
            text = t.get('es') or t.get('tl') or ''; out = []
            for l in t.get('lemmas') or []:
                k = (text, l[0], l[1])
                b = FIX.get(k, l[1])
                if k in FIX: used.add(k); n += 1
                if not b: drop += 1; ch = True; continue
                if b not in rd and b.lower() in low: b = low[b.lower()]; case += 1  # 표기를 단어장에 맞춘다
                if b != l[1]: ch = True; l = [l[0], b, rd.get(b) or any_rd.get(b, '')]
                out.append(l)
            if ch and 'lemmas' in t: t['lemmas'] = out
    if ch:
        files += 1
        if '--check' not in sys.argv:
            raw = open(f, encoding='utf-8').read(); m = len(raw) - len(raw.rstrip('\n'))
            open(f, 'w', encoding='utf-8').write(json.dumps(d, ensure_ascii=False, indent=1) + '\n' * m)
print(f'바로잡음 {n}(뺌 {drop}) · 표기만 맞춤 {case} · 파일 {files} · 아직 안 쓰인 줄 {len(FIX) - len(used)}')
