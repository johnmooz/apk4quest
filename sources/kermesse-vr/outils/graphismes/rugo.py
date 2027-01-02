# Cartes de matière (PBR) : rouge = creux ombrés, vert = rugosité, à partir des relevés photo CC0
import cv2,numpy as np,glob,re
X='/home/claude/lib/x/';O='/home/claude/kermesse/tex/'
D=dict(re.findall(r"'(\w+)':'(\w+)'",open('/home/claude/gen/v2/mat.py').read().split('PET=')[0]))
G=set('parquet damier pave lattes planches brique gres moellon planche2 gravier tuile'.split())
def g1(*m):
    for p in m:
        l=glob.glob(X+p)
        if l:return cv2.imread(l[0])[:,:,::-1].astype('f4')/255
for k,s in D.items():
    a=g1(s+'/1*/*_arm_1k.jpg')
    if a is not None:ao,ru=a[:,:,0],a[:,:,1]
    else:
        r=g1(s+'/1*/*Roughness.jpg',s+'/1*/*_rough_1k.jpg');o=g1(s+'/1*/*AmbientOcclusion.jpg',s+'/1*/*_ao_1k.jpg');ru=r[:,:,1];ao=o[:,:,1] if o is not None else np.ones_like(ru)
    t=512 if k in G else 256
    ru=cv2.resize(ru,(t,t),interpolation=3);ao=cv2.resize(ao,(t,t),interpolation=3)
    d=ru-ru.mean();e=d.std()+1e-4;d*=min(.13/e,2.5)
    im=np.stack([np.zeros_like(ao),np.clip(.7+d,.12,1),np.clip(ao/np.percentile(ao,92),0,1)],2)
    cv2.imwrite(O+k+'_r.jpg',(im*255).round().astype('u1'),[1,92]);print(k,t,round(float(ru.std()),3),round(float(ao.mean()),2))
