#!/usr/bin/env python3
"""화면 열람 기록의 화면 목록을 tool/usage_catalog.json 으로 내보낸다(USAGE_LOG.md §앱 5 — 베트남어앱 tools/usage_catalog_vi.py 를 옮김, 2026-11-29).
  python3 tools/usage_catalog_de.py [빌드 번호]
화면 ID 와 tier 는 앱과 같은 기준 — lib/services/usage.dart(ID) · curriculum_service.dart(잠금).
  회화: 편 id. 무료 = 편 파일에 `free` 가 붙은 편(R0 전부 · R1 절반 · R2~R5 다섯 편씩 — tools/free_episodes_de.py, 2026-12-03) + 옛 L1 이야기. 나머지 pro.
  언어감각: sense/<회 id>. 무료 = 앞에서 freeSenseLevels 급(빈 급 제외).
  문법 스텝: grammar/lesson<번호>. 무료 = 번호 순 앞에서 freeSteps 개.
  자주 쓰는 문장: l0/day<일차>(20문장씩). 무료.
회화·언어감각·문법이 늘거나 잠금 범위가 바뀌면 다시 내보내고 uk 세션에 알린다(올리기는 uk)."""
import glob, json, os, re, sys
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
A = f'{R}/assets/data'
J = lambda p: json.load(open(p, encoding='utf-8'))
cur = J(f'{R}/assets/curriculum_de.json')
pages = []
add = lambda page, tier, title: pages.append({'page': page, 'tier': tier, 'title': title})

for f in sorted(glob.glob(f'{A}/dialogues/*/*/*.json')):
    e = J(f)
    add(e['id'], 'free' if e.get('region') == 'L1' or e.get('free') is True else 'pro', e.get('title') or e['id'])   # 앱 CurriculumService.dialogueFree 와 같은 기준

levels = [l for l in J(f'{A}/grammar/sense_course.json')['levels'] if l.get('lessons')]
for i, lv in enumerate(levels):
    for ls in lv['lessons']:
        add(f"sense/{ls['id']}", 'free' if i < cur.get('freeSenseLevels', 5) else 'pro', f"S{lv['id'][1:]} {ls.get('title', '')}".strip())

ls = sorted((J(f) for f in glob.glob(f'{A}/grammar/lesson*.json')), key=lambda x: int(x['lesson']))
for i, g in enumerate(ls):
    add(f"grammar/lesson{int(g['lesson'])}", 'free' if i < cur.get('freeSteps', 2) else 'pro', g.get('title', ''))

n = sum(len(s['sentences']) for s in J(f'{A}/sentences/de_l0_sentences.json')['sets'])
for d in range(1, -(-n // 20) + 1):
    add(f'l0/day{d}', 'free', f'L0 자주 쓰는 문장 {d}일차')

ok = re.compile(r'^[\w./:#-]{1,120}$', re.A)
bad = [p['page'] for p in pages if not ok.match(p['page'])]
assert not bad, bad
assert len({p['page'] for p in pages}) == len(pages), '겹치는 화면 ID'
out = {'pages': pages}
if len(sys.argv) > 1:
    out = {'build': int(sys.argv[1]), **out}
os.makedirs(f'{R}/tool', exist_ok=True)
json.dump(out, open(f'{R}/tool/usage_catalog.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
print('화면', len(pages), {t: sum(p['tier'] == t for p in pages) for t in ('free', 'pro')})
