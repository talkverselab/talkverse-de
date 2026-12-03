#!/usr/bin/env python3
"""번역 원고 검사(번역 담당이 끝낼 때 돌린다) — data/i18n/tr/<코드>.json 을 원본 data/i18n/ui_src.json 과 견준다.

  python3 tools/i18n/check_tr.py            # tr/ 의 전부
  python3 tools/i18n/check_tr.py en ja      # 고른 언어만

본다: JSON 이 열리는지 · s·t 키가 원본과 같은 집합인지 · 자리표({0}…)가 원문과 같은지 · 번역에 한글이 남았는지(빈 값 제외).
어긋난 것이 있으면 종료 코드 1.
"""
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
HAN = re.compile('[가-힣]')
PH = re.compile(r'\{\d+\}')


def main():
    src = json.loads((ROOT / 'data/i18n/ui_src.json').read_text(encoding='utf-8'))
    codes = sys.argv[1:] or sorted(p.stem for p in (ROOT / 'data/i18n/tr').glob('*.json'))
    fail = False
    for code in codes:
        p = ROOT / f'data/i18n/tr/{code}.json'
        try:
            d = json.loads(p.read_text(encoding='utf-8'))
        except Exception as e:
            print(f'{code}: 열지 못함 {e}'); fail = True; continue
        done = blank = 0
        errs = []
        for part in ('s', 't'):
            want, got = set(src[part]), d.get(part, {})
            miss, extra = want - set(got), set(got) - want
            if miss: errs.append(f'{part} 빠진 키 {len(miss)} (예: {sorted(miss)[0]!r})')
            if extra: errs.append(f'{part} 원본에 없는 키 {len(extra)} (예: {sorted(extra)[0]!r})')
            for k, v in got.items():
                if k not in want: continue
                if not v: blank += 1; continue
                done += 1
                if sorted(PH.findall(k)) != sorted(PH.findall(v)): errs.append(f'자리표 다름 {k!r} → {v!r}')
                if HAN.search(v): errs.append(f'한글 남음 {k!r} → {v!r}')
        print(f'{code}: 번역 {done} · 빈 값 {blank} · ' + ('검사 통과' if not errs else f'어긋남 {len(errs)}'))
        for e in errs[:12]: print('   ', e)
        fail = fail or bool(errs)
    sys.exit(1 if fail else 0)


if __name__ == '__main__':
    main()
