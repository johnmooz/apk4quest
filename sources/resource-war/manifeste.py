# Le SDK d'Ubuntu s'arrête à Android 6 : on complète le manifeste compilé avec deux nouveautés d'Android 7,
# la taille de fenêtre (<layout> : maxWidth/maxHeight écrits dans la source deviennent defaultWidth/defaultHeight)
# et le changement de densité géré sans redémarrer l'activité.
import sys,struct
f=sys.argv[1];b=bytearray(open(f,'rb').read());p=8;ids=None;n=0
u=lambda o:struct.unpack_from('<I',b,o)[0]
while p<len(b):
  t,h,s=struct.unpack_from('<HHI',b,p)
  if t==0x180:
    ids=p+h
    m={0x0101011f:0x010104f4,0x01010120:0x010104f5}
    N=(s-h)//4;L=[u(ids+4*i) for i in range(N)]
    for i,v in enumerate(L):
      if v in m:struct.pack_into('<I',b,ids+4*i,m[v]);n+=1
  if t==0x102:
    a0,az,ac=struct.unpack_from('<HHH',b,p+h+8)
    for k in range(ac):
      o=p+h+a0+k*az;i=u(o+4)
      if i<N and L[i]==0x0101001f:struct.pack_into('<I',b,o+16,u(o+16)|0x1000|0x4000);n+=1
  p+=s
assert n==3,n
open(f,'wb').write(b)
