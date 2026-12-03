#!/usr/bin/env python3
"""학습 자료 뜻풀이 뽑기 — 학습 자료의 한국어 뜻풀이·설명을 번역 원본 `data/i18n/content_src/<갈래>.json` 으로.

  python3 tools/i18n/extract_content.py

· 갈래 차례 = L0 문장 → 문법 → 언어감각 → 낱말(절벽 단어표·주제 단어) → 알파벳 → 단계 이름 → 회화. 앞 갈래에 나온 문장은 뒤 갈래에서 뺀다.
· 한글 독음(rd·reading)·도구 메모(_meta)·낱말 칩(lemmas)·앱이 읽지 않는 칸(level·description)은 뽑지 않는다.
· **한글 독음과 글자가 똑같은 뜻풀이는 뺀다**(「말」= mal 의 독음이자 낱말 뜻) — 앱의 번역 표는 문장 하나에 번역 하나라서,
  넣으면 독음 자리에도 번역이 나온다. 뺀 것은 한국어로 남고 data/i18n/content_skipped.json 에 적는다.
· 항목 = {"ko": 한국어, "de": 같은 칸의 독일어(있으면 — 번역할 때 뜻을 잡는 데 쓴다), "en": 단어표의 영어 뜻(낱말만)}.
· 알파벳 갈래 = 코드(lib/services/de_phonetics.dart)에 든 소리 설명 — tools/i18n/extract_ui.py 가 따로 모아 둔
  data/i18n/ui_src_later.json 에서 가져온다(먼저 extract_ui.py 를 돌릴 것). 한글로 적은 소리 이름표(낱자의 독음 ko·글자 이름 nameKo·
  비슷한 한국어 소리 korSim·모음 그림의 한국어 점)는 독음이라 뺀다. 예시 낱말의 뜻은 단어표와 같아 낱말 갈래에 들어간다.
· 번역 담당이 읽는 파일 = data/i18n/content_chunks/c<번호>.json(같은 항목을 차례대로 나눈 것, 커밋하지 않는다).
· 번역 원고 data/i18n/content_tr/<코드>/c<번호>.json {한국어: 번역} → tools/i18n/check_content.py 검사 → tools/i18n/pack_content.py 가 서버 묶음으로.
"""
import csv
import glob
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
DATA = ROOT / 'assets/data'
HAN = re.compile('[가-힣]')
LAT = re.compile('[a-zA-ZäöüÄÖÜß]')
SKIP = {'rd', 'reading', '_meta', 'lemmas', 'level', 'description', 'kpi', 'characters', 'x'}
CTX = ('es', 'de', 'tl', 'tx', 'word', 'key')
CHUNK_CHARS, CHUNK_ROWS = 9000, 700


def walk(o, out):
    if isinstance(o, dict):
        ctx = next((o[k] for k in CTX if isinstance(o.get(k), str) and LAT.search(o[k]) and not HAN.search(o[k])), '')
        for k, v in o.items():
            if k in SKIP: continue
            if isinstance(v, str):
                if HAN.search(v): out.append((v, ctx, ''))
            else:
                walk(v, out)
    elif isinstance(o, list):
        for v in o:
            if isinstance(v, str):
                if HAN.search(v): out.append((v, '', ''))
            else:
                walk(v, out)


def from_json(*pats):
    out = []
    for pat in pats:
        for p in sorted(glob.glob(str(ROOT / pat), recursive=True)):
            walk(json.loads(Path(p).read_text(encoding='utf-8')), out)
    return out


def cliff_rows():
    with open(DATA / 'freq/lang_de_top.csv', encoding='utf-8', newline='') as f:
        return list(csv.DictReader(f))


def cliff():
    # 가르치지 않는 줄(ex 가 있는 줄)은 앱에 나오지 않는다
    out = [(r['ko'], r['word'], r.get('en', '')) for r in cliff_rows() if HAN.search(r['ko']) and not r.get('ex')]
    return out + from_json('assets/data/freq/conv_words_de.json')


