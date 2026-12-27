import numpy as np, cv2, os
R=np.random.default_rng(7);O='/home/claude/kermesse/tex/'
def bruit(n,b,seed,ax=1,ay=1):
    r=np.random.default_rng(seed);f=np.fft.fft2(r.standard_normal((n,n)))
    fx=np.fft.fftfreq(n)[None]*n*ax;fy=np.fft.fftfreq(n)[:,None]*n*ay;k=np.hypot(fx,fy);k[0,0]=1
    a=np.real(np.fft.ifft2(f/k**b));a-=a.mean();return a/a.std()
def bande(n,lo,hi,seed):
    r=np.random.default_rng(seed);f=np.fft.fft2(r.standard_normal((n,n)));k=np.hypot(np.fft.fftfreq(n)[None]*n,np.fft.fftfreq(n)[:,None]*n)
    f*=np.exp(-((np.log(k+1e-3)-np.log((lo*hi)**.5))/(np.log(hi/lo)/2))**2);a=np.real(np.fft.ifft2(f));return a/a.std()
def s(x):return 1/(1+np.exp(-x))
def sauve(nom,h,force,c):
    # c : couleur 0..1 (n,n,3) RGB ; h : relief
    gx=(np.roll(h,-1,1)-np.roll(h,1,1))*force;gy=(np.roll(h,-1,0)-np.roll(h,1,0))*force
    nz=1/np.sqrt(gx**2+gy**2+1);N=np.dstack([-gx*nz,gy*nz,nz])*.5+.5
    cv2.imwrite(O+nom+'.jpg',(np.clip(c,0,1)*255).astype('u1')[...,::-1],[1,88]);cv2.imwrite(O+nom+'_n.jpg',(N*255).astype('u1')[...,::-1],[1,88])
def col(a,b,t):t=np.clip(t,0,1)[...,None];return np.array(a)*(1-t)+np.array(b)*t
n=512
# les textures sont claires et presque neutres : la couleur vient des sommets
def brins():
    im=np.zeros((n,n),'f4');r=np.random.default_rng(3)
    for i in range(9000):
        x,y=r.integers(0,n,2);l=r.integers(8,22);a=r.normal(-np.pi/2,.7);v=float(.35+.65*i/9000*r.uniform(.6,1.1))
        dx,dy=int(np.cos(a)*l),int(np.sin(a)*l)
        for ox in(-n,0,n):
            for oy in(-n,0,n):
                if -30<x+ox<n+30 and -30<y+oy<n+30:cv2.line(im,(int(x+ox),int(y+oy)),(int(x+ox+dx),int(y+oy+dy)),v,1,cv2.LINE_AA)
    return im
b=brins();g=bruit(n,1.6,1);sauve('herbe',b,1.6,col([.38,.46,.26],[1.,1.,.72],b*.8+g*.09))
h=bande(n,60,200,2)*.35+bruit(n,1.3,3)*.6;w=np.sin(np.arange(n)[:,None]/n*2*np.pi*9+bruit(n,2.2,5)*1.3)
sauve('sable',h*.5+w*.55,.5,col([.80,.76,.68],[1,.99,.95],s(h*.8+w*.35)))
def cail(k,seed):
    r=np.random.default_rng(seed);p=r.uniform(0,n,(k,2));best=np.full((n,n),1e9);sec=best.copy();idx=np.zeros((n,n),int);Y,X=np.mgrid[:n,:n]
    for i,(x,y) in enumerate(p):
        dx=np.abs(X-x);dx=np.minimum(dx,n-dx);dy=np.abs(Y-y);dy=np.minimum(dy,n-dy);d=np.hypot(dx,dy);m=d<best;sec=np.where(m,best,np.minimum(sec,d));idx[m]=i;best=np.where(m,d,best)
    return best,sec,idx,r.uniform(0,1,k)
