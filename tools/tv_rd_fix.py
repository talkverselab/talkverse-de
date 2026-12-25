import json,glob
R={'페리크스':'펠릭스','한뒤누머':'헨디누머','위오가':'요가','코라':'콜라','피레 ':'필레 ','차레 ':'찰레 ','클라잉엘트':'클라인겔트','퓐푼트':'퓐프운트','아이눈다흐치히':'아인운트아흐치히','지베눈트':'지벤운트','츠바이타우젠다흐툰데어트':'츠바이타우젠트아흐트훈데어트','퓐프치크타우젠트':'퓐프치히타우젠트','파어바이제':'파르바이제','호레 ':'홀레 ','베어린':'베를린','보밋':'보미트','메세어헨':'메서헨'}
for p in glob.glob('assets/data/dialogues/R*/*/tv_*.json'):
    d=json.load(open(p))
    for t in d['turns']:
        for a,b in R.items(): t['rd']=t['rd'].replace(a,b)
        if 'lemmas' in t: t['lemmas']=[['bekommst','bekommen','베코멘'] if l[1]=='bekommsen' else ['Kaltmieten','Kaltmiete','칼트미테'] if l[1]=='Kaltmiet' else ['tippe','tippen','티펜'] if l[0]=='tippe' else l for l in t['lemmas']]
    open(p,'w').write(json.dumps(d,ensure_ascii=False,indent=1)+'\n')