def alphabet():
    later = json.loads((ROOT / 'data/i18n/ui_src_later.json').read_text(encoding='utf-8'))['s']
    src = (ROOT / 'lib/services/de_phonetics.dart').read_text(encoding='utf-8')
    q = r"""(?:'((?:[^'\\]|\\.)*)'|"((?:[^"\\]|\\.)*)")"""
    labels = set()
    for m in re.finditer(r'\b(?:ko|nameKo|korSim): ' + q, src): labels.add(m[1] if m[1] is not None else m[2])
    for m in re.finditer(r'const _k\w+ = VowelPoint\([^)]*?, ' + q + r'\)', src): labels.add(m[1] if m[1] is not None else m[2])
    return [(s, '', '') for s in later if s not in labels]


def readings():
    """앱에 나오는 한글 독음 전부 — 뜻풀이와 글자가 같으면 그 뜻풀이는 번역하지 않는다."""
    out = {r['reading'] for r in cliff_rows()}

    def w(o):
        if isinstance(o, dict):
            for k, v in o.items():
                if k in ('rd', 'reading') and isinstance(v, str): out.add(v)
                elif k == 'lemmas': out.update(x[2] for x in v if isinstance(x, list) and len(x) > 2)
                else: w(v)
        elif isinstance(o, list):
            for v in o: w(v)
    for p in glob.glob(str(DATA / '**/*.json'), recursive=True):
        if '/i18n/' not in p: w(json.loads(Path(p).read_text(encoding='utf-8')))
    for m in re.finditer(r"DeExample\('(?:[^'\\]|\\.)*',\s*'((?:[^'\\]|\\.)*)'", (ROOT / 'lib/services/de_phonetics.dart').read_text(encoding='utf-8')):
        out.add(m[1])
    return out


AREAS = [
    ('sentences', lambda: from_json('assets/data/sentences/*.json')),
    ('grammar', lambda: from_json('assets/data/grammar/lesson*.json')),
    ('sense', lambda: from_json('assets/data/grammar/sense_course.json')),
    ('cliff', cliff),
    ('words', lambda: from_json('assets/data/vocab/*.json')),
    ('alphabet', alphabet),
    ('curriculum_de', lambda: from_json('assets/curriculum_de.json')),
    ('dialogues', lambda: from_json('assets/data/dialogues/R[0-5]/*/*.json', 'assets/data/dialogues/L1.json')),
]


def main():
    seen, dst, allrows = set(), ROOT / 'data/i18n/content_src', []
    rds, skipped = readings(), set()
    dst.mkdir(parents=True, exist_ok=True)
    for old in dst.glob('*.json'): old.unlink()
    for name, get in AREAS:
        rows = []
        for ko, de, en in get():
            if ko in seen: continue
            if ko in rds:
                skipped.add(ko); continue
            seen.add(ko)
            row = {'ko': ko}
            if de: row['de'] = de
            if en: row['en'] = en
            rows.append(row)
        (dst / f'{name}.json').write_text(json.dumps(rows, ensure_ascii=False, indent=0) + '\n', encoding='utf-8')
        allrows += rows
        print(f'{name}: {len(rows)}문장 · {sum(len(r["ko"]) for r in rows):,}글자 · 독일어 짝 {sum("de" in r for r in rows)}')
    (ROOT / 'data/i18n/content_skipped.json').write_text(json.dumps(sorted(skipped), ensure_ascii=False, indent=0) + '\n', encoding='utf-8')
    print(f'독음과 글자가 같아 뺀 뜻풀이 {len(skipped)}개 → data/i18n/content_skipped.json')
    # 번역 담당용 묶음 — 차례대로, 한 묶음이 너무 크지 않게
    cdir = ROOT / 'data/i18n/content_chunks'
    cdir.mkdir(parents=True, exist_ok=True)
    for old in cdir.glob('c*.json'): old.unlink()
    chunks, cur, n = [], [], 0
    for r in allrows:
        if cur and (n + len(r['ko']) > CHUNK_CHARS or len(cur) >= CHUNK_ROWS):
            chunks.append(cur); cur, n = [], 0
        cur.append(r); n += len(r['ko'])
    if cur: chunks.append(cur)
    for i, c in enumerate(chunks, 1):
        (cdir / f'c{i}.json').write_text(json.dumps(c, ensure_ascii=False, indent=0) + '\n', encoding='utf-8')
    print(f'모두 {len(allrows)}문장 · {sum(len(r["ko"]) for r in allrows):,}글자 → 묶음 {len(chunks)}개 ({cdir.relative_to(ROOT)}/c1…c{len(chunks)}.json)')


if __name__ == '__main__':
    main()
