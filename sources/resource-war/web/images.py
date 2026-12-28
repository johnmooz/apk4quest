# Icônes, captures et QR code : images.py DEPOT_RESOURCEWAR SORTIE
import sys,os
from PIL import Image,ImageFilter,ImageDraw
import segno
R,D=sys.argv[1:3];os.makedirs(D,exist_ok=True);H=os.path.dirname(os.path.abspath(__file__))
s=Image.open(H+'/../../app/assets/b/superarme.webp').convert('RGBA');s=s.crop(s.getbbox());print(s.size)
def ic(n,part):
  N=1024;g=Image.new('RGBA',(N,N))
  d=ImageDraw.Draw(g)
  for y in range(N):
    t=y/N;d.line((0,y,N,y),fill=(int(10+150*t**2),int(20+52*t**2),int(40-8*t),255))
  l=Image.new('RGBA',(N,N));ImageDraw.Draw(l).ellipse((N*.18,N*.3,N*.82,N*.94),fill=(255,150,40,150));g.alpha_composite(l.filter(ImageFilter.GaussianBlur(110)))
  k=N*part/max(s.size);q=s.resize((round(s.width*k),round(s.height*k)),Image.LANCZOS)
  g.alpha_composite(q,((N-q.width)//2,(N-q.height)//2));return g.convert('RGB').resize((n,n),Image.LANCZOS)
ic(192,.94).save(D+'/icone-192.png');ic(512,.94).save(D+'/icone-512.png');ic(180,.94).save(D+'/icone-180.png');ic(512,.72).save(D+'/icone-masque.png')
for a,b in(('armee','1'),('laser','2')):Image.open(f'{R}/{a}.webp').convert('RGB').resize((1280,720),Image.LANCZOS).save(f'{D}/capture-{b}.jpg',quality=82)
segno.make('https://johnmooz.github.io/resourceWar/jeu/installer.html',error='m').save(D+'/qr.svg',scale=8,border=3,dark='#05080f',light='#ffffff')
