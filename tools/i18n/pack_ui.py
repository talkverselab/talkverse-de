#!/usr/bin/env python3
"""화면 문구 번역 묶음 만들기 — data/i18n/tr/<코드>.json(번역 원고) → assets/data/i18n/<코드>.json(앱·서버 원고).

  python3 tools/i18n/pack_ui.py          # 검사하고 묶음을 쓴다

검사: 원본(data/i18n/ui_src.json)에 없는 키는 버리고, 자리표({0}…)가 원문과 다른 문장·틀과 한글이 남은 번역은 빼고 알린다(앱에서는 한국어로 나온다).
묶음 형식 {"s": {한국어: 번역}, "t": [[한국어 틀, 번역 틀]]} — 틀은 긴 것부터(먼저 맞는 것을 쓴다).
이 앱은 가르치는 말인 독일어(de)를 화면 언어로 내지 않는다 — tr/de.json 이 있어도 묶지 않는다.
새 문구가 생기면 tools/i18n/extract_ui.py → 빠진 키만 번역해 tr/<코드>.json 에 더함 → 이 도구 → tools/script_publish.py --publish.
"""
import glob
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
HAN = re.compile('[가-힣]')
PH = re.compile(r'\{\d+\}')
CODES = ['en', 'ja', 'zh-Hant', 'th', 'vi', 'id', 'ms', 'fil', 'my', 'km', 'lo', 'hi', 'uz', 'kk', 'mn', 'es', 'pt', 'fr', 'it', 'nl', 'zh-Hans', 'ru', 'tr', 'pl', 'hu', 'el', 'ar', 'fa']


def main():
    src = json.loads((ROOT / 'data/i18n/ui_src.json').read_text(encoding='utf-8'))
    S, T = set(src['s']), set(src['t'])
    out_dir = ROOT / 'assets/data/i18n'
    out_dir.mkdir(parents=True, exist_ok=True)
    seen = set()
    for p in sorted(glob.glob(str(ROOT / 'data/i18n/tr/*.json'))):
        code = Path(p).stem
        if code not in CODES:
            print(f'{code}: 화면 언어 목록에 없음 — 건너뜀')
            continue
        seen.add(code)
        d = json.loads(Path(p).read_text(encoding='utf-8'))
        s, bad_s, han = {}, 0, 0
        for k, v in d.get('s', {}).items():
            if k not in S or not v or v == k: continue
            if HAN.search(v):
                han += 1; continue
            if sorted(PH.findall(k)) != sorted(PH.findall(v)):
                bad_s += 1; continue
            s[k] = v
        t, bad = [], 0
        for k, v in d.get('t', {}).items():
            if k not in T or not v: continue
            if sorted(PH.findall(k)) != sorted(PH.findall(v)) or HAN.search(v):
                bad += 1; continue
            t.append([k, v])
        t.sort(key=lambda x: -len(PH.sub('', x[0])))
        (out_dir / f'{code}.json').write_text(json.dumps({'s': s, 't': t}, ensure_ascii=False, separators=(',', ':')) + '\n', encoding='utf-8')
        print(f'{code}: 문장 {len(s)}/{len(S)} · 틀 {len(t)}/{len(T)} · 자리표 달라 뺀 문장 {bad_s}·틀 {bad} · 한글 남아 뺀 문장 {han}')
    rest = [c for c in CODES if c not in seen]
    if rest: print('번역 원고 없음(앱에서 한국어로 나옴):', ' '.join(rest))


if __name__ == '__main__':
    main()
