#!/usr/bin/env python3
"""화면 찍기 한 차례를 한 명령으로 — 줄 서기 → 찍기 → 시뮬레이터 끄기 → 차례 넘기기(NOTICES 12-09 22:50).

  python3 tools/shots_round.py            # ~/talkverse/READY/shots/de_raw 에 PNG
  python3 tools/shots_round.py --en       # 영어 네 곳 확인 컷 → READY/shots/de/en_check

차례를 받은 뒤 25분이 넘으면 찍기를 멈추고 시뮬레이터를 끈 뒤 차례를 넘긴다(끄기 → 꺼짐 확인 → done 순서, NOTICES 12-08 21:00).
"""
import os, subprocess, sys, time
from pathlib import Path

UDID = 'F31F852B-262C-4F8C-9AF6-801243D48582'
ROOT = Path(__file__).resolve().parents[1]
SHOTS = Path.home() / 'talkverse/READY/shots'
OUT = SHOTS / ('de/en_check' if '--en' in sys.argv else 'de_raw')
LIMIT = 25 * 60
TESTS = ['integration_test/en_check_shots_test.dart'] if '--en' in sys.argv else ['integration_test/first_run_shots_test.dart', 'integration_test/review_shots_test.dart']


def run(cmd, **kw):
    print('$', ' '.join(cmd), flush=True)
    return subprocess.run(cmd, **kw)


def booted():
    out = subprocess.run(['xcrun', 'simctl', 'list', 'devices'], capture_output=True, text=True).stdout
    return any(UDID in l and '(Booted)' in l for l in out.splitlines())


run([str(SHOTS / 'wait_turn.sh'), 'de'], check=True)
start = time.time()
ok = True
try:
    time.sleep(20)  # 앞 차례의 시뮬레이터 끄기가 끝나도록
    run(['xcrun', 'simctl', 'boot', UDID])
    run(['xcrun', 'simctl', 'bootstatus', UDID], capture_output=True, timeout=300)
    if not booted():
        raise SystemExit('시뮬레이터가 켜지지 않음')
    run(['xcrun', 'simctl', 'uninstall', UDID, 'com.talkverse.germanUniverse'])  # 첫 실행 컷은 새 설치에서
    OUT.mkdir(parents=True, exist_ok=True)
    for t in TESTS:
        left = LIMIT - (time.time() - start)
        if left < 60:
            print('25분 제한 — 남은 컷은 건너뜀', flush=True); ok = False; break
        try:
            r = run([sys.executable, str(ROOT / 'tools/pane_shots.py'), UDID, str(OUT), t], cwd=ROOT, timeout=left)
            ok = ok and r.returncode == 0
        except subprocess.TimeoutExpired:
            print('25분 제한 — 찍기 멈춤', flush=True); ok = False; break
finally:
    run(['xcrun', 'simctl', 'shutdown', UDID])
    for _ in range(30):
        if not booted(): break
        time.sleep(2)
    run([str(SHOTS / 'wait_turn.sh'), 'de', 'done'])
print('끝', 'ok' if ok else '일부 실패', len(list(OUT.glob('*.png'))), '장', flush=True)
