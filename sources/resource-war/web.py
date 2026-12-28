# Version web installable : web.py COPIE_ALLEGEE SORTIE DEPOT_RESOURCEWAR (COPIE_ALLEGEE vient de preparer.py)
import sys,os,shutil,glob,subprocess,hashlib,json
I=os.path.dirname(os.path.abspath(__file__));A=os.path.join(I,'..','app');Q,D,R=sys.argv[1:4]
shutil.rmtree(D,ignore_errors=True);shutil.copytree(Q,D,ignore=shutil.ignore_patterns('*.ogg'));shutil.copytree(A+'/src',D+'/src',dirs_exist_ok=True)
shutil.copytree(A+'/assets/uhd',D+'/assets/uhd')
if os.path.exists(D+'/src/package.json'):os.remove(D+'/src/package.json')
# sons en MP3 (gardés dans mp3/ pour ne pas les refaire) : l'Ogg n'est pas lu par tous les iPhone
for n,q in(('musique','5'),('voix','6'),('histoire','6')):
  for p in glob.glob(f'{A}/assets/{n}/*.ogg'):
    c=f'{I}/mp3/{n}/{os.path.basename(p)[:-4]}.mp3';os.makedirs(os.path.dirname(c),exist_ok=True);os.makedirs(f'{D}/assets/{n}',exist_ok=True)
    if not os.path.exists(c) or os.path.getmtime(c)<os.path.getmtime(p):subprocess.run(['ffmpeg','-v','error','-y','-i',p,'-map','a','-map_metadata','-1','-c:a','libmp3lame','-q:a',q,c],check=True)
    shutil.copy(c,f'{D}/assets/{n}/')
s=open(A+'/index.html').read()
def r(a,b):
  global s
  assert a in s,a;s=s.replace(a,b,1)
r('<html lang="fr">','<html lang="fr" data-web>');r('<body>','<body><div id="tourne">Tourne ton appareil à l’horizontale pour jouer.</div>')
r('content="width=device-width,initial-scale=1"','content="width=device-width,initial-scale=1,maximum-scale=1,viewport-fit=cover"')
r('</head>','<meta name="description" content="Resource War, jeu de stratégie en temps réel, à jouer dans le navigateur ou à installer."><meta name="theme-color" content="#05080f"><meta name="mobile-web-app-capable" content="yes"><meta name="apple-mobile-web-app-capable" content="yes"><meta name="apple-mobile-web-app-status-bar-style" content="black-translucent"><meta name="apple-mobile-web-app-title" content="Resource War"><link rel="manifest" href="manifest.webmanifest"><link rel="icon" href="installer/icone-192.png"><link rel="apple-touch-icon" href="installer/icone-180.png"></head>')
open(D+'/index.html','w').write(s);shutil.copy(I+'/icone.png',D)
shutil.copy(I+'/web/manifest.webmanifest',D);subprocess.run([sys.executable,I+'/web/images.py',R,D+'/installer'],check=True,stdout=subprocess.DEVNULL)
def liste():
  L={}
  for d,_,F in os.walk(D):
    for f in sorted(F):
      p=os.path.relpath(os.path.join(d,f),D)
      if p=='sw.js' or p.startswith('installer/capture'):continue
      b=open(D+'/'+p,'rb').read();L[p]=[hashlib.sha256(b).hexdigest()[:12],len(b)]+([1] if p.startswith(('src/','lib/')) or p=='index.html' else [])
  return dict(sorted(L.items()))
mo=round(sum(v[1] for k,v in liste().items() if not k.startswith('assets/uhd/'))/1e6/5+.49)*5
open(D+'/installer.html','w').write(open(I+'/web/installer.html').read().replace('__MO__',str(mo)))
L=liste();open(D+'/sw.js','w').write(open(I+'/web/sw.js').read().replace('/*LISTE*/{}',json.dumps(L,separators=(',',':'),ensure_ascii=False)))
print(len(L),'fichiers,',mo,'Mo hors connexion sur téléphone')
