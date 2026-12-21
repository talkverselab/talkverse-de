#!/usr/bin/env python3
"""확정한 새 회화(data/drafts/dialogue/final/<편id>.json)를 앱 편 파일(assets/data/dialogues/R<n>/<주제>/<편id>.json)로 바꾼다.

  python3 tools/dialogue_to_app.py                # final/ 전부
  python3 tools/dialogue_to_app.py l1_n01 l3_n05  # 고른 편만
  python3 tools/dialogue_to_app.py --no-lemmas    # lemmas 채우기(tools/add_lemmas.py, spaCy venv)를 건너뜀

편마다 정한 값(주제·이모지·반전 종류·형식·표시·상대 이름과 성별)은 data/drafts/dialogue/app_map_de.tsv 에 둔다 — 새 편은 여기에 한 줄 적는다.
  flags 칸: romance(쉼표로 여럿) · duzen 은 편의 `duzen: true` 로(Sie 편에서 말을 놓는 장면 — 검사기가 du 를 허용).
레벨 → 화면 단계: L1→R1 · L2→R2 · L3→R3. 초안에만 있는 칸(src·base·alts·written_by·words·form)은 싣지 않는다 — 글쓴이·작업 기록은 공개 원고에 넣지 않는다.
채우는 것: rd(tools/rd_de.py + 검사기의 맞춤 규칙) · note(그 줄에 든 핵심 표현 「표현 = 뜻」) · lemmas(tools/add_lemmas.py) · 장면의 {name} → 「학습자」.
핵심 표현의 쉬운 독일어 풀이·뜻은 `expression_notes`, 받아쓰기 줄 번호는 `dictation` 에 그대로 둔다(앱 `expressions` 는 독일어 덩어리만).
이미 있는 편의 `free` 는 지킨다. 끝나면: python3 tools/free_episodes_de.py --write → tools/usage_catalog_de.py → tools/check_dialogues.py"""
import csv
import glob
import json
import os
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'tools'))
from rd_de import rd  # noqa: E402
from check_dialogues import ALIGN_SKIP, EMOTIONS, RD, W, unify  # noqa: E402

FINAL = ROOT / 'data/drafts/dialogue/final'
MAP = ROOT / 'data/drafts/dialogue/app_map_de.tsv'
OUT = ROOT / 'assets/data/dialogues'
REGION = {'L1': 'R1', 'L2': 'R2', 'L3': 'R3'}
LEVEL = {'R1': '1 관사·격·활용 골격', 'R2': '2 챗 실전', 'R3': '3 그래머2'}   # tools/make_drafts.py 와 같은 이름
ISLANDS = {'survival', 'friends', 'love', 'life', 'travel', 'culture', 'work', 'study'}
TWISTS = {'chaos', 'slip', 'reveal', 'emotion', 'ignore'}
KINDS = {'chat', 'short', 'long', 'survival'}
BANNED = re.compile(r'"(review|draft|grok|grok_rewrite|written_by)"\s*:|\b(Grok|Claude|Gemini)\b')   # tools/script_publish.py 와 같은 검사
JOSA = [(' 이 ', '가 '), (' 가 ', '가 '), (' 과 ', '와 '), (' 와 ', '와 '), (' 은 ', '는 '), (' 는 ', '는 '), (' 을 ', '를 '), (' 를 ', '를 '),
        (' 에게 ', '에게 '), (' 의 ', '의 '), (' 도 ', '도 ')]


