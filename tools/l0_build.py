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
# 규칙 독음(rd_de)이 틀리는 곳을 손으로 바로잡는다(2026-12-02 게시 전 훑어봄). 왼쪽이 규칙이 낸 글자.
RDFIX = [('게자크트', '게작트'), ('자크스트', '작스트'), ('자크 ', '작 '), ('콤메', '코메'), ('피렌 당크', '필렌 당크'), ('이히 게 나흐', '이히 게에 나흐'),
         ('다스 제 이히', '다스 제에 이히'), ('이히 제 인', '이히 제에 인'), ('기프 ', '깁 '), ('헤어츠리헨', '헤르츨리헨'), ('글뤼크분슈', '글뤽분슈'),
         ('바어테', '바르테'), ('오어트눙', '오르드눙'), ('에언스트', '에른스트'), ('조어겐', '조르겐'), ('켄네', '케네'), ('게트스', '게츠')]


def fix(r):
    for a, b in RDFIX: r = r.replace(a, b)
    return r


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
    sents.append({'id': f's{i:03d}', 'de': de, 'rd': fix(rd(de).strip() if '{name}' not in de else rd(de.split('{name}')[0]).strip() + ' {name}.'), 'ko': ko})
miss = [w for w in target if w not in seen]
sets = [{'id': f'l0_{k + 1}', 'title': f'자주 쓰는 문장 {k + 1}일차', 'sentences': sents[k * 20:(k + 1) * 20]} for k in range(-(-len(sents) // 20))]
meta = {'what': 'L0 자주 쓰는 문장 — 2026-12-02 게시(사용자 「리뷰없이 바로 게시」)', 'date': '2026-12-02', 'sentences': len(sents), 'l0_end_rank': END, 'l0_words': len(target),
        'l0_covered': len(target) - len(miss), 'l0_missing': miss, 'excluded': EXCL}
for out in ('data/drafts/l0/de_l0_sentences.json', 'assets/data/sentences/de_l0_sentences.json'):   # 초안 보관 + 앱이 읽는 파일
    (ROOT / out).parent.mkdir(parents=True, exist_ok=True)
    json.dump({'_meta': meta, 'sets': sets}, open(ROOT / out, 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
print('문장', len(sents), '일차', len(sets), '| L0 낱말', len(target), '담김', len(target) - len(miss), f'({(len(target) - len(miss)) / len(target) * 100:.1f}%)', '빠짐', miss)
