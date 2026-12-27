#!/usr/bin/env python3
"""Lit le portail (dépôt news), garde les jeux VR et prépare le contenu de l'application : le menu et une copie de chaque jeu qui marche sans internet.
Usage : preparer.py DOSSIER_NEWS DOSSIER_OUTILS DOSSIER_SORTIE
DOSSIER_OUTILS contient node_modules (voir package.json)."""
import sys,re,os,json,html,shutil,subprocess,unicodedata,colorsys
news,outils,sortie=map(os.path.abspath,sys.argv[1:4]);ici=os.path.dirname(os.path.abspath(__file__))
nm=outils+'/node_modules/'
lire=lambda p:open(p,encoding='utf8',errors='replace').read()
def ecrire(p,t):
    os.makedirs(os.path.dirname(p),exist_ok=True);open(p,'wb' if isinstance(t,bytes) else 'w',**({} if isinstance(t,bytes) else {'encoding':'utf8'})).write(t)
# noms de paquets gardés d'une fois sur l'autre : sans eux une icône mise à jour ne remplacerait pas l'ancienne
fic=ici+'/jeux.json';anciens={j['page']:j for j in json.load(open(fic))} if os.path.exists(fic) else {}
jeux=[]
for m in re.finditer(r'<a data-cat="([^"]*)"([^>]*)href="([^"]+)"(.*?)</a>',lire(news+'/index.html'),re.S):
    page=m[3].split('?')[0]
    if page.startswith('http') or not os.path.exists(f'{news}/{page}'):continue
    t=lire(f'{news}/{page}')
    if not re.search(r'immersive-(vr|ar)|VRButton',t):continue
    g=lambda r:html.unescape(re.sub(r'<[^>]+>','',re.search(r,m[4],re.S)[1])).strip()
    ico=re.search(r'fa-(solid|regular|brands) fa-([a-z0-9-]+)',m[4]);coul=re.search(r'text-([a-z]+-\d00)',m[4])
    j={'page':page,'nom':g(r'<h2[^>]*>(.*?)</h2>'),'texte':g(r'<p[^>]*>(.*?)</p>'),'cat':m[1].split(),'icone':[ico[1],ico[2]] if ico else ['solid','vr-cardboard'],'couleur':coul[1] if coul else 'amber-400'}
    if any(open(f'{news}/{x["page"]}','rb').read()==open(f'{news}/{page}','rb').read() for x in jeux):print('doublon',page);continue
    a=anciens.get(page)
    slug=re.sub('[^a-z0-9]','',page[:-5].lower())
    if a:j['paquet'],j['version']=a['paquet'],a['version']
    else:
        j['paquet'],j['version']='fr.jonathan.jeux.'+('j' if slug[0].isdigit() else '')+slug,3
    j['apk']=re.sub(r'[^A-Za-z0-9]+','_',page[:-5]).strip('_')+'_Raccourci.apk'
    jeux.append(j)
jeux.sort(key=lambda j:unicodedata.normalize('NFD',j['nom'].lower()).encode('ascii','ignore'))
json.dump(jeux,open(fic,'w'),ensure_ascii=False,indent=1)

LIB={'three@0.128.0':'three128','three@0.160.0':'three160','three@0.170.0':'three170','peerjs@1.5.4':'peerjs','peerjs@1':'peerjs','cannon-es@0.20.0':'cannon-es','planck@1.3.0':'planck'}
polices={}
def police(fam,ital,poids):
    s=fam.lower().replace(' ','-');d=f'{nm}@fontsource/{s}'
    if not os.path.isdir(d):subprocess.run(['npm','i','--no-save=false','@fontsource/'+s],cwd=outils,check=True,capture_output=True)
    css='';fics=[];st='italic' if ital else 'normal'
    dispo=os.listdir(d+'/files')
    for sub in (['music','latin'] if fam=='Noto Music' else ['latin']):
        n=f'{s}-{sub}-{poids}-{st}.woff2'
        if n not in dispo:
            print('  police absente',n);continue
        ur=f"unicode-range:{'U+1D100-1D1FF,U+2669-266F' if sub=='music' else 'U+0-24FF,U+2C00-FFFF' if fam!='Noto Music' else 'U+0-24FF'};"
        css+=f"@font-face{{font-family:'{fam}';font-style:{st};font-weight:{poids};font-display:swap;{ur}src:url(/lib/polices/{n}) format('woff2')}}\n";fics.append((d+'/files/'+n,n))
    return css,fics
