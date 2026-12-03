#!/usr/bin/env python3
"""앱 단어표 assets/data/freq/lang_de_top.csv 를 만든다 — 이 CSV 는 이 도구의 출력이다. 손으로 고치지 말 것.

  ~/.venvs/de/bin/python tools/freq/app_wordlist_de.py          # 다시 만들고 레벨별 개수를 찍는다
  ~/.venvs/de/bin/python tools/freq/app_wordlist_de.py --check  # 쓰지 않고 지금 CSV 와 같은지만 본다(다르면 종료 코드 1)

넣는 것(전부 저장소 안, 바꿀 것은 이 파일들에서 바꾼다)
  data/freq/de_lemma_freq_top20000.csv   빈도표(word,freq,pos). 앞에서 END(2,504)줄 = 학습 범위. 순위는 이 표의 줄 번호 그대로.
  tools/freq/exclude_de.py               가르치지 않을 낱말 — 규칙 + 손으로 고른 목록 data/freq/exclude_extra_de.tsv. 진행률 페이지 progress_de.py 와 같은 것을 읽는다.
  data/freq/app_gloss_de.txt             손글 — 옛 단어표에 없던 낱말의 뜻·영어·품사·그림 여부, 표제어 고침, 독음 고침.
  data/freq/app_wordlist_base_de.csv     옛 단어표(1,500, 2026-11-04 판) — 이미 있던 낱말의 독음·뜻·영어·품사·그림 여부를 그대로 가져온다.
  tools/rd_de.py                         한글 독음 규칙(옛 단어표·손글에 독음이 없는 낱말).

내는 것: rank,word,reading,ko,en,pos,level,picturable,ex
  level = 내부 키(X = 학습 범위 밖: 옛 단어표에 있던 낱말을 지우지 않고 뒤에 붙인 줄, 순위는 빈도표 순위). 화면 이름은 lib/core/cliff.dart 의 cliffLabel 이 바꾼다 — R1·R2 → L0, R3 → L1, R4 → L2, R5 → L3, R6 → L4.
          끝 순위(ENDS): R1 53 · R2 70 · R3 399 · R4 720 · R5 1,444 · R6 2,504 (2026-12-02 확정). 바꾸면 cliff.dart 의 kWordCliffs 도 같이.
  ex    = 가르치지 않는 까닭(한국어). 비어 있으면 가르치는 낱말. 앱은 ex 가 있는 줄을 단어 화면·퀴즈·낱말 풀이에 쓰지 않는다.
  word  = 학습자에게 보일 표제어(빈도표의 잘못 잡힌 원형은 손글에서 고친다 — 순위는 그대로).
가르치는 낱말은 뜻(ko)·영어(en)·독음이 비면 안 된다 — 비면 멈춘다."""
import collections
import csv
import io
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent.parent
sys.path.insert(0, str(ROOT / 'tools'))
sys.path.insert(0, str(Path(__file__).resolve().parent))
from exclude_de import make_why          # noqa: E402
from rd_de import EXTRA, word_rule       # noqa: E402  (rd 와 같은 규칙 — 출력 CSV 를 되읽지 않게 표를 거치지 않고 부른다)

END, DENOM = 2504, 5000
ENDS = [('R1', 53), ('R2', 70), ('R3', 399), ('R4', 720), ('R5', 1444), ('R6', END)]
OUT = ROOT / 'assets/data/freq/lang_de_top.csv'
POS = {'m': 'noun-m', 'f': 'noun-f', 'n': 'noun-n', 'pl': 'noun-pl', 'v': 'verb', 'a': 'adj', 'av': 'adv', 'pr': 'pron', 'pp': 'prep',
       'cj': 'conj', 'pt': 'part', 'ij': 'interj', 'nu': 'num', 'ar': 'art'}
HEAD = ['rank', 'word', 'reading', 'ko', 'en', 'pos', 'level', 'picturable', 'ex']


def read_gloss():
    """순위 → {word, head, ex, pos, ko, en, pic, rd} 와 독음 고침(표제어 → 독음)"""
    out, fix = {}, {}
    for ln, line in enumerate(open(ROOT / 'data/freq/app_gloss_de.txt', encoding='utf-8'), 1):
        line = line.rstrip('\n')
        if not line.strip() or line.startswith('#'):
            continue
        if line.startswith('= '):
            _, w, r = line.split()
            assert w not in fix, f'{ln}줄: 독음 고침 {w} 두 번'
            fix[w] = r
            continue
        cells = [c.strip() for c in line.split('|')]
        first = cells[0].split()
        g = {'word': first[1], 'head': None, 'ex': '', 'pos': '', 'ko': '', 'en': '', 'pic': '', 'rd': ''}
        for t in first[2:]:
            if t.startswith('>'):
                g['head'] = t[1:]
            else:
                sys.exit(f'app_gloss_de.txt {ln}줄: 모르는 표시 {t}')
        if len(cells) > 1:
            if len(cells) not in (5, 6):
                sys.exit(f'app_gloss_de.txt {ln}줄: 칸 수 {len(cells)}')
            g.update(pos=POS[cells[1]], ko=cells[2], en=cells[3], pic=cells[4], rd=cells[5] if len(cells) == 6 else '')
            assert g['pic'] in ('Y', 'N'), ln
        rank = int(first[0])
        assert rank not in out, f'{ln}줄: 순위 {rank} 두 번'
        out[rank] = g
    return out, fix


