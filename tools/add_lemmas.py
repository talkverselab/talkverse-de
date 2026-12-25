#!/usr/bin/env python3
"""편 JSON 의 턴마다 `lemmas`(내용어 [표면형, 기본형, 한글 독음]) 를 채운다 — 문장 레마 ↔ 단어장 연결(사용자 지시 2026-11-04).
독일어 형태소 분석은 spaCy 독일어 소형 모델(기본형·품사). 내용어 = 명사·동사·형용사·부사(관사·대명사·전치사·조동사·접속사·불변화사·숫자·고유명사 제외).
독음은 단어장(assets/data/freq/lang_de_top.csv)에 있으면 거기서, 없으면 빈 값. 단어장에 없는 레마는 data/review/write/missing_lemmas.csv 로(uk 세션에 넘김).
  ~/.venvs/de/bin/python tools/add_lemmas.py        (venv: pip install spacy && python -m spacy download de_core_news_sm)
  ~/.venvs/de/bin/python tools/add_lemmas.py l1_n01 l1_n02 …   고른 편만(다른 편은 건드리지 않고 missing_lemmas.csv 도 그대로) — tools/dialogue_to_app.py 가 쓴다"""
import csv, glob, json, re, sys
from collections import Counter
from pathlib import Path

import spacy

ROOT = Path(__file__).resolve().parent.parent
VAR = re.compile(r'\{[a-z_]+\}')
KEEP = {'NOUN', 'VERB', 'ADJ', 'ADV'}
nlp = spacy.load('de_core_news_sm')

# 단어장: 소문자 기본형 → (표기, 독음)
db = {}
exact = {}  # 글자 그대로(Laden 가게 · laden 싣다를 가린다)
with open(ROOT / 'assets/data/freq/lang_de_top.csv', encoding='utf-8') as f:
    for r in csv.DictReader(f):
        db.setdefault(r['word'].lower(), (r['word'], r['reading'])); exact.setdefault(r['word'], (r['word'], r['reading']))
try:
    tw = json.load(open(ROOT / 'assets/data/vocab/travel_words.json', encoding='utf-8'))
    for t in tw.get('themes', []):
        for s in t.get('sections', []):
            for w in s.get('words', []):
                if w.get('tx'): db.setdefault(w['tx'].lower(), (w['tx'], w.get('rd', ''))); exact.setdefault(w['tx'], (w['tx'], w.get('rd', '')))
except FileNotFoundError:
    pass

def norm(tok):
    base = tok.lemma_ or tok.text
    if tok.pos_ == 'NOUN':
        base = base[:1].upper() + base[1:]
    elif tok.pos_ in ('VERB', 'ADJ', 'ADV'):
        base = base.lower()
    return base

def resolve(tok, base):
    """소형 모델의 기본형 오류(kommst→kommsen) 보정: 단어장에 있는 후보를 찾는다 — 없으면 모델 기본형 그대로."""
    # 품사가 맞는 낱말만 — 명사는 대문자, 나머지는 소문자. 끝을 잘라 다른 품사에 붙이면 Schaum→schauen, Gabel→gab 이 된다(12-26).
    noun = tok.pos_ == 'NOUN'
    t = tok.text[:1].upper() + tok.text[1:] if noun else tok.text.lower()
    cands = [base, t] + ([t[:-1], t[:-2]] if noun else [t + 'en', t[:-1] + 'en', t[:-2] + 'en', t[:-3] + 'en', t[:-1], t[:-2], t[:-3]])
    for c in cands:
        if len(c) >= (4 if noun and c not in (base, t) else 2) and c in exact:
            return c
    return base

# 사람이 바로잡은 것 — (문장, 글자, 도구가 붙인 기본형) → 바른 기본형(비면 칩을 뺀다). 새 도구가 다른 기본형을 붙여도 문장·글자만 맞으면 바로잡은 것을 쓴다
FIX = {}
for line in open(ROOT / 'data/review/lemma_fix.tsv', encoding='utf-8'):
    if line.startswith('#') or not line.strip(): continue
    a = line.rstrip('\n').split('\t'); FIX.setdefault((a[0], a[1]), {})[a[2]] = a[3]

def fixed(text, surface, base):
    """바로잡은 기본형 — 없으면 None. 같은 문장에 같은 글자가 두 번(ein … ein) 나와 답이 갈리면 옛 기본형까지 맞아야 쓴다."""
    f = FIX.get((text, surface))
    if not f: return None
    if base in f: return f[base]
    if base in f.values() or text.split().count(surface) > 1: return None
    return next(iter(f.values())) or None

miss = Counter(); ex = {}; tot = hit = 0
files = sorted(glob.glob(str(ROOT / 'assets/data/dialogues/*.json')) + glob.glob(str(ROOT / 'assets/data/dialogues/R*/*/*.json')))
ONLY = set(sys.argv[1:])
if ONLY:
    files = [f for f in files if Path(f).stem in ONLY]
for fpath in files:
    d = json.load(open(fpath, encoding='utf-8'))
    units = d.get('episodes') or ([d] if 'turns' in d else [])
    names = {str(v.get('name', '')).lower() for v in (d.get('characters') or {}).values() if isinstance(v, dict)}
    ch = False
    for ep in units:
        for t in ep.get('turns', []):
            text = t.get('tl') or t.get('es') or ''
            out = []
            for tok in nlp(VAR.sub(' ', text)):
                if tok.pos_ not in KEEP or not re.search(r'[A-Za-zÄÖÜäöüß]', tok.text):
                    continue
                if tok.text.lower() in names:  # 등장인물 이름(소형 모델이 명사로 잡음)
                    continue
                base = resolve(tok, norm(tok))
                if len(base) < 2:
                    continue
                fx = fixed(text, tok.text, base)
                if fx == '': continue
                base = fx or base
                e = exact.get(base) or db.get(base.lower())
                rd = e[1] if e else ''
                if e: base = e[0]
                out.append([tok.text, base, rd]); tot += 1
                if e: hit += 1
                else:
                    miss[base] += 1; ex.setdefault(base, text)
            if t.get('lemmas') != out:
                t['lemmas'] = out; ch = True
    if ch:
        open(fpath, 'w', encoding='utf-8').write(json.dumps(d, ensure_ascii=False, indent=1) + '\n')
if ONLY:
    print(f'고른 편 {len(files)} · 내용어 {tot} · 단어장 있음 {hit / tot:.0%} · 없는 레마 {len(miss)}(목록은 전체로 돌릴 때만 씀)' if tot else '내용어 없음')
    sys.exit(0)
(ROOT / 'data/review/write').mkdir(parents=True, exist_ok=True)
with open(ROOT / 'data/review/write/missing_lemmas.csv', 'w', encoding='utf-8', newline='') as fo:
    w = csv.writer(fo); w.writerow(['lemma', 'count', 'example'])
    for b, n in miss.most_common(): w.writerow([b, n, ex[b]])
print(f'내용어 {tot} · 단어장 있음 {hit / tot:.0%} · 없는 레마 {len(miss)} → data/review/write/missing_lemmas.csv' if tot else '내용어 없음')
