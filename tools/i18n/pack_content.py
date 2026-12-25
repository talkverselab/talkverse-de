#!/usr/bin/env python3
"""학습 자료 뜻풀이 번역 원고 → 서버 묶음.

  python3 tools/i18n/pack_content.py          # build/i18n_content/<코드>.json + index.json 을 만들고 수를 본다(올리지 않는다)
  python3 tools/i18n/pack_content.py en ja    # 고른 언어만 묶는다(번역이 끝난 언어만 올릴 때 — 덜 된 언어는 빼고)

원고 = data/i18n/content_tr/<코드>/*.json {한국어: 번역}. 원본 = data/i18n/content_src/*.json(tools/i18n/extract_content.py).
앱(lib/core/ui_lang.dart)은 고른 언어의 묶음만 받아(ScriptSync.refreshContent) 화면 문구 묶음 위에 얹는다 — 화면 문구와 같은 키는 뺀다(화면 문구가 이긴다).
뺀다: 원본에 없는 키 · 빈 값 · 한글이 남은 번역 · 자리표({name}·{조각|번호}…)가 원문과 다른 번역 — 앱에서는 한국어로 나온다.
`{name}` 이 든 문장도 문장(s) 그대로 싣는다 — 이 앱은 이름을 넣기 전에 번역을 찾는다(LearnerPrefs.fill).
묶음 형식 {"s": {한국어: 번역}, "t": [], "c": {낱말 뜻: 번역}} — c 는 화면 문구·한글 독음과 글자가 같은 낱말 뜻(원고 word_extra.json + 화면 문구와 겹친 것). index.json = {코드: 묶음 sha1 앞 12자리} — 앱이 이것으로 새 묶음인지 안다.
올리기 = tools/script_publish.py --publish (서버 script/de/i18n_content/). 이 앱이 가르치는 독일어(de)는 묶지 않는다.
"""
import hashlib
import sys
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
HAN = re.compile('[가-힣ㄱ-ㅎㅏ-ㅣ]')
PH = re.compile(r'\{[^{}]*\}')
CODES = ['en', 'ja', 'zh-Hant', 'th', 'vi', 'id', 'ms', 'fil', 'my', 'km', 'lo', 'hi', 'uz', 'kk', 'mn', 'es', 'pt', 'fr', 'it', 'nl']


def ph_key(x):
    # {낱말|번호} 색칠 표시는 안의 낱말이 번역되므로 번호만 견준다
    return '|' + x.rsplit('|', 1)[1] if '|' in x else x


def phs(s):
    return sorted(map(ph_key, PH.findall(s)))


def source():
    return {r['ko'] for p in sorted((ROOT / 'data/i18n/content_src').glob('*.json')) for r in json.loads(p.read_text(encoding='utf-8'))}


def main():
    src = source()
    ui = set(json.loads((ROOT / 'data/i18n/ui_src.json').read_text(encoding='utf-8'))['s'])
    import csv
    words = {r['ko'] for r in csv.DictReader((ROOT / 'assets/data/freq/lang_de_top.csv').open(encoding='utf-8')) if r['ko'] and not r['ex']}
    words |= {'네'}  # 옛 낱말 뜻(12-26 에 「네/~잖아」로 바뀜) — 깔린 앱이 찾는 열쇠라 묶음에 남긴다
    out_dir = ROOT / 'build/i18n_content'
    out_dir.mkdir(parents=True, exist_ok=True)
    for old in out_dir.glob('*.json'): old.unlink()
    index = {}
    # 앱은 고른 언어 묶음 밑에 영어 묶음을 깔고 낱말 열쇠(「낱말<탭>뜻」)를 가장 먼저 찾는다 → 영어에만 있는 낱말 열쇠는 다른 언어 화면에 영어로 나온다(12-26).
    # 그래서 영어의 낱말 열쇠는 모든 언어에 그 언어 번역으로 채운다.
    en_keys = [k for k in json.loads((ROOT / 'data/i18n/content_tr/en/word_homonym.json').read_text(encoding='utf-8')) if '\t' in k]
    tr_dir = ROOT / 'data/i18n/content_tr'
    for d in sorted(tr_dir.iterdir()) if tr_dir.exists() else []:
        if not d.is_dir(): continue
        if sys.argv[1:] and d.name not in sys.argv[1:]: continue
        if d.name not in CODES:
            print(f'{d.name}: 화면 언어 목록에 없음 — 건너뜀'); continue
        s, c, empty, han, ph, extra = {}, {}, 0, 0, 0, 0
        for p in sorted(d.glob('*.json')):
            for ko, tr in json.loads(p.read_text(encoding='utf-8')).items():
                if '\t' in tr: sys.exit(f'{p.relative_to(ROOT)}: 번역에 탭(뒤에 다른 칸이 붙음) — {ko!r}')
                if p.name == 'line_extra.json':
                    # 대사 번역 줄인데 한글 독음과 글자가 같아 원본 뽑기에서 빠진 것(「브레첼.」「오케이.」) — 독음은 앱이 옮기지 않으므로(m.Text) 문장 표에 싣는다(12-10)
                    if tr and not HAN.search(PH.sub('', tr)): s[ko] = tr
                    continue
                if p.name == 'word_homonym.json':
                    # 한국어 뜻은 같은데 낱말이 다른 것(차 = Wagen·Tee) — 열쇠 「낱말<탭>한국어 뜻」으로 따로 싣는다(UiLang.trWord 가 낱말을 주면 먼저 찾음, 12-09)
                    if tr and not HAN.search(tr): c[ko] = tr
                    continue
                if p.name == 'word_extra.json' or (ko in ui and ko in words):
                    # 낱말 뜻인데 화면 문구(「나」= Me, 「금」= Fri)나 한글 독음(「말」= mal)과 글자가 같은 것 — 따로 실어 낱말 화면(UiLang.trWord)에서만 쓴다
                    if tr and ko in words and not HAN.search(tr): c[ko] = tr
                    continue
                if ko in ui: continue
                if ko not in src: extra += 1; continue
                if not tr: empty += 1; continue
                if HAN.search(PH.sub('', tr)): han += 1; continue
                if phs(ko) != phs(tr): ph += 1; continue
                s[ko] = tr
        ui_tr = json.loads((ROOT / f'assets/data/i18n/{d.name}.json').read_text(encoding='utf-8'))['s']
        for k in en_keys:
            if k in c: continue
            ko = k.split('\t', 1)[1]
            own = c.get(ko) or ui_tr.get(ko) or s.get(ko)
            if not own: print(f'  ⚠ {d.name}: {k!r} 번역 없음 — 앱에서 영어로 나옴'); continue
            c[k] = own
        f = out_dir / f'{d.name}.json'
        f.write_text(json.dumps({'s': s, 't': [], 'c': c}, ensure_ascii=False, separators=(',', ':')), encoding='utf-8')
        index[d.name] = hashlib.sha1(f.read_bytes()).hexdigest()[:12]
        print(f'{d.name}: 문장 {len(s)}/{len(src - ui)} · 겹친 낱말 뜻 {len(c)} · 빈 값 {empty} · 한글 남아 뺌 {han} · 자리표 달라 뺌 {ph} · 원본에 없어 뺌 {extra} · {f.stat().st_size // 1024}KB')
    (out_dir / 'index.json').write_text(json.dumps(index, ensure_ascii=False, sort_keys=True), encoding='utf-8')
    print(f'묶음 {len(index)}개 → {out_dir.relative_to(ROOT)}/ (올리기: python3 tools/script_publish.py --publish)')


if __name__ == '__main__':
    main()
