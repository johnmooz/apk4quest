#!/usr/bin/env python3
"""Écrit jeux/liste.js, la liste affichée par index.html, à partir de jeux.json et des APK présents."""
import json,os
ici=os.path.dirname(os.path.abspath(__file__));R=ici+'/../../jeux/'
L=[]
for j in json.load(open(ici+'/jeux.json')):
    im='images/'+j['paquet'].split('.')[-1]+'.webp'
    L.append({'nom':j['nom'],'texte':j['texte'],'cat':[c for c in j['cat'] if c!='vr'],'apk':'jeux/'+j['apk'],'image':'jeux/'+im if os.path.exists(R+im) else '','mo':round(os.path.getsize(R+j['apk'])/1e6,1)})
open(R+'liste.js','w',encoding='utf8').write('const JEUX = [\n'+',\n'.join(json.dumps(x,ensure_ascii=False) for x in L)+'\n];\n')
print(len(L))
