#!/usr/bin/env python3
"""뜻풀이 번역을 번호로 주고받는 도우미 — 키(한국어 원문)를 타이핑하다 틀리거나 줄이 밀리지 않게.

  python3 tools/i18n/num_content.py show c3 <작업폴더>        # <작업폴더>/c3.in.txt : 번호 · 한국어 · 독일어 · (영어)
  python3 tools/i18n/num_content.py merge en c3 <번호JSON>    # {"1": "번역", …} → data/i18n/content_tr/en/c3.json
"""
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
I18N = ROOT / 'data/i18n'


def rows(chunk):
    return json.loads((I18N / f'content_chunks/{chunk}.json').read_text(encoding='utf-8'))


def main():
    cmd = sys.argv[1]
    if cmd == 'show':
        chunk, work = sys.argv[2], Path(sys.argv[3])
        work.mkdir(parents=True, exist_ok=True)
        one = lambda s: s.replace('\n', '\\n')
        out = [f'{i}\t{one(r["ko"])}\t{one(r.get("de", ""))}' + (f'\t(en: {r["en"]})' if r.get('en') else '') for i, r in enumerate(rows(chunk), 1)]
        f = work / f'{chunk}.in.txt'
        f.write_text('\n'.join(out) + '\n', encoding='utf-8')
        print(f'{f} · {len(out)}줄')
    elif cmd == 'merge':
        code, chunk, src = sys.argv[2], sys.argv[3], Path(sys.argv[4])
        tr = json.loads(src.read_text(encoding='utf-8'))
        R = rows(chunk)
        want = {str(i) for i in range(1, len(R) + 1)}
        if set(tr) != want:
            sys.exit(f'번호가 맞지 않음: 빠짐 {sorted(want - set(tr), key=int)[:8]} · 남음 {sorted(set(tr) - want)[:8]}')
        out = I18N / f'content_tr/{code}/{chunk}.json'
        out.parent.mkdir(parents=True, exist_ok=True)
        out.write_text(json.dumps({r['ko']: tr[str(i)] for i, r in enumerate(R, 1)}, ensure_ascii=False, indent=0) + '\n', encoding='utf-8')
        print(f'{out.relative_to(ROOT)} · {len(R)}')
    else:
        sys.exit(__doc__)


if __name__ == '__main__':
    main()