d1,d2,ix,t=cail(1500,4);e=np.clip((d2-d1)/5,0,1);sauve('gravier',e,1.5,col([.5,.47,.43],[1,.97,.92],e*.55+t[ix]*.5-.1))
h=bruit(n,1.9,8);sauve('neige',h*.8+bande(n,100,240,9)*.12,.9,col([.86,.9,.97],[1,1,1],s(h*1.2)))
def bois(lames,seed,joint=1):
    r=np.random.default_rng(seed);im=np.zeros((n,n));L=n//lames;H=np.zeros((n,n))
    f=bruit(n,1.15,seed,ax=1,ay=14)  # fil allongé suivant y
    for i in range(lames):
        g=np.roll(f,r.integers(0,n),0)[:,i*L:(i+1)*L]
        v=g*.10+r.normal(0,.13);im[:,i*L:(i+1)*L]=v
        e=np.minimum(np.arange(L),L-1-np.arange(L));H[:,i*L:(i+1)*L]=np.clip(e/2.5,0,1)*3*joint+g*.12
        if joint:im[:,i*L:(i+1)*L]-=.55*(e<1.5)
        q=r.integers(0,n);
        if joint and lames>3:im[q-1:q+1,i*L:(i+1)*L]-=.5
    return im,H
v,H=bois(4,11);sauve('bois',H,.55,col([.45,.40,.34],[1,.97,.92],.62+v))
v,H=bois(12,12);sauve('parquet',H*.4,.3,col([.6,.52,.42],[1,.97,.92],.7+v*.9))
v,H=bois(1,13,0);sauve('fil',H,.3,col([.5,.44,.36],[1,.97,.92],.62+v*1.2))
d1,d2,ix,t=cail(60,14);e=np.clip((d2-d1)/9,0,1);nn=bruit(n,1.2,15);sauve('pierre',e*1.6+nn*.18,1.1,col([.42,.41,.40],[1,.98,.95],e*.5+t[ix]*.28+nn*.07+.1))
br=np.ones((n,n));H=np.zeros((n,n));r=np.random.default_rng(16)
for j in range(16):
    for i in range(8):
        y0=j*32;x0=(i*64+(j%2)*32)%n;v=r.uniform(.55,1);ys=slice(y0+2,y0+30)
        xs=(np.arange(x0+2,x0+62))%n;br[ys][:,xs]=v
        for yy in range(y0+2,y0+30):br[yy,xs]=v;H[yy,xs]=1
br=np.where(H>0,br,.95);H=cv2.GaussianBlur(np.tile(H,(3,3)),(5,5),1.2)[n:2*n,n:2*n];sauve('brique',H*1.4+nn*.12,1.1,np.where((H>.5)[...,None],col([.5,.42,.4],[1,.95,.9],br*.8+nn*.08),col([.8,.8,.8],[1,1,1],s(nn))))
h=bande(n,120,250,17);sauve('feutre',h,.16,col([.9,.9,.9],[1,1,1],s(h)))
d1,d2,ix,t=cail(700,18);e=np.clip(1-d1/14,0,1);sauve('feuille',e*2,.9,col([.42,.42,.42],[1,1,.97],e*.75+t[ix]*.35-.05+bruit(n,1.7,19)*.09))
h=np.zeros((n,n));r=np.random.default_rng(20);Y,X=np.mgrid[:n,:n]
for i in range(70):
    x,y=r.uniform(0,n,2);R0=r.pareto(1.6)*7+4;R0=min(R0,60);dx=np.abs(X-x);dx=np.minimum(dx,n-dx);dy=np.abs(Y-y);dy=np.minimum(dy,n-dy);d=np.hypot(dx,dy)/R0
    h+=np.where(d<1,-(1-d**2)*.9,0)*R0/12+np.exp(-((d-1)/.22)**2)*R0/26
