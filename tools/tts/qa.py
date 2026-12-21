#!/usr/bin/env python3
"""생성된 문장 조각을 받아쓰기로 검사하고, 나쁜 조각의 재생성 작업을 만든다(mlx-whisper 필요).
  python qa.py <wav폴더> <편id>... [--jobs <moss_jobs.json>]   결과는 <wav폴더>/qa.json 에 쌓인다(조각 → sim·dur·tries·ok)
소문자로 바꿔 글자·숫자만 남겨 견준다(띄어쓰기·문장부호 무시). 나쁨 = 비슷함 0.90 미만·앞뒤 낱말 누락 또는 길이가 글자 수에 견줘 지나치게 길거나 짧음.
재생성본은 PC 의 out/de/retake/<편>/<조각>.t<N>.wav — 받아 온 뒤 다시 돌리면 가장 잘 나온 판을 본 파일로 고른다. 세 번 해도 나쁘면 가장 나은 판을 쓰고 qa.json 에 ok=false 로 남긴다."""
import hashlib
import array, difflib, glob, json, math, os, re, shutil, subprocess, sys
import mlx_whisper
import ttslib as L
import numread
M = 'mlx-community/whisper-large-v3-turbo'
NUM = {'14': 'vierzehn', '12': 'zwölf', '4': 'vier', '3': 'drei', '2': 'zwei', '1': 'eins'}
PASS = 0.90     # 2026-11-07 품질 점검: 0.72 는 앞말 누락이 통과했다


def norm(s):
    s = re.sub(r'\d+', lambda m: NUM.get(m.group(0), m.group(0)), s.lower())
    return re.sub(r'[^a-zäöüß0-9]', '', s)


def words(s):
    return re.findall(r'[a-zäöüß0-9]+', re.sub(r'\d+', lambda m: NUM.get(m.group(0), m.group(0)), s.lower()))


