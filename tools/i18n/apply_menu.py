#!/usr/bin/env python3
"""uk 의 화면 문구 번역표(~/talkverse/_shared/menu/)를 번역 원고 data/i18n/tr/<코드>.json 에 반영한다.

  python3 tools/i18n/apply_menu.py          # 바뀔 수만 본다
  python3 tools/i18n/apply_menu.py --write  # 쓴다 → 이어서 check_tr.py · pack_ui.py

차례 = shared/<코드>.json → app/de_el/<코드>.json(나중 것이 이긴다). 원문이 같은 문구만 바꾼다.
값이 "" 인 문구(일부러 비움), 자리표가 원문과 다르거나 한글이 남은 표 값은 바꾸지 않고 지금 번역을 둔다.
"""
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
MENU = Path.home() / 'talkverse/_shared/menu'
HAN = re.compile('[가-힣]')
PH = re.compile(r'\{\d+\}')
# 같은 한국어라도 이 앱에서 뜻이 달라 표를 따르지 않는 문구(uk 에 알림): 「대상어」=배우는 말(표 en·ja 는 문법의 목적어), 「최상급」=가장 높은 난이도(표는 문법의 최상급)
KEEP = {'대상어', '최상급'}


def main():
    write = '--write' in sys.argv
    for p in sorted((ROOT / 'data/i18n/tr').glob('*.json')):
        code = p.stem
        table = {}
        for f in (MENU / f'shared/{code}.json', MENU / f'app/de_el/{code}.json'):
            if f.exists(): table.update(json.loads(f.read_text(encoding='utf-8')))
        if not table: continue
        text = p.read_text(encoding='utf-8')
        d = json.loads(text)
        n, bad = 0, []
        for part in ('s', 't'):
            for k, old in d.get(part, {}).items():
                v = table.get(k)
                if not v or v == old or k in KEEP: continue
                if sorted(PH.findall(k)) != sorted(PH.findall(v)) or HAN.search(v):
                    bad.append(k); continue
                d[part][k] = v
                n += 1
        print(f'{code}: 바꿈 {n} · 표 값이 어긋나 둔 것 {len(bad)}' + (f' (예: {bad[:3]})' if bad else ''))
        if write and n:
            m = re.search(r'\n( +)"', text)
            p.write_text(json.dumps(d, ensure_ascii=False, indent=len(m[1]) if m else None) + '\n', encoding='utf-8')


if __name__ == '__main__':
    main()