sauve('lune',h+bruit(n,1.5,21)*.12,1.0,col([.62,.62,.63],[1,1,.98],.55+h*.12+bruit(n,1.3,22)*.12))
h=bruit(n,1.0,23);sauve('uni',h,.05,col([.93,.93,.93],[1,1,1],s(h)))
g=np.zeros((n,n));
for k in range(0,n,128):g[max(0,k-2):k+3]=1;g[:,max(0,k-2):k+3]=1
g[-2:]=1;g[:,-2:]=1;gl=cv2.GaussianBlur(np.tile(g,(3,3)),(0,0),5)[n:2*n,n:2*n];cv2.imwrite(O+'grille.jpg',(np.clip(g+gl*1.2,0,1)*255).astype('u1'),[1,90])
d1,d2,ix,t=cail(1,1)
c=(np.indices((n,n))//64).sum(0)%2;sauve('damier',c*0+nn*.05,.3,col([.25,.22,.2],[1,.97,.9],c*.95+nn*.03))
# écorce
f=bruit(n,1.3,30,ax=1,ay=5);sauve("ecorce",f,.9,col([.35,.32,.3],[1,.95,.88],s(f*.9)))
# ---- ciels panoramiques
W,Hh=2048,1024
u=np.linspace(0,1,W,endpoint=False)[None]*2*np.pi;el=(np.pi/2-np.linspace(0,np.pi,Hh))[:,None]
def nuages(seed,couv,dur=1.):
    # projection sur un plafond de nuages + couture propre : bruit 3D par somme de sinus filtrés
    B=bruit(1024,1.75,seed);B2=bruit(1024,1.2,seed+50);se=np.maximum(np.sin(el),.02);k=1/(se+.12)
    x=np.cos(u)*np.cos(el)*k;y=np.sin(u)*np.cos(el)*k
    mx=((x*105+512)%1024).astype('f4');my=((y*105+512)%1024).astype('f4')
    a=cv2.remap(B.astype('f4'),mx,my,1,borderMode=cv2.BORDER_WRAP)+.28*cv2.remap(B2.astype('f4'),(mx*3)%1024,(my*3)%1024,1,borderMode=cv2.BORDER_WRAP)
    t=np.clip((a-couv)*dur,0,1);return t*np.clip((el-.02)*7,0,1),np.clip((a-couv)*.55,0,1)
def ciel(nom,haut,bas,sol,sun=None,nu=None,ombre=(.62,.66,.74),blanc=(1,1,1),etoiles=0,extra=None):
    t=np.clip(el/(np.pi/2),0,1)**.55;t=np.broadcast_to(t,(Hh,W));c=col(bas,haut,t)
    if etoiles:
        r=np.random.default_rng(5);m=np.zeros((Hh,W),'f4')
        for i in range(etoiles):
            z=r.uniform(-.1,1);y=int((np.pi/2-np.arcsin(z))/np.pi*Hh);m[min(y,Hh-1),r.integers(0,W)]=r.pareto(2)*.3+.25
        m=np.clip(cv2.GaussianBlur(m,(0,0),.75)*4,0,1.2);vl=np.exp(-((el-.9*np.sin(u+1))/.28)**2)*.10*(1+.6*nuages(3,-.5)[1]);c=c+m[...,None]+vl[...,None]*np.array([.8,.85,1])
    if sun:
        az,e,cs,sz,halo=sun;d=np.sin(el)*np.sin(e)+np.cos(el)*np.cos(e)*np.cos(u-az);an=np.arccos(np.clip(d,-1,1))
        c=c+(np.exp(-(an/halo))*.55)[...,None]*np.array(cs);D=np.clip((sz-an)/.004,0,1)
    if nu:
        a,ep=nuages(nu[0],nu[1],nu[2]);cc=col(blanc,ombre,ep*1.1)
        if sun:cc=cc+(np.exp(-an/.5)*.35)[...,None]*np.array(cs)
        c=c*(1-a[...,None]*.93)+cc*a[...,None]*.93
    if sun:c=c*(1-D[...,None])+np.array([1,1,1])*D[...,None]
    if extra:c=extra(c)
    bs=np.clip(-el/.05,0,1);bs=np.broadcast_to(bs,(Hh,W));c=c*(1-bs[...,None])+np.array(sol)*bs[...,None]
    c=c+np.random.default_rng(1).normal(0,.004,(Hh,W,1));cv2.imwrite(O+'ciel_'+nom+'.jpg',(np.clip(c,0,1)*255).astype('u1')[...,::-1],[1,90])
S=(2.2,.85,(1,.95,.8),.03,.35)
ciel('jardin',(.20,.45,.82),(.72,.86,.96),(.35,.45,.25),S,(1,.35,1.1))
ciel('plage',(.10,.42,.85),(.66,.88,.97),(.75,.68,.5),(2.2,1.,(1,.96,.85),.032,.4),(2,.95,1.2))
ciel('camping',(.20,.28,.55),(.98,.66,.42),(.22,.25,.18),(2.2,.22,(1,.6,.25),.035,.45),(3,.35,1.),(.55,.36,.42),(1,.78,.62))
ciel('paris',(.30,.46,.76),(.98,.84,.70),(.4,.4,.36),(2.2,.5,(1,.8,.5),.03,.45),(4,.2,.9),(.62,.58,.66),(1,.94,.86))
ciel('bretagne',(.38,.52,.68),(.82,.88,.90),(.3,.38,.4),(2.2,.7,(.9,.9,.8),.026,.5),(5,-.35,.7),(.52,.57,.63),(.96,.97,.98))
ciel('montagne',(.10,.32,.74),(.70,.85,.97),(.85,.9,.97),(2.2,.7,(1,.97,.88),.03,.32),(6,.9,1.2))
ciel('egypte',(.25,.48,.78),(.97,.86,.66),(.78,.62,.4),(2.2,.75,(1,.88,.6),.036,.6),(7,1.5,.8))
ciel('japon',(.55,.55,.80),(1,.80,.78),(.45,.42,.36),(2.2,.3,(1,.7,.55),.04,.5),(8,.5,.8),(.72,.55,.66),(1,.90,.90))
ciel('foire',(.015,.02,.07),(.12,.08,.20),(.05,.05,.07),None,(9,.8,.5),(.06,.05,.1),(.16,.12,.22),1600)
def terre(c):
    az,e,ra=1.75+np.pi,.62,.17;d=np.sin(el)*np.sin(e)+np.cos(el)*np.cos(e)*np.cos(u-az);an=np.arccos(np.clip(d,-1,1))
    X=np.clip(np.sin(u-az)*np.cos(el)/np.sin(ra),-1,1);Y=np.clip((np.sin(el)*np.cos(e)-np.cos(el)*np.sin(e)*np.cos(u-az))/np.sin(ra),-1,1);Z=np.sqrt(np.clip(1-X**2-Y**2,0,1))
    B=bruit(1024,1.8,77).astype('f4');q=cv2.remap(B,((np.arctan2(X,Z)*170+500)%1024).astype('f4'),((np.arcsin(Y)*170+500)%1024).astype('f4'),1)
    N=cv2.remap(bruit(1024,1.6,78).astype('f4'),((np.arctan2(X,Z)*230+300)%1024).astype('f4'),((np.arcsin(Y)*330+500)%1024).astype('f4'),1)
    k=col([.05,.18,.45],[.22,.40,.16],(q-.35)*8);k=k*(1-np.clip((N-.3)*1.6,0,.95)[...,None])+np.clip((N-.3)*1.6,0,.95)[...,None]
    l=np.clip(X*-.55+Y*.4+Z*.72,0.02,1);m=np.clip((ra-an)/.004,0,1);k=k*l[...,None]*1.25
    c=c+(np.exp(-np.clip(an-ra,0,9)/.02)*.35*(an>ra))[...,None]*np.array([.3,.55,1]);return c*(1-m[...,None])+k*m[...,None]
ciel('lune',(0,0,.005),(0,0,.01),(.2,.2,.2),None,None,etoiles=3000,extra=terre)
