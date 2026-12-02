#!/usr/bin/env python3
"""L0 「자주 쓰는 문장」 초안(data/drafts/l0/de_l0_sentences.tsv: 독일어<TAB>뜻) → JSON(독음 포함) + L0 낱말 커버율.
  ~/.venvs/de/bin/python tools/l0_build.py [L0 끝 순위=92]
L0 낱말 = 빈도표(data/freq/de_lemma_freq_top20000.csv) 앞에서 L0B 끝까지. 재는 값 = L0 낱말 중 문장에 한 번이라도 나온 낱말 / 전체(목표 95%).
낱말은 빈도표를 만든 것과 같은 방식(spaCy 원형, 명사는 대문자)으로 맞춘다. 음향 자막에서 온 줄(Musik)과 활용형이 따로 남은 줄(hab)은 「제외」로 적는다."""
import csv, json, re, sys
from pathlib import Path
import spacy
sys.path.insert(0, str(Path(__file__).parent))
from rd_de import rd
ROOT = Path(__file__).resolve().parent.parent
END = int(sys.argv[1]) if len(sys.argv) > 1 else 92
EXCL = {'Musik': '음향 자막(대사 아님)', 'hab': 'haben 의 활용형'}
W = [r['word'] for r in csv.DictReader(open(ROOT / 'data/freq/de_lemma_freq_top20000.csv', encoding='utf-8'))][:END]
target = [w for w in W if w not in EXCL]
nlp = spacy.load('de_core_news_sm', exclude=['parser', 'ner'])
rows = [l.rstrip('\n').split('\t') for l in open(ROOT / 'data/drafts/l0/de_l0_sentences.tsv', encoding='utf-8') if l.strip()]
assert all(len(r) == 2 for r in rows), [r for r in rows if len(r) != 2]
assert len({r[0] for r in rows}) == len(rows), '겹치는 문장'
seen = {}; sents = []
for i, (de, ko) in enumerate(rows, 1):
    hit = set()
    for t in nlp(re.sub(r'\{\w+\}', '', de)):
        if not re.search(r'[A-Za-zÄÖÜäöüß]', t.text): continue
        lem = t.lemma_ if t.pos_ in ('NOUN', 'PROPN') else t.lemma_.lower()
        for c in (lem, lem.lower(), t.text, t.text.lower()):
            if c in target: hit.add(c)
    for h in hit: seen.setdefault(h, i)
    sents.append({'id': f's{i:03d}', 'de': de, 'rd': rd(de.replace('{name}', '')).strip() if '{name}' not in de else rd(de.split('{name}')[0]).strip() + ' {name}.', 'ko': ko})
miss = [w for w in target if w not in seen]
sets = [{'id': f'l0_{k + 1}', 'title': f'자주 쓰는 문장 {k + 1}일차', 'sentences': sents[k * 20:(k + 1) * 20]} for k in range(-(-len(sents) // 20))]
meta = {'what': 'L0 자주 쓰는 문장 — Claude 초안(검수 전)', 'date': '2026-12-02', 'sentences': len(sents), 'l0_end_rank': END, 'l0_words': len(target),
        'l0_covered': len(target) - len(miss), 'l0_missing': miss, 'excluded': EXCL}
json.dump({'_meta': meta, 'sets': sets}, open(ROOT / 'data/drafts/l0/de_l0_sentences.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
print('문장', len(sents), '일차', len(sets), '| L0 낱말', len(target), '담김', len(target) - len(miss), f'({(len(target) - len(miss)) / len(target) * 100:.1f}%)', '빠짐', miss)