# 규칙 독음(tools/rd_de.py)이 틀리는 낱말 — 복합어 이음매(n+g · 받침+모음) · 외래어 · 감탄사 · -eln. 단어장에 없는 낱말만 해당. 더 보이면 여기에 더한다.
RDFIX = {
    'angefangen': '안게팡엔', 'angekommen': '안게코멘', 'angenommen': '안게노멘', 'eingang': '아인강', 'eingefallen': '아인게팔렌',
    'eingeschlafen': '아인게슐라펜', 'hingeschaut': '힌게샤우트', 'hingesetzt': '힌게제츠트', 'reingegangen': '라인게강엔',
    'reingeschaut': '라인게샤우트', 'rangehst': '란게스트', 'ungewohnt': '운게본트', 'zusammengehören': '추자멘게회렌',
    'zusammengepasst': '추자멘게파스트', 'brezeln': '브레첼른', 'gabeln': '가벨른', 'nudeln': '누델른', 'brr': '브르', 'mmh': '음', 'ups': '웁스',
    'cent': '센트', 'cousin': '쿠쟁', 'curry': '커리', 'gemüsecurry': '게뮈제커리', 'jeans': '진스', 'mail': '메일', 'online': '온라인',
    'ticket': '티켓', 'toast': '토스트', 'touristen': '투리스텐', 'pullover': '풀오버', 'jogginghose': '조깅호제',
    'erdbeerjoghurt': '에어트베어요구어트', 'joghurtbecher': '요구어트베허', 'beruhig': '베루이히', 'beruhigt': '베루이히트', 'ruhige': '루이게',
    'ruhigen': '루이겐', 'teig': '타이크', 'quer': '크베어', 'studentenausweis': '슈투덴텐아우스바이스', 'schlüsselanhänger': '슐뤼셀안헹어',
    'mittagessen': '미타크에센', 'mithelfen': '미트헬펜', 'durchatmen': '두어히아트멘', 'hunderteins': '훈데어트아인스', 'schlafanzug': '슐라프안추크',
    'badtür': '바트튀어', 'auflauf': '아우프라우프', 'totschlag': '토트슐라크', 'tschüs': '취스', 'kaputtgehen': '카푸트게엔', 'rausgehen': '라우스게엔',
    'irgendeinem': '이어겐트아이넴', 'irgendeinen': '이어겐트아이넨', 'entscheide': '엔트샤이데', 'beeindruckt': '베아인드루크트', 'pflanzen': '플란첸',
}


def scene_of(s):
    """장면 글은 화면에 그대로 나온다 — {name} 자리는 옛 편처럼 「학습자」로, 조사도 맞춘다. 끝 마침표는 뗀다."""
    for a, b in JOSA:
        s = s.replace('{name}' + a, '학습자' + b)
    s = s.replace('{name}', '학습자')
    return s.strip().rstrip('.')


def align(es, text):
    """검사기 --align-rd 와 같은 규칙: 단어장에 있는 낱말은 단어장 독음, 없으면 한 규칙으로 고름."""
    ws = re.findall(W + r"(?:'[a-z]+)?", re.sub(r'\{[a-z_]+\}', '', es))
    parts = re.split(r'([가-힣]+)', text)
    idx = [i for i, p in enumerate(parts) if re.fullmatch(r'[가-힣]+', p)]
    if len(idx) != len(ws):
        return text
    for i, w in zip(idx, ws):
        k = w.lower()
        parts[i] = RDFIX[k] if k in RDFIX and not RD.get(k) else RD[k] if RD.get(k) and k not in ALIGN_SKIP else unify(w, parts[i])
    return ''.join(parts)


def reading(es):
    src = es.replace('é', 'ee').replace('É', 'Ee')   # Café — 독음 도구의 낱말 규칙에 é 가 없다
    out = align(src, rd(src))
    assert not re.search(r'[A-Za-zÀ-ÿ]', re.sub(r'\{[a-z_]+\}', '', out)), f'독음에 로마자: {es} → {out}'
    return out


def note_of(es, exprs):
    low = es.lower()
    hit = [x for x in exprs if x['de'].strip(' .!?…').lower() in low]
    return ' · '.join(f"{x['de']} = {x['ko']}" for x in hit)