def floor(f):
    """무음 구간만 재는 잡음 바닥(dB) — -40dB 아래 프레임이 0.3초 이상 이어진 곳의 RMS. 그런 구간이 없으면 None(검사 건너뜀). 공통 기준 §5."""
    o = subprocess.run(['ffmpeg', '-v', 'error', '-i', f, '-ac', '1', '-ar', '16000', '-f', 's16le', '-'], capture_output=True).stdout
    x = array.array('h', o[:len(o) // 2 * 2])
    fr = [math.sqrt(sum(v * v for v in x[i:i + 160]) / 160) / 32768 for i in range(0, len(x) - 160, 160)]   # 10ms
    quiet = []; run_ = []
    for v in fr + [1.0]:
        if v > 0 and 20 * math.log10(v) < -40 or v == 0:
            run_.append(v)
        else:
            if len(run_) >= 30:
                quiet += run_[5:-5]        # 말소리 가장자리는 뺀다
            run_ = []
    if not quiet:
        return None
    r = math.sqrt(sum(v * v for v in quiet) / len(quiet))
    return 20 * math.log10(max(r, 1e-6))


def dur(f):
    return float(subprocess.run(['ffprobe', '-v', 'error', '-show_entries', 'format=duration', '-of', 'csv=p=0', f], capture_output=True, text=True).stdout or 0)


def peak(f):
    o = subprocess.run(['ffmpeg', '-hide_banner', '-i', f, '-af', 'volumedetect', '-f', 'null', '-'], capture_output=True, text=True).stderr
    m = re.search(r'max_volume: (-?[\d.]+) dB', o)
    return float(m.group(1)) if m else -99.0


def _near(x, y):
    return x == y or difflib.SequenceMatcher(None, x, y).ratio() >= 0.6


def score(f, text):
    w = norm(text); d = dur(f)
    if d <= 0 or peak(f) < -30:            # 거의 무음으로 나온 조각(생성 실패)
        return 0.0, d
    if d > 2.2 + 0.17 * len(w) or d < 0.025 * len(w):   # 라틴 글자 하나 ≈ 0.07초
        return 0.0, d
    if len(w) <= 4:                       # 아주 짧은 말은 받아쓰기를 믿을 수 없다 — 길이만 본다
        return (1.0 if d <= 2.0 else 0.0), d
    raw = mlx_whisper.transcribe(f, path_or_hf_repo=M, language='de', condition_on_previous_text=False)['text']
    a = words(text); best = 0.0
    for g in numread.variants(raw):   # 받아쓰기의 숫자(1,20·7:30)를 읽기 후보로 바꿔 가장 가까운 것(12-21, id cefa0c9 와 같은 방식)
        b = words(g)
        if not b or not (_near(a[0], b[0]) and _near(a[-1], b[-1])):   # 앞뒤 낱말이 빠지면 유사도가 높아도 불합격(표기 차이 फेवरेट↔फेवरिट 는 비슷하면 통과, 12-21)
            continue
        best = max(best, difflib.SequenceMatcher(None, w, norm(g)).ratio())
    return best, d


def main():
    a = sys.argv[1:]; jobs_out = None
    if '--jobs' in a:
        i = a.index('--jobs'); jobs_out = a[i + 1]; a = a[:i] + a[i + 2:]
    wav, eps = a[0], a[1:]
    qf = f'{wav}/qa.json'; Q = json.load(open(qf, encoding='utf-8')) if os.path.exists(qf) else {}
    jobs = []; bad = 0
    for ep in eps:
        for name, voice, emo, text in L.seg_files(ep):
            k = f'{ep}/{name}'; f = f'{wav}/{k}'; q = Q.setdefault(k, {'tries': 0})
            if not os.path.exists(f):
                q.update(sim=0.0, ok=False); bad += 1; continue
            # 캐시 키 = 파일 이름 + 원고 글 해시 + 파일 수정 시각 — 같은 이름으로 다시 만든 조각에 옛 점수가 남지 않게(ko c6433c4 와 같은 버그, 2026-11-23)
            h = hashlib.sha1(text.encode('utf-8')).hexdigest()[:12] + f':{int(os.path.getmtime(f))}'
            if q.get('h') != h:
                q.pop('sim', None)
                if q.get('text') != hashlib.sha1(text.encode('utf-8')).hexdigest()[:12]:
                    q['tries'] = 0  # 원고가 바뀌었으면 재생성 횟수도 처음부터
            if 'sim' not in q:
                q['sim'], q['dur'] = score(f, text)
                q['h'] = h
                q['text'] = hashlib.sha1(text.encode('utf-8')).hexdigest()[:12]
            for c in sorted(glob.glob(f'{wav}/retake/{k[:-4]}.t*.wav')):          # 받아 온 재생성본 중 더 나은 것을 본 파일로
                s, d = score(c, text)
                if s > q['sim']:
                    shutil.copy(c, f); q['sim'], q['dur'] = s, d
                    q['h'] = hashlib.sha1(text.encode('utf-8')).hexdigest()[:12] + f':{int(os.path.getmtime(f))}'
                os.remove(c)
            q['ok'] = q['sim'] >= PASS
            if not q['ok']:
                bad += 1
                if q['tries'] < 3:
                    q['tries'] += 1
                    jobs.append({**L.job(ep, name, voice, emo, text, out=f"{L.OUT}/retake/{k[:-4]}.t{q['tries']}.wav"), 'seed': 42 + 97 * q['tries']})
    json.dump(Q, open(qf, 'w', encoding='utf-8'), ensure_ascii=False, indent=0)
    if jobs_out:
        json.dump(jobs, open(jobs_out, 'w', encoding='utf-8'), ensure_ascii=False, indent=0)
    print(f'QA 편 {len(eps)} 나쁨 {bad} 재생성 {len(jobs)}')


if __name__ == '__main__':
    main()
