#!/usr/bin/env python3
"""검토 결과(data/drafts/dialogue/review/<편id>.txt)를 밑글·젬마 원본과 맞춰 보고 저장본(data/drafts/dialogue/final/<편id>.json)을 만든다.

  python3 tools/dialogue_para_check.py            검토가 끝난 편 전부 + 합계
검토 파일의 줄:  `번호 화자: 독일어 / 한국어 / 감정 / 출처 / 판정`
  출처 g1·g2 = 젬마 변형 1·2 그대로 · g1e·g2e = 젬마 변형을 조금 고침 · base = 통과한 변형이 없어 밑글을 둠
  판정 = 변형 1·2 각각 o(통과)·x(버림), 예 `o x`
그 밖의 줄(표현·받아쓰기·반전)은 밑글 답과 같은 모양(docs/DIALOGUE_PROMPT_de.md).
저장본의 본문(es)은 젬마 문장이다. 줄마다 src·base(밑글)·alts(통과한 다른 변형)를 남긴다.
"""
import difflib, json, re, sys
from pathlib import Path
ROOT = Path(__file__).resolve().parent.parent
D = ROOT / 'data/drafts/dialogue'
EMO = set('neutral polite stiff cheerful amused teasing excited surprised shout tsukkomi annoyed sad worried flustered shy gentle'.split())
BAD = re.compile(r'[^\sA-Za-zÄÖÜäöüßéèàâêôûçñ0-9.,!?…:;\'"„“”‚‘’\-–—(){}]')
LINE = re.compile(r'^(\d+)\s+([AB]):\s*(.+)$')
norm = lambda s: re.sub(r'\s+', ' ', s.replace('’', "'")).strip()


def one(i):
    base = json.load(open(D / 'json' / f'{i}.json', encoding='utf-8')); raw = json.load(open(D / 'para_raw' / f'{i}.json', encoding='utf-8'))['para']
    warn = []; d = {k: base[k] for k in ('id', 'level', 'form', 'title', 'scene', 'speakers', 'register', 'words')}
    d.update(twist=base['twist'], dictation=base['dictation'], expressions=[], turns=[]); st = dict(ok=0, cut=0, base=0, edit=0)
    for ln in (x.strip() for x in (D / 'review' / f'{i}.txt').read_text(encoding='utf-8').splitlines()):
        m = LINE.match(ln)
        if m:
            p = [x.strip() for x in m.group(3).split(' / ')]; n = int(m.group(1)); b = base['turns'][n - 1]; v = raw.get(str(n), [])
            if len(p) != 5: warn.append(f'{n}줄 칸 수 {len(p)}'); continue
            es, ko, emo, src, verdict = p; vd = verdict.split()
            if emo not in EMO: warn.append(f'{n}줄 감정'); emo = b['emotion']
            if BAD.search(es): warn.append(f'{n}줄 다른 글자 {BAD.findall(es)}')
            if b['speaker'] != m.group(2): warn.append(f'{n}줄 화자')
            if ('{name}' in b['es']) != ('{name}' in es): warn.append(f'{n}줄 이름 변수')
            if len(vd) != len(v) or any(x not in 'ox' for x in vd): warn.append(f'{n}줄 판정 {verdict!r} (변형 {len(v)}개)'); vd = ['x'] * len(v)
            k = int(src[1]) - 1 if src[:1] == 'g' and src[1:2] in '12' else None
            if src in ('g1', 'g2'):
                if k >= len(v) or norm(v[k]) != norm(es): warn.append(f'{n}줄 {src} 인데 젬마 문장과 다름')
            elif src in ('g1e', 'g2e'):
                if k >= len(v) or difflib.SequenceMatcher(None, norm(v[k]), norm(es)).ratio() < .6: warn.append(f'{n}줄 {src} 인데 너무 많이 고침')
                st['edit'] += 1
            elif src == 'base':
                if norm(es) != norm(b['es']): warn.append(f'{n}줄 base 인데 밑글과 다름')
                st['base'] += 1
            else: warn.append(f'{n}줄 출처 {src}')
            if k is not None and k < len(vd) and vd[k] != 'o': warn.append(f'{n}줄 고른 변형이 버림 판정')
            st['ok'] += vd.count('o'); st['cut'] += vd.count('x')
            alts = [v[j] for j in range(len(v)) if vd[j] == 'o' and j != k]
            d['turns'].append(dict(num=n, speaker=b['speaker'], es=es, ko=ko, emotion=emo, src=src, base=b['es'], alts=alts))
        elif ln.startswith('표현:'):
            a, _, r = ln[3:].partition('='); easy, _, ko = r.partition(' / '); d['expressions'].append(dict(de=a.strip(), easy=easy.strip(), ko=ko.strip()))
        elif ln.startswith('받아쓰기:'): d['dictation'] = [int(x) for x in re.findall(r'\d+', ln)]
        elif ln.startswith('반전:'): d['twist'] = int(re.findall(r'\d+', ln)[0])
        elif ln and not ln.startswith(('제목:', '장면:', '뺀 낱말:')): warn.append(f'모르는 줄 {ln[:30]}')
    body = ' '.join(t['es'] for t in d['turns']).lower()
    if len(d['turns']) != len(base['turns']): warn.append(f'줄 수 {len(d["turns"])}')
    if not 3 <= len(d['expressions']) <= 5: warn.append(f'표현 {len(d["expressions"])}개')
    for x in d['expressions']:
        if re.sub(r'[.!?…]+$', '', x['de']).lower() not in body: warn.append(f'표현이 대사에 없음: {x["de"]}')
    du = bool(re.search(r'\b(du|dich|dir|dein\w*)\b', body))
    if d['register'] == 'polite' and du and i != 'l3_n05': warn.append('Sie 편에 du')
    if d['register'] == 'casual' and re.search(r'\b(Sie|Ihnen)\b(?! ist| hat| kommt| war)', ' '.join(t['es'] for t in d['turns'])) and not re.search(r'\bsie\b', base and ' '.join(t['es'] for t in base['turns']).lower()): warn.append('du 편에 Sie')
    return d, warn, st


if __name__ == '__main__':
    (D / 'final').mkdir(exist_ok=True); tot = dict(ok=0, cut=0, base=0, edit=0); lines = 0; bad = 0
    ids = sys.argv[1:] or sorted(p.stem for p in (D / 'review').glob('*.txt'))
    for i in ids:
        d, w, st = one(i)
        for x in w: print(f'! {i}: {x}')
        bad += bool(w); lines += len(d['turns'])
        for k in tot: tot[k] += st[k]
        if not w: (D / 'final' / f'{i}.json').write_text(json.dumps(d, ensure_ascii=False, indent=1) + '\n', encoding='utf-8')
    print(f'{len(ids)}편 {lines}줄 · 변형 통과 {tot["ok"]} / 버림 {tot["cut"]} · 고쳐 쓴 줄 {tot["edit"]} · 밑글을 둔 줄 {tot["base"]} · 걸린 편 {bad}')
