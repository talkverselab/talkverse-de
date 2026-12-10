#!/usr/bin/env python3
"""뜻풀이 번역 원고 검사(번역 담당이 끝낼 때 돌린다) — data/i18n/content_tr/<코드>/*.json 을 원본 data/i18n/content_src/*.json 과 견준다.

  python3 tools/i18n/check_content.py            # content_tr/ 의 전부
  python3 tools/i18n/check_content.py en         # 고른 언어만
  python3 tools/i18n/check_content.py en c3      # 그 언어의 한 묶음만(data/i18n/content_chunks/c3.json 과 견줌)

본다: JSON 이 열리는지 · 키 집합이 원본과 같은지 · 자리표({name}·{조각|번호} 의 번호)가 원문과 같은지 · 번역에 한글이 남았는지(빈 값 제외).
어긋난 것이 있으면 종료 코드 1.
"""
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
I18N = ROOT / 'data/i18n'
HAN = re.compile('[가-힣ㄱ-ㅎㅏ-ㅣ]')
PH = re.compile(r'\{[^{}]*\}')


def ph_key(x):
    return '|' + x.rsplit('|', 1)[1] if '|' in x else x


def phs(s):
    return sorted(map(ph_key, PH.findall(s)))


def kos(paths):
    return {r['ko'] for p in paths for r in json.loads(p.read_text(encoding='utf-8'))}


def main():
    args = sys.argv[1:]
    chunk = args[1] if len(args) > 1 else None
    tr_dir = I18N / 'content_tr'
    codes = args[:1] or sorted(d.name for d in tr_dir.iterdir() if d.is_dir()) if tr_dir.exists() or args else []
    want = kos([I18N / f'content_chunks/{chunk}.json']) if chunk else kos(sorted((I18N / 'content_src').glob('*.json')))
    fail = not codes
    if not codes: print('번역 원고 없음 — data/i18n/content_tr/<코드>/')
    for code in codes:
        got, errs = {}, []
        files = [tr_dir / code / f'{chunk}.json'] if chunk else [p for p in sorted((tr_dir / code).glob('*.json')) if p.name not in ('word_extra.json', 'word_homonym.json', 'line_extra.json')]
        for p in files:
            try:
                d = json.loads(p.read_text(encoding='utf-8'))
                if not isinstance(d, dict) or not all(isinstance(v, str) for v in d.values()): raise ValueError('{한국어: 번역} 꼴이 아님')
            except Exception as e:
                errs.append(f'{p.name} 열지 못함: {e}'); continue
            got.update(d)
        miss, extra = want - set(got), set(got) - want
        if miss: errs.append(f'빠진 키 {len(miss)} (예: {sorted(miss)[0]!r})')
        if extra: errs.append(f'원본에 없는 키 {len(extra)} (예: {sorted(extra)[0]!r})')
        done = blank = 0
        for k, v in got.items():
            if k not in want: continue
            if not v: blank += 1; continue
            done += 1
            if phs(k) != phs(v): errs.append(f'자리표 다름 {k!r} → {v!r}')
            if HAN.search(PH.sub('', v)): errs.append(f'한글 남음 {k!r} → {v!r}')
        print(f'{code}{" " + chunk if chunk else ""}: 번역 {done}/{len(want)} · 빈 값 {blank} · ' + ('검사 통과' if not errs else f'어긋남 {len(errs)}'))
        for e in errs[:12]: print('   ', e)
        fail = fail or bool(errs)
    sys.exit(1 if fail else 0)


if __name__ == '__main__':
    main()
