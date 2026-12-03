#!/usr/bin/env python3
"""작가 답(data/drafts/dialogue/out/<편id>.txt)을 편 JSON(data/drafts/dialogue/json/<편id>.json)으로 옮기고 검사한다.

  python3 tools/dialogue_parse.py            전부
  python3 tools/dialogue_parse.py l1_n01 …   그 편만
답 모양은 docs/DIALOGUE_PROMPT_de.md. 걸린 것은 「! 편id: 이유」로 찍는다(JSON 은 그래도 쓴다, 줄 수가 틀린 편만 빼고).
칸: id·level·form·title·scene·speakers·register·twist·dictation·expressions[{de,easy,ko}]·dropped·words·turns[{num,speaker,es,ko,emotion}]
"""
import csv, json, re, sys
from pathlib import Path
ROOT = Path(__file__).resolve().parent.parent
D = ROOT / 'data/drafts/dialogue'
EMO = set('neutral polite stiff cheerful amused teasing excited surprised shout tsukkomi annoyed sad worried flustered shy gentle'.split())
MAXW = {'L1': 10, 'L2': 14, 'L3': 18}
FORM = {'L1': '짧은 채팅', 'L2': '긴 채팅·대화', 'L3': '장면 회화'}
BAD = re.compile(r'[^\sA-Za-zÄÖÜäöüßéèàâêôûçñ0-9.,!?…:;\'"„“”‚‘’\-–—(){}]')
PLAN = {e['id']: e for e in csv.DictReader(open(D / 'plan_de.tsv', encoding='utf-8'), delimiter='\t')}
LINE = re.compile(r'^(\d+)\s+([AB]):\s*(.+)$')


def parse(i):
    e = PLAN[i]; warn = []; t = (D / 'out' / f'{i}.txt').read_text(encoding='utf-8')
    req = (D / 'prompts' / f'{i}.md').read_text(encoding='utf-8')
    words = [re.sub(r'\(.*?\)', '', w).strip() for w in req.split('넣을 낱말')[1].split(':', 1)[1].split('·') if w.strip()]
    d = dict(id=i, level=e['level'], form=FORM[e['level']], title='', scene='', speakers={'A': '{name}', 'B': e['who'].replace('(Sie)', '')},
             register='polite' if '(Sie)' in e['who'] else 'casual', twist=0, dictation=[], expressions=[], dropped=[], words=words, turns=[])
    for ln in (x.strip() for x in t.splitlines()):
        if not ln or ln.startswith('```'): continue
        m = LINE.match(ln)
        if m:
            p = [x.strip() for x in m.group(3).split(' / ')]
            if len(p) != 3: warn.append(f'{m.group(1)}줄 칸 수 {len(p)}'); continue
            if p[2] not in EMO: warn.append(f'{m.group(1)}줄 감정 {p[2]}'); p[2] = 'neutral'
            if BAD.search(p[0]): warn.append(f'{m.group(1)}줄 독일어에 다른 글자: {BAD.findall(p[0])}')
            n = len(p[0].split())
            if n > MAXW[e['level']] + 2: warn.append(f'{m.group(1)}줄 {n}단어')
            d['turns'].append(dict(num=int(m.group(1)), speaker=m.group(2), es=p[0], ko=p[1], emotion=p[2]))
        elif ln.startswith('제목:'): d['title'] = ln[3:].strip()
        elif ln.startswith('장면:'): d['scene'] = ln[3:].strip()
        elif ln.startswith('표현:'):
            a, _, b = ln[3:].partition('='); easy, _, ko = b.partition(' / ')
            d['expressions'].append(dict(de=a.strip(), easy=easy.strip(), ko=ko.strip()))
        elif ln.startswith('받아쓰기:'): d['dictation'] = [int(x) for x in re.findall(r'\d+', ln)]
        elif ln.startswith('반전:'): d['twist'] = int((re.findall(r'\d+', ln) or [0])[0])
        elif ln.startswith('뺀 낱말:'):
            v = ln[5:].strip(); d['dropped'] = [] if v in ('없음', '') else [re.sub(r'\(.*?\)', '', x).strip() for x in re.split(r'[·,]', v) if x.strip()]
        else: warn.append(f'모르는 줄: {ln[:30]}')
    n = len(d['turns']); body = ' '.join(x['es'] for x in d['turns']).lower()
    if n != int(e['lines']): warn.append(f'줄 수 {n} ≠ {e["lines"]}')
    if [x['num'] for x in d['turns']] != list(range(1, n + 1)): warn.append('줄 번호')
    if not d['title'] or not d['scene']: warn.append('제목·장면 없음')
    if not 3 <= len(d['expressions']) <= 5: warn.append(f'표현 {len(d["expressions"])}개')
    for x in d['expressions']:
        if not x['easy'] or not x['ko']: warn.append(f'표현 풀이 빠짐: {x["de"]}')
        if re.sub(r'[.!?…]+$', '', x['de']).lower() not in body: warn.append(f'표현이 대사에 없음: {x["de"]}')
    if len(d['dictation']) != 2 or any(not 1 <= k <= n for k in d['dictation']): warn.append(f'받아쓰기 {d["dictation"]}')
    if not 1 <= d['twist'] <= n: warn.append('반전 줄')
    sie = bool(re.search(r'\b(Sie|Ihnen|Ihre?[mnrs]?)\b', ' '.join(x['es'] for x in d['turns'])))
    du = bool(re.search(r'\b(du|dich|dir|dein\w*)\b', body))
    if d['register'] == 'casual' and not du: warn.append('du 가 없음')
    if d['register'] == 'polite' and du and i != 'l3_n05': warn.append('Sie 편에 du')
    if any('한국' in x['ko'] or 'Korea' in x['es'] for x in d['turns']): warn.append('출신 나라')
    return d, warn


if __name__ == '__main__':
    ids = sys.argv[1:] or sorted(p.stem for p in (D / 'out').glob('*.txt'))
    (D / 'json').mkdir(exist_ok=True); bad = 0
    for i in ids:
        d, w = parse(i)
        for x in w: print(f'! {i}: {x}')
        bad += bool(w)
        if len(d['turns']) == int(PLAN[i]['lines']):
            (D / 'json' / f'{i}.json').write_text(json.dumps(d, ensure_ascii=False, indent=1) + '\n', encoding='utf-8')
    print(f'{len(ids)}편 · 걸린 편 {bad}')
