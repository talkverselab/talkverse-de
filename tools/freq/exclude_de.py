#!/usr/bin/env python3
"""가르치지 않을 낱말을 가려내는 한 곳 — 진행률 페이지(progress_de.py)와 앱 단어표(app_wordlist_de.py)가 함께 쓴다(두 도구의 학습·제외 수가 같아야 한다).
낱말은 지우지 않고 까닭(한국어)을 붙인다. 빈 문자열이면 가르치는 낱말.
  ① 아래 규칙(음향 자막·줄인 말·감탄음·외국어·2인칭 활용형)  ② 규칙이 못 거르는 낱말은 손으로 고른 목록 data/freq/exclude_extra_de.tsv(순위·낱말·까닭).
  낱말을 더 빼거나 살리려면 그 TSV 를 고친다(규칙이 잡은 낱말을 살리려면 아래 CUE·TWO 등을).
  from exclude_de import make_why;  why = make_why(rows)   # rows = 빈도표 앞 5,000줄(word·pos), why(낱말, 순위) → 까닭"""
CUE = {'Musik', 'Stimmengewirr', 'melancholisch', 'spannungsvolle', 'bedrohlich', 'düstere', 'geheimnisvoll', 'rhythmisch', 'Seufze', 'Ratter'}
TWO = set('ab an am da du er es im in ja je ob so um wo zu na eh ok oh ah Ei Öl Uhr'.split())
EN = set('the you to is and of it that what for this are not have my me your be with do we on know no he all can but just get yes okay she his her out up about there one got right now go how if want well see think come why who or at from when as by had would been were did time back us good going them him then could more some our make take way into only over really tell need mean say let look too happy love baby'.split()) \
    - set('so was an will hat not die war bin in gut man also all her see he mean baby okay'.split())


def load_extra(rows=None):
    """손으로 고른 제외 목록: 순위 → (낱말, 까닭). rows 를 주면 그 순위의 낱말이 빈도표와 같은지 본다."""
    from pathlib import Path
    out = {}
    p = Path(__file__).resolve().parent.parent.parent / 'data/freq/exclude_extra_de.tsv'
    for ln, line in enumerate(open(p, encoding='utf-8'), 1):
        if not line.strip() or line.startswith('#'): continue
        i, w, x = line.rstrip('\n').split('\t'); i = int(i)
        assert i not in out, f'exclude_extra_de.tsv {ln}줄: 순위 {i} 두 번'
        if rows is not None and i <= len(rows): assert rows[i - 1]['word'] == w, f'exclude_extra_de.tsv {ln}줄: {i}위는 {rows[i - 1]["word"]} 인데 {w}'
        out[i] = (w, x)
    return out


def make_why(rows):
    """rows(빈도표 줄, 순위순)로 순위·품사 표를 만들어 why(w, i) 를 돌려준다."""
    rank = {}; pos = {}
    for i, r in enumerate(rows, 1): rank.setdefault(r['word'], i); pos[r['word']] = r['pos']
    verbs = {w for w, p in pos.items() if p in ('VERB', 'AUX')}

    extra = load_extra(rows)

    def why(w, i):
        r = rule(w, i)
        if r: return r
        x = extra.get(i)
        return x[1] if x and x[0] == w else ''

    def rule(w, i):
        if w in CUE: return '음향 자막'
        if w == 'hab' or w in ('habn', 'mussn', 'hättn', 'is', 'warn', 'net', 'ne', 'nee'): return '줄인 말·활용형'
        if len(w) <= 2 and w not in TWO: return '감탄음·조각'
        if w.islower() and w in EN: return '외국어'
        if w.islower() and pos[w] not in ('NOUN',):
            for suf, add in (('st', 'en'), ('sen', 'en')):   # 2인칭 활용형(glaubst)·잘못 만든 원형(trinksen)만 — -t·-e 는 형용사를 잘못 잡아서 뺐다
                if w.endswith(suf) and len(w) > len(suf) + 2:
                    c = w[:-len(suf)] + add
                    if c in verbs and rank[c] < i and w not in verbs: return '활용형'
        return ''

    return why
