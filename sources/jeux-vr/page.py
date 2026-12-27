#!/usr/bin/env python3
"""Écrit jeux/liste.js, la liste lue par le menu et par la page, à partir de jeux.json (lancé par preparer.py)."""
import json,os
ici=os.path.dirname(os.path.abspath(__file__));R=ici+'/../../'
L=[]
for j in json.load(open(ici+'/jeux.json')):
    i=j['paquet'].split('.')[-1]
    L.append({'id':i,'page':j['page'],'nom':j['nom'],'texte':j['texte'],'cat':[c for c in j['cat'] if c!='vr'],'image':f'jeux/images/{i}.webp','apk':'raccourcis/'+j['apk']})
open(R+'jeux/liste.js','w',encoding='utf8').write('const JEUX = [\n'+',\n'.join(json.dumps(x,ensure_ascii=False) for x in L)+'\n];\n')
