#!/usr/bin/env python3
"""편 JSON 을 한 편씩 GB10 의 젬마에 보내 줄마다 바꿔 말한 문장 2개를 받는다 → data/drafts/dialogue/para_raw/<편id>.json

  python3 tools/dialogue_paraphrase.py            아직 안 받은 편 전부(한 번에 한 편, 차례로)
  python3 tools/dialogue_paraphrase.py l1_n01 …   그 편만
서버는 전 세션이 한 줄로 쓴다 — 동시에 여러 개 보내지 않는다. 제한 시간 30분, 실패하면 5분 뒤 다시(편당 3번까지).
받은 것은 검토 전 원본이다. 검토·통과분은 tools/dialogue_para_check.py.
"""
import json, re, sys, time, urllib.request
from pathlib import Path
ROOT = Path(__file__).resolve().parent.parent
D = ROOT / 'data/drafts/dialogue'
URL = 'http://100.84.94.23:11434/api/chat'
LV = {'L1': 'A1–A2, kurze Chatnachrichten, höchstens zehn Wörter', 'L2': 'A2, Chat oder Gespräch, höchstens vierzehn Wörter', 'L3': 'A2–B1, Alltagsgespräch, höchstens achtzehn Wörter'}


def ask(d):
    lines = '\n'.join(f'{t["num"]} {d["speakers"][t["speaker"]]}: {t["es"]}' for t in d['turns'])
    keep = '; '.join(f'„{x["de"]}“' for x in d['expressions'])
    reg = 'Sie (höflich)' if d['register'] == 'polite' else 'du (locker)'
    p = (f'Hier ist ein kurzer deutscher Dialog aus einer Sprachlern-App. Niveau: {LV[d["level"]]}. Anrede: {reg}.\n\n{lines}\n\n'
         'Schreibe zu JEDER Zeile zwei andere Formulierungen (Paraphrasen), die in dieser Situation dasselbe bedeuten und die eine Person in Deutschland wirklich so sagen würde.\n'
         'Regeln: gleiche Bedeutung, gleiche Anrede (du bleibt du, Sie bleibt Sie), gleiches Niveau und ungefähr gleiche Länge, natürliche gesprochene Sprache, korrekte Grammatik und Rechtschreibung, '
         'nur Deutsch. Der Platzhalter {name} bleibt genau so stehen. Die zwei Paraphrasen sollen sich vom Original und voneinander unterscheiden.\n'
         + (f'Wichtig: Diese festen Ausdrücke sollen wörtlich erhalten bleiben, wo sie im Original stehen: {keep}. '
            f'Diese Lernwörter (Grundform) sollen ebenfalls in ihrer Zeile bleiben und NICHT durch Synonyme ersetzt werden: {", ".join(d["words"])}. Ändere den Rest des Satzes.\n' if keep else '')
         + 'Keine Umgangssprache, die schwerer ist als das Original (kein „k.o.“, „Kein Ding“).\n'
         'Antworte NUR mit JSON in dieser Form, ohne Erklärung: {"1": ["…", "…"], "2": ["…", "…"], …} — ein Eintrag pro Zeilennummer.')
    body = json.dumps({'model': 'gemma4:31b-it-qat', 'stream': False, 'think': False, 'options': {'temperature': 0.7, 'num_ctx': 4096},
                       'messages': [{'role': 'user', 'content': p}]}).encode()
    r = json.load(urllib.request.urlopen(urllib.request.Request(URL, body, {'Content-Type': 'application/json'}), timeout=1800))
    t = r['message']['content']; m = re.search(r'\{.*\}', t, re.S)
    j = json.loads(m.group(0))
    out = {str(x['num']): [s for s in j.get(str(x['num']), []) if isinstance(s, str)] for x in d['turns']}
    if sum(len(v) for v in out.values()) < len(d['turns']): raise ValueError('답이 비었음')
    return out, r.get('total_duration', 0) / 1e9


if __name__ == '__main__':
    (D / 'para_raw').mkdir(exist_ok=True)
    todo = lambda: sorted(p.stem for p in (D / 'json').glob('*.json') if not (D / 'para_raw' / p.name).exists())
    ids = sys.argv[1:] or todo(); failed = set()
    while ids:
        i = ids.pop(0)
        d = json.load(open(D / 'json' / f'{i}.json', encoding='utf-8'))
        for k in range(3):
            try:
                t0 = time.time(); out, dur = ask(d)
                (D / 'para_raw' / f'{i}.json').write_text(json.dumps({'id': i, 'model': 'gemma4:31b-it-qat', 'para': out}, ensure_ascii=False, indent=1) + '\n', encoding='utf-8')
                print(f'{time.strftime("%H:%M")} {i} 받음 — 기다림 포함 {time.time() - t0:.0f}초(모델 {dur:.0f}초)', flush=True); break
            except Exception as e:
                print(f'{time.strftime("%H:%M")} {i} 실패 {k + 1}/3: {type(e).__name__} {str(e)[:120]}', flush=True)
                if k < 2: time.sleep(300)
                else: failed.add(i)
        if not ids and not sys.argv[1:]: ids = [x for x in todo() if x not in failed]   # 그동안 새로 생긴 편
    print('끝', flush=True)