def convert(src, row):
    d = json.load(open(src, encoding='utf-8'))
    eid, region = d['id'], REGION[d['level']]
    assert row['island'] in ISLANDS and row['twist_type'] in TWISTS and row['kind'] in KINDS and row['gender_b'] in ('male', 'female'), f'{eid}: 표 값'
    assert d['speakers'].get('A') == '{name}' and set(d['speakers']) == {'A', 'B'}, f'{eid}: 화자'
    n = len(d['turns'])
    assert [t['num'] for t in d['turns']] == list(range(1, n + 1)), f'{eid}: 줄 번호'
    assert 1 <= int(d['twist']) <= n and all(1 <= int(x) <= n for x in d.get('dictation', [])), f'{eid}: 반전·받아쓰기 줄 번호'
    exprs = [{'de': x['de'], 'easy': x.get('easy', ''), 'ko': x.get('ko', '')} for x in d['expressions']]
    flags = [x.strip() for x in row['flags'].split(',') if x.strip()]
    dest = OUT / region / row['island'] / f'{eid}.json'
    old = [Path(p) for p in glob.glob(str(OUT / f'R*/*/{eid}.json'))]
    free = any(json.load(open(p, encoding='utf-8')).get('free') is True for p in old)
    old_lemmas = {}
    if dest in old:
        old_lemmas = {t['num']: (t.get('es'), t.get('lemmas')) for t in json.load(open(dest, encoding='utf-8'))['turns']}
    ep = {'id': eid, 'region': region}
    if free:
        ep['free'] = True
    ep.update({
        'island': row['island'], 'kind': row['kind'], 'title': d['title'], 'emoji': row['emoji'], 'scene': scene_of(d['scene']),
        'speakers': {'A': '{name}', 'B': row['speaker_b']}, 'genders': {'B': row['gender_b']},
        'register': d['register'], 'twist': int(d['twist']), 'twist_type': row['twist_type'],
    })
    if d.get('series'):   # 서버 태그 — 앱이 회화 목록 맨 위 「필수」 줄로(12-14 uk, 편 id 는 코드에 두지 않음)
        ep['series'] = d['series']
    if 'duzen' in flags:
        ep['duzen'] = True
    ep.update({
        'flags': [x for x in flags if x != 'duzen'], 'purpose': [row['island']] + (['chat'] if row['kind'] == 'chat' else []), 'domain': [row['island']],
        'expressions': [x['de'] for x in exprs], 'expression_notes': exprs, 'dictation': [int(x) for x in d.get('dictation', [])],
        'level': LEVEL[region], 'turns': [],
    })
    for t in d['turns']:
        assert t['speaker'] in ('A', 'B') and t['es'].strip() and t['ko'].strip() and t.get('emotion') in EMOTIONS, f'{eid} {t["num"]}번'
        es = t['es'].strip()
        turn = {'num': t['num'], 'speaker': t['speaker'], 'es': es, 'rd': reading(es), 'ko': t['ko'].strip(),
                'note': note_of(es, exprs), 'tags': [], 'emotion': t['emotion']}
        if old_lemmas.get(t['num'], (None, None))[0] == es and old_lemmas[t['num']][1] is not None:
            turn['lemmas'] = old_lemmas[t['num']][1]   # 대사가 그대로면 lemmas 도 그대로(--no-lemmas 로 다시 돌려도 남는다)
        ep['turns'].append(turn)
    text = json.dumps(ep, ensure_ascii=False, indent=1) + '\n'
    assert not BANNED.search(text), f'{eid}: 작업 기록 칸·AI 이름이 남음'
    for p in old:
        if p != dest:
            p.unlink()   # 주제를 바꾼 편은 옛 자리에서 뺀다
    dest.parent.mkdir(parents=True, exist_ok=True)
    if not dest.exists() or dest.read_text(encoding='utf-8') != text:
        dest.write_text(text, encoding='utf-8')
    return region, row['island']


def main():
    rows = {r['id']: r for r in csv.DictReader(open(MAP, encoding='utf-8'), delimiter='\t')}
    only = [a for a in sys.argv[1:] if not a.startswith('--')]
    srcs = sorted(FINAL.glob('*.json'))
    if only:
        srcs = [s for s in srcs if s.stem in only]
        assert len(srcs) == len(set(only)), 'final/ 에 없는 편 id'
    miss = [s.stem for s in srcs if s.stem not in rows]
    if miss:
        sys.exit(f'app_map_de.tsv 에 없는 편: {" ".join(miss)}')
    count = {}
    for s in srcs:
        k = convert(s, rows[s.stem])
        count[k] = count.get(k, 0) + 1
    for (region, island), n in sorted(count.items()):
        print(f'  {region}/{island} {n}')
    print(f'편 {len(srcs)} → assets/data/dialogues')
    pub = (ROOT / 'pubspec.yaml').read_text(encoding='utf-8')
    lost = sorted({f'assets/data/dialogues/{r}/{i}/' for r, i in count} - set(re.findall(r'- (assets/data/dialogues/R\d/[a-z]+/)', pub)))
    if lost:   # 폴더가 pubspec 에 없으면 앱 묶음에 안 실린다
        sys.exit('pubspec.yaml assets 에 없는 폴더 — 적고 다시: ' + ' '.join(lost))
    if '--no-lemmas' not in sys.argv:
        py = os.path.expanduser('~/.venvs/de/bin/python')
        if not os.path.exists(py):
            sys.exit('lemmas 를 못 채움 — ~/.venvs/de (spaCy) 가 없음. tools/add_lemmas.py 머리말 참고')
        subprocess.run([py, str(ROOT / 'tools/add_lemmas.py')] + [s.stem for s in srcs], check=True, cwd=ROOT)   # 새 편만 — 옛 편의 lemmas 는 건드리지 않는다


if __name__ == '__main__':
    main()