absents=set();D=sortie+'/jeu'
if os.path.exists(sortie):sys.exit('Le dossier de sortie existe déjà : '+sortie)
def copie(j):
    ident=j['paquet'].split('.')[-1]
    t=lire(f"{news}/{j['page']}");libs=set();css=[]
    def feuille(m):
        u=html.unescape(m[0]);c='';
        for fam in re.findall(r'family=([^&]+)',u):
            nom,_,ax=fam.partition(':');nom=nom.replace('+',' ');vus=set()
            cles,_,vals=ax.partition('@');cles=cles.split(',') if cles else []
            for v in (vals.split(';') if vals else ['']):
                d=dict(zip(cles,v.split(',')));w=d.get('wght','400');w=w if '..' not in w else '400'
                k=(d.get('ital')=='1',w)
                if k in vus:continue
                vus.add(k);x,f=police(nom,*k);c+=x
                for src,n in f:os.makedirs(D+'/lib/polices',exist_ok=True);shutil.copy(src,f'{D}/lib/polices/{n}')
        css.append(c);n=f'/lib/polices-{ident}-{len(css)}.css';ecrire(D+n,c);return n
    t=re.sub(r'https://fonts\.googleapis\.com/css2\?[^"\'\s)]+',feuille,t)
    t=re.sub(r'<link[^>]*rel=["\']?preconnect[^>]*>','',t)
    t=t.replace('https://cdnjs.cloudflare.com/ajax/libs/three.js/r128/three.min.js','/lib/npm/three@0.128.0/build/three.min.js').replace('https://cdn.jsdelivr.net/npm/','/lib/npm/').replace('https://unpkg.com/','/lib/npm/')
    def ajoute(paq,ch):
        cle=f'{paq}/{ch}'
        if cle in libs:return
        src=nm+LIB.get(paq,'?')+'/'+ch
        if not os.path.isfile(src):absents.add((j['page'],cle));return
        libs.add(cle)
        if ch.endswith('.js'):
            c=lire(src).replace('https://cdn.jsdelivr.net/npm/','/lib/npm/');ecrire(f'{D}/lib/npm/{cle}',c)
            if '/jsm/' in ch:
                for r in re.findall(r'''from\s*['"](\.[^'"]+)''',c):ajoute(paq,os.path.normpath(os.path.dirname(ch)+'/'+r))
    for paq,ch in re.findall(r'/lib/npm/((?:@[^/]+/)?[^/\'"`]+)/([^\'"`\s)<]+\.m?js)',t):ajoute(paq,ch)
    base=re.search(r'/lib/npm/(three@[\d.]+)/examples/jsm/',t);noms=set(re.findall(r'three/addons/([\w/.-]+\.js)',t))
    for d in re.findall(r'three/addons/([\w/-]+/)[\'"`]',t):noms|={d+n for n in re.findall(r'[\'"`/]?(\w+\.js)',t) if base and os.path.isfile(f'{nm}{LIB[base[1]]}/examples/jsm/{d}{n}')}|{d+n+'.js' for n in set(re.findall(r'\b([A-Z]\w+)\b',t)) if base and os.path.isfile(f'{nm}{LIB[base[1]]}/examples/jsm/{d}{n}.js')}
    if base:
        for n in noms:ajoute(base[1],'examples/jsm/'+n)
        noms2=re.findall(r'/lib/npm/three@[\d.]+/examples/jsm/([\w/.-]+\.js)',t)
        for n in noms2:ajoute(base[1],'examples/jsm/'+n)
    if '/examples/js/' in t:
        d=nm+'three128/examples/js/'
        for n in set(re.findall(r'[\'"`,/\s](\w+(?:/\w+)*)(?:\.js)?(?=[\'"`,\s])',t)):
            for sous in ('','shaders/','postprocessing/','controls/','objects/'):
                if n[:1].isupper() or '/' in n:
                    if os.path.isfile(d+sous+n+'.js'):ajoute('three@0.128.0','examples/js/'+sous+n+'.js')
    if any('XRControllerModelFactory' in l for l in libs):
        P='@webxr-input-profiles/assets/dist/profiles/';Q=D+'/lib/npm/@webxr-input-profiles/assets@1.0/dist/profiles/'
        if not os.path.isdir(Q):
            os.makedirs(Q);shutil.copy(nm+P+'profilesList.json',Q)
            for p in ('oculus-touch-v3','meta-quest-touch-plus','meta-quest-touch-pro'):shutil.copytree(nm+P+p,Q+p)
    for f in ('scores.js','quitter-vr.js'):
        if f in t:ecrire(D+'/'+f,lire(news+'/'+f))
    ecrire(D+'/'+j['page'],t)
    j2=[x for x in re.findall(r'https://(?:cdn|unpkg|cdnjs|fonts)[^\'"`\s)]+',t)]
    if j2:print(j['page'],'reste',j2[:3])
for j in jeux:copie(j)
R=ici+'/../../';subprocess.run([sys.executable,ici+'/page.py'],check=True)
shutil.copytree(R+'menu',D+'/menu');os.makedirs(D+'/jeux/images');shutil.copy(R+'jeux/liste.js',D+'/jeux/')
for j in jeux:
    i=j['paquet'].split('.')[-1]+'.webp'
    if os.path.exists(R+'jeux/images/'+i):shutil.copy(R+'jeux/images/'+i,D+'/jeux/images/')
    else:print('image absente',i)
print(len(jeux),'jeux');print('fichiers absents',sorted(absents))
