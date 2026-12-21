"""받아쓰기 숫자 → 독일어 읽기 후보(12-21 문법 세션, id cefa0c9 qa.py 숫자 맞춤과 같은 방식). 1,20 € 처럼 쉼표·점·쌍점이 낀 수는 붙여 한 덩어리로도 본다."""
import itertools, re
O = 'null eins zwei drei vier fünf sechs sieben acht neun zehn elf zwölf dreizehn vierzehn fünfzehn sechzehn siebzehn achtzehn neunzehn'.split()
T = '  zwanzig dreißig vierzig fünfzig sechzig siebzig achtzig neunzig'.split(' ')


def say(n):
    if n < 20: return O[n]
    if n < 100: return (('ein' if n % 10 == 1 else O[n % 10]) + 'und' if n % 10 else '') + T[n // 10]
    for v, w in ((10 ** 6, ' Millionen '), (1000, 'tausend'), (100, 'hundert')):
        if n >= v:
            k, r = divmod(n, v)
            return ('ein' if k == 1 else say(k)) + w + (say(r) if r else '')


def reads(s):
    c = {' '.join(O[int(x)] for x in s)}
    if len(s) <= 9:
        c.add(say(int(s)))
        if len(s) in (3, 4):
            c.add(say(int(s[:-2])) + ' ' + say(int(s[-2:])))
        if len(s) == 3:
            c.add(say(int(s[0])) + ' ' + say(int(s[1:])))
    return sorted(c)


def variants(raw):
    t = re.sub(r'(?<=\d)[.,:](?=\d)', '', raw)
    parts = re.split(r'(\d+)', t)
    nums = [i for i, x in enumerate(parts) if x.isdigit()]
    if not nums or len(nums) > 4:
        return [raw]
    out = []
    for combo in itertools.product(*[reads(parts[i]) for i in nums]):
        q = list(parts)
        for i, r in zip(nums, combo):
            q[i] = ' ' + r + ' '
        out.append(''.join(q))
    return out[:256] + [raw]
