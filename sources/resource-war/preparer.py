# Copie allégée du jeu pour le casque : preparer.py SORTIE
import sys,os,shutil,glob,subprocess,io
from concurrent.futures import ProcessPoolExecutor
from PIL import Image
R=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','app');D=sys.argv[1]
def t(a):
  p,o,lv=a;i=Image.open(p).convert('RGB')
  if lv=='2':i=i.resize((max(1,round(i.width*.75)),max(1,round(i.height*.75))),Image.LANCZOS)
  i.save(o,'AVIF',quality=36 if lv=='2' else 34,speed=7,max_threads=1)
def main():
  shutil.rmtree(D,ignore_errors=True)
  shutil.copytree(R,D,ignore=lambda d,n:[x for x in n if x in('uhd','main.cjs','preload.cjs','package.json') or d.endswith('assets') and x=='musique' or os.path.basename(os.path.dirname(d))=='maps' and x in('1','2')])
  L=[]
  for p in glob.glob(R+'/assets/maps/*/[12]/*.webp'):
    m,lv,f=p.split('/')[-3:];o=f'{D}/assets/maps/{m}/{lv}/{f[:-5]}.avif';os.makedirs(os.path.dirname(o),exist_ok=True);L.append((p,o,lv))
  with ProcessPoolExecutor(2) as x:list(x.map(t,L,chunksize=8))
  os.makedirs(D+'/assets/musique')
  for p in glob.glob(R+'/assets/musique/*.ogg'):subprocess.run(['ffmpeg','-v','error','-y','-i',p,'-c:a','libvorbis','-q:a','2',D+'/assets/musique/'+os.path.basename(p)],check=True)
main()
