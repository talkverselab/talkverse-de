#!/usr/bin/env python3
"""무료로 여는 회화 편에 `"free": true` 를 붙인다(편 파일 assets/data/dialogues/R*/<주제>/<편>.json).

  python3 tools/free_episodes_de.py          # 무엇이 무료가 되는지만 본다(파일은 안 고침)
  python3 tools/free_episodes_de.py --write  # 편 파일에 적는다 → 이어서 python3 tools/usage_catalog_de.py

규칙(2026-12-02 사용자 「L0 L1(반)은 무료, L2 L3 L4 는 5개씩만」 — 베트남어앱 12d7987 과 같은 방식, 독일어 적용은 12-03):
  R0(왕초보, L1 앞)  전부
  R1(화면 L1)        앞에서 절반(올림 없이 편 수 // 2)
  R2·R3·R4·R5        앞에서 다섯 편씩(다섯 편이 안 되면 전부)
「앞에서」 = 회화 목록이 보여 주는 차례: 주제 차례(lib/services/dialogue_service.dart 의 topics) → 파일 이름 순.
편이 늘어도 이미 무료인 편은 무료로 둔다(2026-12-03 새 회화 110편) — 지금 무료인 편을 먼저 세고, 모자라는 만큼만 앞에서 채운다
(넘치면 앞에서부터 남긴다). 그래서 무료 편이 꼭 목록 맨 앞은 아니다. 처음부터 「앞에서」로 다시 정하려면 --reset.
앱은 편의 free 만 본다(CurriculumService.dialogueFree) — 편 파일은 서버 원고(tools/script_publish.py)로도 나가므로 새 빌드 없이 바꿀 수 있다.
다른 편을 열고 싶으면 PICK 에 편 id 를 적는다(그 단계는 규칙 대신 적은 편만 연다)."""
import glob
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
TOPICS = ['survival', 'friends', 'love', 'life', 'travel', 'culture', 'work', 'study']   # dialogue_service.dart topics 와 같은 차례
RULE = {'R0': None, 'R1': 'half', 'R2': 5, 'R3': 5, 'R4': 5, 'R5': 5}                      # None = 전부
PICK = {}   # 예: {'R2': ['r2_love_c1', …]} — 손으로 고를 때만

FREE_LINE = re.compile(r'^ "free": (true|false),\n', re.M)


def plan():
    by, now = {}, set()   # now = 지금 무료인 편
    for f in sorted(glob.glob(str(ROOT / 'assets/data/dialogues/R[0-5]/*/*.json'))):
        e = json.load(open(f, encoding='utf-8'))
        topic = e.get('island') or e.get('topic') or Path(f).parent.name
        by.setdefault(e.get('region') or Path(f).parents[1].name, []).append((TOPICS.index(topic) if topic in TOPICS else 99, f, e['id']))
        if e.get('free') is True and '--reset' not in sys.argv:
            now.add(e['id'])
    free = {}
    for region, eps in sorted(by.items()):
        eps.sort()
        rule = RULE[region]
        if region in PICK:
            ids = set(PICK[region]); assert ids <= {i for _, _, i in eps}, f'{region}: PICK 에 없는 편'
        else:
            n = len(eps) if rule is None else len(eps) // 2 if rule == 'half' else rule
            order = [i for _, _, i in eps]
            ids = set([i for i in order if i in now][:n])           # 이미 무료인 편 먼저
            ids |= set([i for i in order if i not in ids][:n - len(ids)])   # 모자라면 앞에서 채움
        for _, f, i in eps:
            free[f] = (region, i, i in ids)
    return free


def main():
    free = plan()
    write = '--write' in sys.argv
    count = {}
    for f, (region, i, on) in free.items():
        c = count.setdefault(region, [0, 0]); c[0] += on; c[1] += 1
        if on:
            print(f'  무료 {region} {i}')
        if not write:
            continue
        s = open(f, encoding='utf-8').read()
        t = FREE_LINE.sub('', s)
        if on:
            t, k = re.subn(r'^( "region": "[^"\n]*",\n)', r'\1 "free": true,\n', t, count=1, flags=re.M)
            assert k == 1, f'{f}: region 줄이 없음'
        json.loads(t)
        if t != s:
            open(f, 'w', encoding='utf-8').write(t)
    print(' · '.join(f'{r} {a}/{b}' for r, (a, b) in sorted(count.items())), '— 무료', sum(a for a, _ in count.values()), '/ 모두', sum(b for _, b in count.values()),
          '' if write else '(보기만 — 적으려면 --write)')


if __name__ == '__main__':
    main()
