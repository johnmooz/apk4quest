# Couleurs plus vives et franches, façon console : à partir des textures d'origine sauvegardées
import glob,os,sys
from PIL import Image,ImageEnhance as E
S='/home/claude/kermesse_v11_sauve/tex/';D='/home/claude/kermesse/tex/'
def go(n,sat,con,lum,q=92):
    im=Image.open(S+n);a=im.getchannel('A') if im.mode=='RGBA' else None;x=im.convert('RGB')
    x=E.Color(x).enhance(sat);x=E.Contrast(x).enhance(con);x=E.Brightness(x).enhance(lum)
    if a:x.putalpha(a);x.save(D+n)
    else:x.save(D+n,quality=q)
for n in os.listdir(S):
    b=n.rsplit('.',1)[0]
    if n.endswith('.import') or b.endswith('_n'):continue
    if b.startswith('ciel_'):
        if b[5:] in('lune','neon','bar'):continue
        go(n,1.38 if b[5:]!='foire' else 1.2,1.03,1.07 if b[5:]!='foire' else 1.0)
    elif b in('herbe','pre'):go(n,1.35,.72,1.06)
    elif b in('sable','gravier','pave','neige','greve','gres','moellon','pierre'):go(n,1.18,.84,1.04)
    elif b in('fil','planches','planche2','parquet','lattes','bois'):go(n,1.18,.9,1.06)
    elif b.startswith('f_'):go(n,1.28,.92,1.10)
