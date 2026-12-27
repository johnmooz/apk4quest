# textures dessinées des objets de jeu : ballons, boule marbrée, chair des fruits, plateau de flipper
import cv2,numpy as np,sys
O='/home/claude/kermesse/tex/';R=np.random.default_rng(8)
def bruit(h,w,s,o=5,tile=True):
    r=np.zeros((h,w),'f4');a=1.;t=0
    for k in range(o):
        n=max(2,int(s*2**k));g=R.random((max(2,n*h//w),n)).astype('f4');g=np.pad(g,((2,2),(2,2)),'wrap');z=cv2.resize(g,(int(w*(n+4)/n),int(h*(g.shape[0])/(g.shape[0]-4))),interpolation=cv2.INTER_CUBIC);y0=(z.shape[0]-h)//2;x0=(z.shape[1]-w)//2;r+=a*z[y0:y0+h,x0:x0+w];t+=a;a*=.5
    return r/t
def normale(h,f):
    gx=(np.roll(h,-1,1)-np.roll(h,1,1))*f;gy=(np.roll(h,-1,0)-np.roll(h,1,0))*f;n=np.dstack([-gx,gy,np.ones_like(h)]);n/=np.linalg.norm(n,axis=2,keepdims=True);return ((n*.5+.5)*255).astype('u1')[...,::-1]
def sauve(n,a,q=93):cv2.imwrite(O+n+'.jpg',(np.clip(a,0,1)*255).astype('u1')[...,::-1] if a.ndim==3 else (np.clip(a,0,1)*255).astype('u1'),[1,q])
W,H=1024,512;v,u=np.mgrid[:H,:W].astype('f4');th=(u+.5)/W*2*np.pi;ph=(v+.5)/H*np.pi;P=np.dstack([np.sin(ph)*np.cos(th),np.cos(ph),np.sin(ph)*np.sin(th)])
# foot : icosaèdre tronqué
g=(1+5**.5)/2;V=np.array([[0,s,t*g] for s in(-1,1) for t in(-1,1)]);V=np.concatenate([V,V[:,[2,0,1]],V[:,[1,2,0]]]);V/=np.linalg.norm(V,axis=1,keepdims=True)
F=[];n=len(V);d=V@V.T
for a in range(n):
    for b in range(a+1,n):
        for c in range(b+1,n):
            if min(d[a,b],d[b,c],d[a,c])>.4:F.append(V[[a,b,c]].sum(0))
F=np.array(F);F/=np.linalg.norm(F,axis=1,keepdims=True);C=np.concatenate([V*1.0,F]);w=np.concatenate([np.full(12,.0),np.full(20,.0)])
co=P.reshape(-1,3)@C.T; # plans tangents : pentagones à cos(angle) relatif
dist=np.concatenate([np.full(12,1.0),np.full(20,.9770)]);val=co/dist;val[:,:12]*=.982
o=np.sort(val,1);k=val.argmax(1).reshape(H,W);e=(o[:,-1]-o[:,-2]).reshape(H,W);cout=np.clip(e/.016,0,1);pent=k<12
gr=bruit(H,W,40,3);col=np.where(pent,.045,.93)*(.92+.12*gr);col=col*(.45+.55*cout**.6);sauve('t_foot',np.dstack([col]*3));h=np.clip(e/.05,0,1)**.45*1.0+gr*.05;cv2.imwrite(O+'t_foot_n.jpg',normale(cv2.GaussianBlur(h,(0,0),1.2),5),[1,93])
# basket : 8 panneaux
x,y,z=P[...,0],P[...,1],P[...,2];l=np.minimum(np.abs(y),np.abs(x));cb=np.abs(np.hypot(x-0*x,1.0*y*0+z)-0);
c1=np.abs(np.arccos(np.clip(z,-1,1))-.80);c2=np.abs(np.arccos(np.clip(-z,-1,1))-.80);l=np.minimum(l,np.minimum(c1,c2));li=np.clip((l-.012)/.010,0,1)
pt=R.random((H//4,W//4)).astype('f4');yy,xx=np.mgrid[:H,:W];cel=np.sin(xx*1.05)*np.sin(yy*1.05+ (xx//6)*.0);peb=cv2.GaussianBlur(np.clip(cel,0,1).astype('f4'),(0,0),.6)
col=(.72+.16*bruit(H,W,6,4)+.12*peb)*(.10+.90*li);sauve('t_basket',np.dstack([col]*3));cv2.imwrite(O+'t_basket_n.jpg',normale(cv2.GaussianBlur((li*.9+peb*.16*li).astype('f4'),(0,0),.7),3.2),[1,93])
# marbre de boule de bowling
a=bruit(H,W,4,6);b=bruit(H,W,3,6);m=np.sin((a*9+b*7)*2.2)*.5+.5;m=m**1.6;fi=np.clip(1-np.abs(np.sin(a*22+b*9))*7,0,1);sauve('t_marbre',np.dstack([np.clip(.30+.62*m+.35*fi,0,1)]*3))
# chairs de fruits : 4x2 tuiles de 256
N=512;yy,xx=np.mgrid[:N,:N];X=(xx-N/2+.5)/(N/2);Y=(yy-N/2+.5)/(N/2);r=np.hypot(X,Y);t=np.arctan2(Y,X);T=[]
no=bruit(N,N,14,5);n2=bruit(N,N,60,3)
def mix(a,b,k):k=np.clip(k,0,1)[...,None];return a*(1-k)+b*k
def pep(im,L,la,lo,c):
    for (rr,an) in L:
        px,py=rr*np.cos(an),rr*np.sin(an);dx,dy=X-px,Y-py;a=dx*np.cos(an)+dy*np.sin(an);b=-dx*np.sin(an)+dy*np.cos(an);d=np.hypot(a/lo,b/(la*(1-.45*np.clip(a/lo,-1,1))));im=mix(im,np.array(c)*(1+.6*np.clip(-a/lo-b/la,0,1))[...,None],(1-d)*14)
    return im
f=np.ones((N,N,3))
# pastèque
im=f*np.array([.80,.10,.12])*(.75+.5*no)[...,None];im=mix(im,f*np.array([.93,.50,.45]),(r-.80)*14);im=mix(im,f*np.array([.90,.95,.80]),(r-.86)*22);im=mix(im,f*np.array([.22,.45,.16]),(r-.95)*40);im=pep(im,[(.55+.13*R.random(),k*2*np.pi/15+R.random()*.2) for k in range(15)]+[(.33,k*2*np.pi/8+.2) for k in range(8)],.022,.042,[.05,.03,.03]);T.append(im)
# mangue
im=f*np.array([.98,.66,.12])*(.82+.36*no)[...,None];im=mix(im,f*np.array([.90,.48,.08]),(np.abs(np.sin(t*24+no*6))-.75)*2*(r>.4));im=mix(im,f*np.array([.90,.78,.50])*(.8+.4*n2)[...,None],(.42-np.hypot(X/1.0,Y/.55))*14);im=mix(im,f*np.array([.85,.40,.10]),(r-.95)*40);T.append(im)
# pomme
im=f*np.array([.96,.92,.72])*(.92+.14*no)[...,None];im=mix(im,f*np.array([.88,.86,.58]),1-np.abs(r-(.40+.07*np.cos(5*t)))*30);im=mix(im,f*np.array([.80,.74,.48]),(.14-r)*20);im=pep(im,[(.17,k*2*np.pi/5) for k in range(5)],.045,.085,[.22,.11,.05]);im=mix(im,f*np.array([.72,.08,.08]),(r-.955)*50);T.append(im)
def agrume(ch,pe,ec,ns):
    im=f*np.array(ch)*(.78+.45*no)[...,None];st=np.abs(np.sin(t*70+no*20))*.10;im=im*(1-st)[...,None]+st[...,None]*np.array(pe);seg=np.abs(((t/(2*np.pi)*ns)%1)-.5)*2;im=mix(im,f*np.array(pe),((seg-1)*r*np.pi/ns*1.0+.028)*50);im=mix(im,f*np.array(pe),(.08-r)*30);im=mix(im,f*np.array(pe),(r-.86)*30);return mix(im,f*np.array(ec),(r-.94)*40)
T.append(agrume([.98,.88,.35],[.99,.97,.82],[.96,.80,.10],10))
# kiwi
im=f*np.array([.45,.68,.14])*(.8+.4*no)[...,None];im=mix(im,f*np.array([.72,.85,.35]),(np.abs(np.sin(t*20+no*2))-.55)*1.6*(r>.28)*(r<.85));im=mix(im,f*np.array([.93,.95,.75]),(.24+.03*np.cos(9*t)-r)*16);im=pep(im,[(.36+.07*(k%2)+.03*R.random(),k*2*np.pi/40) for k in range(40)],.018,.036,[.05,.04,.03]);im=mix(im,f*np.array([.38,.26,.14]),(r-.95)*40);T.append(im)
T.append(agrume([.70,.86,.35],[.90,.96,.72],[.28,.55,.12],9))
# grenade
im=f*np.array([.95,.86,.62])*(.9+.2*no)[...,None]
for q in range(230):
    rr=.86*np.sqrt(R.random());an=R.random()*2*np.pi
    if abs(((an/(2*np.pi)*6)%1)-.5)>.40 or rr<.12:continue
    px,py=rr*np.cos(an),rr*np.sin(an);d=np.hypot(X-px,Y-py)/(.048+.018*R.random());im=mix(im,f*np.array([.72,.03,.10])*(1.5-.8*d+1.2*np.clip(.35-np.hypot(X-px+.016,Y-py+.016)/.03,0,1))[...,None],(1-d)*7)
im=mix(im,f*np.array([.70,.12,.12]),(r-.93)*40);T.append(im)
# coco
im=f*np.array([.97,.97,.94])*(.95+.08*no)[...,None];im=mix(im,f*np.array([.80,.82,.80]),(.62-r)*10);im=im*(1-.35*np.clip((.62-r)*2,0,1))[...,None];im=mix(im,f*np.array([.35,.22,.13])*(.7+.6*n2)[...,None],(r-.90)*40);T.append(im)
A=np.zeros((1024,2048,3));
for i,im in enumerate(T):A[(i//4)*512:(i//4)*512+512,(i%4)*512:(i%4)*512+512]=np.clip(im,0,1)
sauve('t_fruits',A);h=cv2.cvtColor((A*255).astype('u1'),cv2.COLOR_RGB2GRAY).astype('f4')/255;cv2.imwrite(O+'t_fruits_n.jpg',cv2.resize(normale(cv2.GaussianBlur(h,(0,0),1.5),3),(1024,512),interpolation=3),[1,92])
# décor du stand des taupes : ciel et collines photographiés
a=cv2.imread(O+'ciel_jardin.jpg');c=a[560:1080,1500:2180];cv2.imwrite(O+'t_panneau.jpg',cv2.resize(c,(512,384),interpolation=3),[1,92])