def build():
    table = list(csv.DictReader(open(ROOT / 'data/freq/de_lemma_freq_top20000.csv', encoding='utf-8')))
    why = make_why(table[:DENOM])
    base, base_low = {}, {}
    for r in csv.DictReader(open(ROOT / 'data/freq/app_wordlist_base_de.csv', encoding='utf-8')):
        base.setdefault(r['word'], r)
        base_low.setdefault(r['word'].lower(), r)
    in_range = {r['word'] for r in table[:END]}
    gloss, rdfix = read_gloss()
    rows, taught, wrote, used_fix = [], {}, 0, set()
    for i, t in enumerate(table[:END], 1):
        w = t['word']
        g = gloss.get(i)
        if g and g['word'] != w:
            sys.exit(f'app_gloss_de.txt: {i}위는 {w} 인데 {g["word"]} 로 적힘')
        head = (g and g['head']) or w
        ex = why(w, i)                     # 제외는 exclude_de 한 곳(규칙 + data/freq/exclude_extra_de.tsv)
        # 뜻 찾기: 손글 → 옛 단어표의 같은 표제어 → (대소문자만 다른 줄. 단, 그 옛 낱말이 학습 범위에 따로 있으면 그쪽 것이므로 쓰지 않는다)
        b = base.get(head)
        if b is None:
            c = base_low.get(head.lower())
            if c is not None and (c['word'] not in in_range or (g and g['head'])):
                b = c
        if g and g['ko']:
            src = {'ko': g['ko'], 'en': g['en'], 'pos': g['pos'], 'picturable': g['pic'], 'reading': g['rd'] or (b['reading'] if b else '')}
            wrote += not ex
        elif b is not None:
            src = {k: b[k] for k in ('ko', 'en', 'pos', 'picturable', 'reading')}
            if b['word'].lower() == head.lower() and not (g and g['head']):
                head = b['word']        # 옛 단어표의 표기(명사 대문자 등)를 따른다
        else:
            src = {'ko': '', 'en': '', 'pos': '', 'picturable': 'N', 'reading': ''}
        if not ex and head in taught:
            sys.exit(f'{i}위 {w}: 표제어 {head} 가 {taught[head]}위에 이미 있다 — data/freq/exclude_extra_de.tsv 에 「겹침」으로 적을 것')
        reading = rdfix.get(head) or src['reading'] or EXTRA.get(head.lower()) or word_rule(head.lower())
        used_fix.add(head)
        if ex:
            head_out = w if not (g and g['head']) else head
        else:
            head_out = head
            taught[head] = i
            if not (src['ko'] and src['en'] and reading and src['pos']):
                sys.exit(f'{i}위 {w}: 가르치는 낱말인데 뜻·영어·품사·독음 중 빈 칸 — data/freq/app_gloss_de.txt 에 적을 것')
        level = next(k for k, e in ENDS if i <= e)
        row = [str(i), head_out, reading, src['ko'], src['en'], src['pos'], level, src['picturable'] if not ex else 'N', ex]
        assert not any(',' in c or '"' in c or '\n' in c for c in row), row   # 앱·테스트가 쉼표로 자른다
        rows.append(row)
    unused = sorted(set(gloss) - set(range(1, END + 1)))
    assert not unused, unused
    assert not set(rdfix) - used_fix, f'독음 고침이 안 쓰임: {set(rdfix) - used_fix}'
    # 옛 단어표에 있었지만 학습 범위 밖이 된 낱말 — 지우지 않고 level X 로 뒤에 붙인다(회화의 낱말 풀이·퀴즈가 계속 쓴다. 단어 화면의 레벨에는 안 든다).
    have = {r[1] for r in rows}
    rank_of = {}
    for i, t in enumerate(table, 1):
        rank_of.setdefault(t['word'], i)
    extra = []
    for n, b in enumerate((b for b in base.values() if b['word'] not in have), 1):
        r = rank_of.get(b['word'], 0)
        extra.append([r if r > END else len(table) + n, b['word'], b['reading'], b['ko'], b['en'], b['pos'], 'X', b['picturable'], ''])
    extra.sort(key=lambda r: r[0])
    rows += [[str(r[0])] + r[1:] for r in extra]
    assert len({r[0] for r in rows}) == len(rows), '순위가 겹침'
    return rows, wrote


def main():
    rows, wrote = build()
    buf = io.StringIO()
    w = csv.writer(buf, lineterminator='\n')
    w.writerow(HEAD)
    w.writerows(rows)
    text = buf.getvalue()
    if '--check' in sys.argv:
        same = OUT.exists() and OUT.read_text(encoding='utf-8') == text
        print('같음' if same else '다름 — 다시 만들 것')
        sys.exit(0 if same else 1)
    OUT.write_text(text, encoding='utf-8')
    name = {'R1': 'L0', 'R2': 'L0', 'R3': 'L1', 'R4': 'L2', 'R5': 'L3', 'R6': 'L4'}
    n = collections.Counter(); x = collections.Counter(); why_n = collections.Counter()
    for r in rows:
        if r[6] == 'X':
            continue
        (x if r[8] else n)[name[r[6]]] += 1
        if r[8]:
            why_n[r[8]] += 1
    for lv in ('L0', 'L1', 'L2', 'L3', 'L4'):
        print(f'{lv}: 가르침 {n[lv]} · 제외 {x[lv]}')
    print(f'학습 범위 밖으로 붙인 옛 낱말 {sum(r[6] == "X" for r in rows)}')
    print(f'모두 {sum(r[6] != "X" for r in rows)} — 가르침 {sum(n.values())} · 제외 {sum(x.values())} {dict(why_n)} · 손글로 뜻을 쓴 낱말 {wrote}')


if __name__ == '__main__':
    main()
