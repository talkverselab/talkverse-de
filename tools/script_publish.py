#!/usr/bin/env python3
"""원고를 서버에 올려 깔린 앱이 심사·새 빌드 없이 받게 한다(사용자 지시 2026-11-17). 규격 = docs/CONTENT_SYNC.md §6.

대상: 회화 편 `assets/data/dialogues/R0~R5/**.json` · 문법 · 화면 문구 번역 묶음 `assets/data/i18n/<코드>.json`(tools/i18n/pack_ui.py 가 만든다).
앱 안 기준표 `assets/data/script_rev.json`(rev·파일별 sha1 앞 12자리)과 지금 파일을 견주어 바뀐 것만 올린다.
학습 자료 뜻풀이 번역 묶음 `build/i18n_content/<코드>.json`(tools/i18n/pack_content.py 가 만든다)도 같이 올린다 — 언어마다 커서
원고 목록(index.json)·rev 에는 넣지 않고 `script/de/i18n_content/` 에 따로 두며, 앱은 고른 언어 것만 받는다(ScriptSync.refreshContent).
올린 판은 `data/i18n/content_rev.json`({코드: sha})에 적는다(커밋할 것).

  python3 tools/script_publish.py             # 무엇이 바뀌었는지만 본다(아무것도 안 올림)
  python3 tools/script_publish.py --publish   # 턴 번호 잠금 검사 → 바뀐 파일을 R2 에 → index.json → 기준표 rev+1 (기준표는 커밋할 것)
  python3 tools/script_publish.py --init      # 처음 한 번: 지금 상태를 rev 1 기준표로 찍고 index.json 만 올림

서버: R2 `talkverse-art` 의 `script/de/<경로>` · 앱이 읽는 주소 `https://auth.talkverse.uk/art/script/de/<경로>`.
앱은 서버 rev 가 앱 안 rev 보다 클 때만 받는다 — 올린 뒤에 만든 빌드는 같은 rev 를 싣고 나가므로 다시 받지 않는다.
편을 지우면 index 에서 빠져 앱에서 숨는다. 턴 번호·편 id 는 다시 매기지 말 것(tools/turn_lock.py).
"""
import glob
import re
import hashlib
import json
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / 'assets/data'
BASE = DATA / 'script_rev.json'
BUCKET = 'talkverse-art'
PREFIX = 'script/de'


def current():
    paths = sorted(glob.glob(str(DATA / 'dialogues/R[0-5]/*/*.json'))) + [str(DATA / 'grammar/sense_course.json')] + sorted(glob.glob(str(DATA / 'grammar/lesson*.json'))) + sorted(glob.glob(str(DATA / 'i18n/*.json')))  # 문법 스텝 1~10(2026-11-23)
    out = {}
    for p in paths:
        b = Path(p).read_bytes()
        json.loads(b)  # 깨진 JSON 은 올리지 않는다
        out[str(Path(p).relative_to(DATA))] = hashlib.sha1(b).hexdigest()[:12]
    return out


def put(rel, src):
    r = subprocess.run(['npx', '-y', 'wrangler@4', 'r2', 'object', 'put', f'{BUCKET}/{PREFIX}/{rel}', '--file', str(src),
                        '--content-type', 'application/json; charset=utf-8', '--remote'], cwd=ROOT, capture_output=True, text=True)
    if r.returncode != 0:
        sys.exit(f'올리기 실패 {rel}\n{r.stdout[-400:]}{r.stderr[-400:]}')


CONTENT = ROOT / 'build/i18n_content'
CONTENT_REV = ROOT / 'data/i18n/content_rev.json'


def content_changes():
    """뜻풀이 번역 묶음 — (지금 {코드: sha}, 바뀌거나 새로 생긴 코드). 묶음을 만든 적이 없으면 둘 다 빈 것."""
    now = {}
    for p in sorted(CONTENT.glob('*.json')):
        if p.name == 'index.json': continue
        b = p.read_bytes()
        json.loads(b)
        now[p.stem] = hashlib.sha1(b).hexdigest()[:12]
    old = json.loads(CONTENT_REV.read_text(encoding='utf-8')) if CONTENT_REV.exists() else {}
    return now, sorted(c for c in now if old.get(c) != now[c]), old


