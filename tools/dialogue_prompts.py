#!/usr/bin/env python3
"""새 회화의 편별 요청문을 만든다 — data/drafts/dialogue/prompts/<편id>.md

  python3 tools/dialogue_prompts.py            전부 다시 만듦
  python3 tools/dialogue_prompts.py l1_n01 …   그 편만 화면에 출력

편 계획 = data/drafts/dialogue/plan_de.tsv (id·level·lines·who·where·hook)
넣을 낱말 = data/freq/words_todo_de.json (tools/freq/progress_de.py 가 내보냄 — 레벨마다 아직 못 만난 학습 낱말, 순위순)
규칙 = docs/DIALOGUE_PROMPT_de.md (작가가 방 첫 메시지로 한 번 읽음). 요청문은 짧게 — 누가 어디서 · 줄 수 · 재미 · 넣을 낱말.
편당 낱말 수는 L1 6 · L2 9 · L3 14 (그보다 많으면 앞뒤가 안 맞는 편이 늘어난다).
"""
import csv, json, sys
from pathlib import Path
ROOT = Path(__file__).resolve().parent.parent
PER = {'L1': 6, 'L2': 9, 'L3': 14}
FORM = {'L1': '짧은 채팅', 'L2': '긴 채팅·대화', 'L3': '장면 회화'}
RULES = 'https://raw.githubusercontent.com/talkverselab/talkverse-de/master/docs/DIALOGUE_PROMPT_de.md'


def build():
    todo = json.load(open(ROOT / 'data/freq/words_todo_de.json', encoding='utf-8'))
    plan = list(csv.DictReader(open(ROOT / 'data/drafts/dialogue/plan_de.tsv', encoding='utf-8'), delimiter='\t'))
    at = {l: 0 for l in PER}; out = {}
    for e in plan:
        l = e['level']; ws = todo[l][at[l]:at[l] + PER[l]]; at[l] += PER[l]
        words = ' · '.join(f"{x['w']}({x['ko']})" if x['ko'] else x['w'] for x in ws)
        sie = '(Sie)' in e['who']; who = e['who'].replace('(Sie)', '')
        out[e['id']] = (f"[DE-{e['id']}] {l} {FORM[l]} {e['lines']}줄 — 규칙은 처음 읽은 그대로({RULES}).\n"
                        f"누가 어디서: 학습자 {{name}} 와 {who} — {e['where']}. 말투 {'Sie(존댓말)' if sie else 'du(반말)'}.\n"
                        f"재미: 회화 공부가 재밌도록 반전이나 심쿵 포인트 한 번 — 실마리 「{e['hook']}」(더 좋은 것이 떠오르면 바꿔도 됨).\n"
                        f"넣을 낱말(원형, 어색하면 빼고 끝에 적기): {words}\n")
    return out, {l: (at[l], len(todo[l])) for l in PER}


if __name__ == '__main__':
    out, used = build()
    if sys.argv[1:]:
        for i in sys.argv[1:]: print(out[i])
    else:
        d = ROOT / 'data/drafts/dialogue/prompts'; d.mkdir(parents=True, exist_ok=True)
        for f in d.glob('*.md'): f.unlink()
        for i, t in out.items(): (d / f'{i}.md').write_text(t, encoding='utf-8')
        print(len(out), '편 |', ' · '.join(f'{l} 낱말 {a}/{b}' for l, (a, b) in used.items()))
