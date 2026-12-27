# habillage des menus : boutons bombés, papier, store en toile, fonds photo
import cv2,numpy as np
O='/home/claude/kermesse/menu/';E='/tmp/ess/';S=4;R=np.random.default_rng(2)
def rr(w,h,x0,y0,x1,y1,r):
    y,x=np.mgrid[:h,:w].astype('f4')+.5;cx=np.clip(x,x0+r,x1-r);cy=np.clip(y,y0+r,y1-r);return np.clip(r-np.hypot(x-cx,y-cy)+.5,0,1),np.hypot(x-cx,y-cy)-r
# bouton 9 tranches 96x96, marges 32 : ombre portée, tranche, face bombée. Gris, teinté par le jeu
def bouton(nom,enfonce=0):
    n=96*S;f=S;dy=5*S*(1-enfonce);sh,_=rr(n,n,6*f,12*f,90*f,92*f,20*f);sh=cv2.GaussianBlur(sh,(0,0),3.2*f)*.38
    base,_=rr(n,n,5*f,6*f,91*f,88*f,20*f);face,d=rr(n,n,5*f,4*f+5*f*enfonce,91*f,82*f+5*f*enfonce,20*f)
    y=np.linspace(0,1,n)[:,None]*np.ones((1,n));g=1.0-.13*y;g=np.where(y<.42,g+.05*(1-y/.42),g)
    lis=np.clip(1-np.abs(d+3.0*f)/(1.6*f),0,1)*np.clip(1-y*2.0,0,1)*.32;omb=np.clip(1-np.abs(d+1.2*f)/(2*f),0,1)*np.clip(y*2-1,0,1)*.10
    v=np.clip(g+lis-omb,0,1.0);L=np.where(face>.5,v,.62);a=np.maximum(np.maximum(base,face),sh);col=np.where(np.maximum(base,face)>.01,L,0)
    L=face*v+(1-face)*(.60*base);al=np.maximum(face,base);out=al*1+(1-al)*sh;c=np.where(out>0,(L)/np.maximum(out,1e-3),0)
    im=np.dstack([c*255]*3+[out*255]);im=cv2.resize(np.clip(im,0,255).astype('f4'),(96,96),interpolation=cv2.INTER_AREA);cv2.imwrite(O+nom+'.png',im.round().astype('u1'))
bouton('bouton');bouton('bouton_bas',1)
# panneau de papier crème 9 tranches 256 marges 60
n=256;sh,_=rr(n,n,16,22,240,244,30);sh=cv2.GaussianBlur(sh,(0,0),7)*.5;p,d=rr(n,n,14,12,242,238,30);y=np.linspace(0,1,n)[:,None]
c=np.dstack([np.full((n,n),.865)-.05*y,np.full((n,n),.952)-.035*y,np.full((n,n),1.)-.02*y])*(1+(R.random((n,n,1))-.5)*.012)
bord=np.clip(1-np.abs(d+5)/1.6,0,1)[...,None];c=c*(1-bord*.75)+np.array([.16,.62,.93])*bord*.75;lum=np.clip(1-np.abs(d+1.2)/1.6,0,1)[...,None];c=c*(1-lum*.5)+lum*.5
al=np.maximum(p,sh*(1-p));c=c*p[...,None];im=np.dstack([np.clip(c/np.maximum(al,1e-3)[...,None],0,1),al]);cv2.imwrite(O+'papier.png',(im*255).round().astype('u1'))
# carte sombre/blanche simple avec ombre (9 tranches 64)
n=64*S;sh,_=rr(n,n,5*S,8*S,59*S,60*S,14*S);sh=cv2.GaussianBlur(sh,(0,0),2.5*S)*.30;p,_=rr(n,n,4*S,4*S,60*S,58*S,14*S);y=np.linspace(0,1,n)[:,None]*np.ones((1,n));v=1-.05*y;al=p+(1-p)*sh;im=np.dstack([v*p/np.maximum(al,1e-3)]*3+[al]);cv2.imwrite(O+'carte.png',(cv2.resize(im.astype('f4'),(64,64),interpolation=cv2.INTER_AREA)*255).clip(0,255).round().astype('u1'))
# store en toile rayée
W,H=1280*2,150*2;nb=16;w=W/nb;A=np.zeros((H,W,4),'f4');y,x=np.mgrid[:H,:W].astype('f4');k=(x//w).astype(int);u=(x%w)/w;roug=np.array([.16,.23,.86]);cr=np.array([.88,.96,1.])
col=np.where((k%2==0)[...,None],roug,cr);cor=95*2;ray=w/2;bas=cor+np.sqrt(np.clip(ray**2-((u-.5)*w)**2,0,None))*.62
a=np.clip(bas-y+.5,0,1);pli=.86+.14*np.sin(u*np.pi)**.6;pente=1.06-.34*np.clip(y/cor,0,1)**1.5;v=np.where(y<cor,pente*(.94+.06*np.sin(u*np.pi)),(.70+.30*np.clip((y-cor)/20,0,1))*pli)
gr=cv2.GaussianBlur(R.random((H,W)).astype('f4'),(0,0),1.0);gr=(gr-gr.mean())*.22;c=np.clip(col*(v+gr)[...,None],0,1);ga=np.clip(1-np.abs(y-(bas-9))/3.0,0,1)[...,None]*(y>cor-4)[...,None];c=c*(1-ga)+np.array([.25,.70,.95])*ga
sh=cv2.GaussianBlur(a.astype('f4'),(0,0),9);sh=np.roll(sh,16,0);sh[:16]=1;sh*=.42;al=a+(1-a)*sh;A=np.dstack([c*(a/np.maximum(al,1e-3))[...,None],al]);A=cv2.resize(A.astype('f4'),(1280,150),interpolation=cv2.INTER_AREA);cv2.imwrite(O+'store.png',(A*255).clip(0,255).round().astype('u1'))
# fonds et vignettes
def cadre(f,w,h,b=0,box=None):
    im=cv2.imread(E+f)
    if box:im=im[box[1]:box[3],box[0]:box[2]]
    s=max(w/im.shape[1],h/im.shape[0]);im=cv2.resize(im,None,fx=s,fy=s,interpolation=cv2.INTER_AREA if s<1 else cv2.INTER_CUBIC);y=(im.shape[0]-h)//2;x=(im.shape[1]-w)//2;im=im[y:y+h,x:x+w];return cv2.GaussianBlur(im,(0,0),b) if b else im
f=cadre('lieu_foire.png',1280,800,5).astype('f4');yy,xx=np.mgrid[:800,:1280];vg=1-.45*np.clip(np.hypot((xx-640)/760,(yy-400)/520)-.3,0,1);cv2.imwrite(O+'fond.jpg',np.clip(f*vg[...,None]*1.15+8,0,255).astype('u1'),[1,88])
for n,s,b in(('solo','m_solo.png',None),('heberge','m_heberge.png',None),('rejoint','m_rejoint.png',None)):
    import os
    if os.path.exists(E+s):cv2.imwrite(O+n+'.jpg',cadre(s,704,380,0,b),[1,90])
