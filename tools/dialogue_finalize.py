#!/usr/bin/env python3
"""새 회화 밑글을 그대로 본문으로 확정한다(12-03 사용자 「바꿔쓰기 모델을 돌리지 말고 우리 것으로 그냥 써」).

data/drafts/dialogue/json/<편>.json → final/<편>.json. 줄마다 src='base'.
이미 final 이 있는 편(바꿔쓰기를 거쳐 확정한 편)은 건드리지 않는다.
쓰기: python3 tools/dialogue_finalize.py [--dry]
"""
import json, sys
from pathlib import Path
D = Path(__file__).resolve().parent.parent / 'data/drafts/dialogue'
dry = '--dry' in sys.argv
new = kept = 0
for p in sorted((D / 'json').glob('l[123]_n*.json')):
    out = D / 'final' / p.name
    if out.exists() and any(t.get('src') != 'base' for t in json.load(open(out, encoding='utf-8'))['turns']):
        kept += 1
        continue
    d = json.load(open(p, encoding='utf-8'))
    d.pop('dropped', None)
    d['written_by'] = 'c'   # 밑글 그대로(바꿔쓰기 모델을 거친 편은 cg)
    for t in d['turns']:
        t['src'] = 'base'
    if not dry:
        out.write_text(json.dumps(d, ensure_ascii=False, indent=1) + '\n', encoding='utf-8')
    new += 1
print(f'밑글 확정 {new}편 · 바꿔쓰기 확정 그대로 {kept}편')