def publish_content(now, chg, old):
    for c in chg:
        if re.search(r'\b(Grok|Claude|Gemini)\b', (CONTENT / f'{c}.json').read_text(encoding='utf-8')):
            sys.exit(f'AI 이름이 남은 뜻풀이 묶음: {c}')
    for c in chg:
        put(f'i18n_content/{c}.json', CONTENT / f'{c}.json')
        print(f'  올림 i18n_content/{c}.json')
    merged = {**old, **now}  # 이번에 묶지 않은 언어는 서버에 있는 판 그대로
    with tempfile.NamedTemporaryFile('w', suffix='.json', delete=False, encoding='utf-8') as f:
        json.dump(merged, f, ensure_ascii=False, sort_keys=True)
    put('i18n_content/index.json', f.name)  # 묶음을 다 올린 뒤에 목록
    Path(f.name).unlink()
    CONTENT_REV.write_text(json.dumps(merged, ensure_ascii=False, indent=0, sort_keys=True) + '\n', encoding='utf-8')
    print(f'뜻풀이 묶음 {len(chg)}개 올림 — data/i18n/content_rev.json 을 커밋할 것')


def put_index(rev, files):
    with tempfile.NamedTemporaryFile('w', suffix='.json', delete=False, encoding='utf-8') as f:
        json.dump({'rev': rev, 'files': files}, f, ensure_ascii=False, sort_keys=True)
    put('index.json', f.name)
    Path(f.name).unlink()


def write_base(rev, files):
    BASE.write_text(json.dumps({'rev': rev, 'files': files}, ensure_ascii=False, indent=0, sort_keys=True) + '\n', encoding='utf-8')


def main():
    now = current()
    if '--init' in sys.argv:
        if BASE.exists():
            sys.exit('기준표가 이미 있음 — --publish 를 쓸 것')
        for p in now:  # 서버에도 원고 전체를 둔다(앱은 바뀐 것만 받지만, 서버가 원고 DB 역할)
            put(p, DATA / p)
        write_base(1, now)
        put_index(1, now)
        print(f'기준표 rev 1 — 파일 {len(now)} · index.json 올림')
        return
    base = json.loads(BASE.read_text(encoding='utf-8'))
    old = base['files']
    chg = sorted(p for p in now if p in old and old[p] != now[p])
    add = sorted(p for p in now if p not in old)
    rem = sorted(p for p in old if p not in now)
    for tag, ps in (('바뀜', chg), ('새로', add), ('빠짐', rem)):
        for p in ps:
            print(f'  {tag} {p}')
    print(f'기준 rev {base["rev"]} — 바뀜 {len(chg)} 새로 {len(add)} 빠짐 {len(rem)}')
    c_now, c_chg, c_old = content_changes()
    for c in c_chg:
        print(f'  뜻풀이 묶음 {"바뀜" if c in c_old else "새로"} i18n_content/{c}.json')
    print(f'뜻풀이 묶음 {len(c_now)}개(build/i18n_content) — 올릴 것 {len(c_chg)}')
    if '--publish' not in sys.argv:
        return
    if c_chg:
        publish_content(c_now, c_chg, c_old)  # 원고 rev 와 따로 — 원고가 그대로여도 올린다
    if not (chg or add or rem):
        return
    # 공개 원고에 작업 기록 칸·AI 이름이 남아 있으면 올리지 않는다(출처 공개 금지, uk 심사 점검 2026-11-23)
    bad = [p for p in chg + add if re.search(r'"(review|draft|grok|grok_rewrite|written_by)"\s*:|\b(Grok|Claude|Gemini)\b', (DATA / p).read_text(encoding='utf-8'))]
    if bad:
        sys.exit('작업 기록 칸·AI 이름이 남은 원고: ' + ', '.join(bad))
    if subprocess.run([sys.executable, str(ROOT / 'tools/turn_lock.py')], cwd=ROOT).returncode != 0:
        sys.exit('턴 번호 잠금 경고 — 번호를 다시 매기지 말고 고친 뒤 다시')
    with ThreadPoolExecutor(4) as ex:  # 넷씩 함께 — 하나라도 실패하면 여기서 멈추고 목록은 바꾸지 않는다
        for p, _ in zip(chg + add, ex.map(lambda p: put(p, DATA / p), chg + add)):
            print(f'  올림 {p}')
    rev = base['rev'] + 1
    put_index(rev, now)  # 파일을 다 올린 뒤에 목록 — 앱이 없는 파일을 찾지 않게
    write_base(rev, now)
    print(f'rev {rev} 올림 — assets/data/script_rev.json 을 커밋할 것')


if __name__ == '__main__':
    main()
