#!/usr/bin/env python3
"""독일어 자막 말뭉치에서 자국 작품만 골라 (기본형, 품사) 별 등장 횟수를 센다.
  python count.py list                 # 고르는 기준별 파일 수만
  python count.py run <기준> <프로세스 수>   # 기준: all | de(원어가 독일어이거나 원어 정보 없음)
결과: lemma_pos_<기준>.csv (word,pos,freq — 빈도 내림차순), stats_<기준>.json"""
import collections, csv, json, re, sys, zipfile, multiprocessing as mp
import xml.etree.ElementTree as ET
ZIP = 'de.zip'
ids = {}
for l in open('ids.tsv'):
    k, _, v = l.rstrip('\n').partition('\t'); ids[int(k)] = set(v.split('|')) - {''}
PAT = re.compile(r'(?:^|/)de/(?:\d+|unknown)/(\d+)(?:_(\d+)_\d+_\d+)?/[^/]+\.xml$')  # 영화: <작품>/ · 드라마 회차: <회차>_<시리즈>_<시즌>_<회>/
tid = lambda m: int(m.group(2) or m.group(1))  # 드라마는 시리즈 번호로 본다
LET = re.compile(r'[A-Za-zÄÖÜäöüß]')


def pick(mode):
    out = []
    for n in zipfile.ZipFile(ZIP).namelist():
        m = PAT.search(n)
        if not m: continue
        v = ids.get(tid(m))
        if v is None: continue
        if mode == 'de' and v and 'Q188' not in v: continue
        out.append(n)
    return out


def work(names):
    import spacy
    from spacy.tokens import Doc
    nlp = spacy.load('de_core_news_md', exclude=['parser', 'ner', 'senter'])
    z = zipfile.ZipFile(ZIP); c = collections.Counter(); tok = 0; sents = 0; bad = 0

    def docs():
        nonlocal bad
        for n in names:
            try:
                root = ET.fromstring(z.read(n))
            except Exception:
                bad += 1; continue
            for s in root.iter('s'):
                w = [x.text for x in s.iter('w') if x.text and x.text.strip()]
                if w and len(w) < 200: yield Doc(nlp.vocab, words=w)
    for d in nlp.pipe(docs(), batch_size=512):
        sents += 1
        for t in d:
            if not LET.search(t.text): continue
            tok += 1
            lem = t.lemma_ if t.pos_ in ('NOUN', 'PROPN') else t.lemma_.lower()
            c[(lem, t.pos_)] += 1
    return c, tok, sents, bad, len(names)


if __name__ == '__main__':
    if sys.argv[1] == 'list':
        for m in ('all', 'de'):
            f = pick(m); print(m, '파일', len(f), '작품', len({tid(PAT.search(n)) for n in f}), '그중 드라마 회차 파일', sum(1 for n in f if PAT.search(n).group(2)))
        tot = [n for n in zipfile.ZipFile(ZIP).namelist() if PAT.search(n)]
        print('말뭉치 전체 파일', len(tot), '작품', len({tid(PAT.search(n)) for n in tot})); print(tot[:2])
    else:
        mode, P = sys.argv[2], int(sys.argv[3]); f = pick(mode)
        if len(sys.argv) > 4: f = f[:int(sys.argv[4])]
        chunks = [f[i:i + 150] for i in range(0, len(f), 150)]
        C = collections.Counter(); T = S = B = N = 0
        with mp.Pool(P) as pool:
            for i, (c, t, s, b, n) in enumerate(pool.imap_unordered(work, chunks)):
                C.update(c); T += t; S += s; B += b; N += n
                if i % 10 == 0: print(f'{N}/{len(f)} 파일 {T:,} 토큰', flush=True)
        with open(f'lemma_pos_{mode}.csv', 'w', newline='', encoding='utf-8') as o:
            w = csv.writer(o); w.writerow(['word', 'pos', 'freq'])
            for (lem, pos), n in sorted(C.items(), key=lambda x: -x[1]):
                if n >= 3: w.writerow([lem, pos, n])
        json.dump({'mode': mode, 'files': N, 'tokens': T, 'sentences': S, 'bad_xml': B, 'types': len(C)}, open(f'stats_{mode}.json', 'w'))
        print('끝', N, T, S, B)
