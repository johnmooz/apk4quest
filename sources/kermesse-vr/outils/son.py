import numpy as np, subprocess, os, sys
from scipy.signal import lfilter, butter, fftconvolve
SR=32000;O='/home/claude/kermesse/son/';TAU=2*np.pi
R=np.random.default_rng(1)
def mf(m):return 440*2**((m-69)/12)
def env(n,a,d,s,r,rel):
    # rel : durée tenue
    t=np.arange(n)/SR;e=np.where(t<a,t/max(a,1e-4),s+(1-s)*np.exp(-(t-a)/max(d,1e-4)));return e*np.where(t>rel,np.exp(-(t-rel)/max(r,1e-3)),1)
def pince(f,dur,br=.5,dec=.996,seed=0):
    n=int(SR*dur);N=SR/f-.5;Ni=int(N);fr=N-Ni;r=np.random.default_rng(int(f*10)+seed);x=np.zeros(n);b=r.uniform(-1,1,Ni+2)[:n];b=lfilter([br],[1,-(1-br)],b);x[:len(b)]=b
    x-=np.concatenate([np.zeros(int(Ni*.13)+1),x])[:n]*.7
    a=np.zeros(Ni+3);a[0]=1;g=dec**(110/f*2 if f>110 else 1);a[Ni]=-g*.5*(1-fr);a[Ni+1]=-g*.5;a[Ni+2]=-g*.5*fr
    y=lfilter([1],a,x);return y/(np.abs(y).max()+1e-9)*np.minimum(1,(n-np.arange(n))/(.03*SR))
def ph(f,n,vib=0,vf=5.5,dl=.2):
    t=np.arange(n)/SR;v=1+vib*np.sin(TAU*vf*t)*np.clip((t-dl)*4,0,1);return TAU*np.cumsum(f*v)/SR
def accordeon(f,d,v=1):
    n=int(SR*(d+.12));y=0
    for de in(-.0045,0,.005):
        p=ph(f*(1+de),n,.0015)
        y=y+sum(np.sin(k*p+k*.3)*a for k,a in((1,1),(2,.75),(3,.55),(4,.42),(5,.28),(6,.2),(8,.12)) if f*k<SR/2.2)
    return y*env(n,.03,.3,.85,.05,d)*.22
def flute(f,d,v=1):
    n=int(SR*(d+.15));p=ph(f,n,.006);nb=lfilter(*butter(2,[min(.9,f/SR*1.6),min(.95,f/SR*2.6)],'band'),np.random.default_rng(3).normal(0,1,n))
    return (np.sin(p)+.28*np.sin(2*p)+.1*np.sin(3*p)+nb*.10)*env(n,.05,.2,.85,.07,d)*.5
def anche(f,d,v=1):  # bombarde / harmonica / hautbois
    n=int(SR*(d+.1));p=ph(f,n,.005);return sum(np.sin(k*p)*a for k,a in((1,.5),(2,.9),(3,1),(4,.6),(5,.5),(6,.3),(7,.2)) if f*k<SR/2.2)*env(n,.025,.2,.8,.04,d)*.2
def cloche(f,d,v=1):
    n=int(SR*max(d,1.6));t=np.arange(n)/SR;return sum(np.sin(TAU*f*k*t)*a*np.exp(-t*q) for k,a,q in((1,1,2.6),(2,.5,3.5),(3,.25,5),(4.16,.2,8),(5.43,.12,11)) if f*k<SR/2.2)*.5*np.minimum(1,(n-np.arange(n))/2000)
def marimba(f,d,v=1):
    n=int(SR*.9);t=np.arange(n)/SR;return (np.sin(TAU*f*t)*np.exp(-t*6)+.35*np.sin(TAU*f*3.93*t)*np.exp(-t*18)+.1*np.sin(TAU*f*9.2*t)*np.exp(-t*40))*.8
def acier(f,d,v=1):
    n=int(SR*1.1);t=np.arange(n)/SR;i=np.exp(-t*7)*1.6;return np.sin(TAU*f*t+i*np.sin(TAU*f*2.0*t)+.3*np.sin(TAU*f*3.01*t))*np.exp(-t*4)*np.minimum(1,t*300)*.7
def piano(f,d,v=1):
    n=int(SR*(d+.3));t=np.arange(n)/SR;q=1+f/500;return sum(np.sin(TAU*f*k*np.sqrt(1+.0004*k*k)*t+k)*a*np.exp(-t*(1.1+.5*k)*q) for k,a in((1,1),(2,.6),(3,.4),(4,.25),(5,.18),(6,.1),(7,.06)) if f*k<SR/2.2)*np.where(t>d,np.exp(-(t-d)*14),1)*np.minimum(1,t*400)*.5
def epiano(f,d,v=1):
    n=int(SR*(d+.3));t=np.arange(n)/SR;return np.sin(TAU*f*t+1.3*np.exp(-t*4)*np.sin(TAU*f*t)+.25*np.exp(-t*20)*np.sin(TAU*f*14*t))*np.exp(-t*1.6)*np.where(t>d,np.exp(-(t-d)*12),1)*np.minimum(1,t*400)*.6
def nappe(f,d,v=1):
    n=int(SR*(d+.8));y=0
    for de in(-.004,.0,.0045):
        p=ph(f*(1+de),n);y=y+sum(np.sin(k*p+de*900*k)/k**1.5 for k in range(1,9) if f*k<SR/2.2)
    return y*env(n,min(.6,d*.4),1,.9,.35,d)*.2
def scie(f,d,v=1,co=3000):
    n=int(SR*(d+.08));y=0
    for de in(-.006,.0,.006):
        p=(np.cumsum(np.full(n,f*(1+de)))/SR+de*70)%1;y=y+2*p-1
    b,a=butter(2,min(.95,co/SR*2));return lfilter(b,a,y)*env(n,.005,.18,.45,.05,d)*.28
def carre(f,d,v=1):
    n=int(SR*(d+.04));p=ph(f,n);return sum(np.sin(k*p)/k for k in(1,3,5,7,9) if f*k<SR/2.2)*env(n,.004,.15,.5,.03,d)*.5
def basse(f,d,v=1):return pince(f,d+.25,.25,.9985)*np.where(np.arange(int(SR*(d+.25)))/SR>d,np.exp(-(np.arange(int(SR*(d+.25)))/SR-d)*18),1)*.95
def bsyn(f,d,v=1):return scie(f,d,v,700)*1.6
def guitare(f,d,v=1):return pince(f,min(2.4,d+1.2),.55,.997)*.7
def banjo(f,d,v=1):return pince(f,.7,.95,.985)*.6
def oud(f,d,v=1):return pince(f,min(1.6,d+.8),.4,.99)*.75
def koto(f,d,v=1):return pince(f,2.0,.8,.995)*.65
def uku(f,d,v=1):return pince(f,.6,.5,.98)*.55
def coup(k):
    r=np.random.default_rng(5);n=int(SR*.35);t=np.arange(n)/SR;w=r.normal(0,1,n)
    hp=lambda c,x:lfilter(*butter(2,c/SR*2,'high'),x);bp=lambda a,b,x:lfilter(*butter(2,[a/SR*2,b/SR*2],'band'),x)
    if k=='k':return np.sin(TAU*(48*t+9*(1-np.exp(-t*28))))*np.exp(-t*11)*1.1
    if k=='s':return (bp(900,6000,w)*np.exp(-t*20)*.9+np.sin(TAU*185*t)*np.exp(-t*26)*.5)
    if k=='h':return hp(8000,w)*np.exp(-t*60)*.45
    if k=='o':return hp(7000,w)*np.exp(-t*13)*.35
    if k=='b':return bp(2500,9000,w)*np.exp(-t*30)*.35       # balai
    if k=='c':return bp(1000,4500,w)*(np.exp(-t*26)+np.exp(-np.abs(t-.012)*400)*.6)*.8 # clap
    if k=='d':return (np.sin(TAU*(95*t+4*(1-np.exp(-t*30))))*np.exp(-t*9)+bp(300,1500,w)*np.exp(-t*60)*.4) # doum
    if k=='t':return bp(1800,5500,w)*np.exp(-t*45)*.8+np.sin(TAU*420*t)*np.exp(-t*50)*.4 # tek
    if k=='T':
        n=int(SR*1.4);t=np.arange(n)/SR;return np.sin(TAU*(58*t+3*(1-np.exp(-t*18))))*np.exp(-t*3.6)*1.2+bp(100,900,r.normal(0,1,n))*np.exp(-t*30)*.6 # taiko
    if k=='w':return (np.sin(TAU*1100*t)+.6*np.sin(TAU*1720*t))*np.exp(-t*55)*.5 # bois
    if k=='m':return hp(5000,w)*np.exp(-np.abs(t-.03)*60)*.3 # maracas
COUPS={k:coup(k) for k in'kshobcdtTwm'}
GAM={'maj':[0,2,4,5,7,9,11],'min':[0,2,3,5,7,8,10],'dor':[0,2,3,5,7,9,10],'phr':[0,1,4,5,7,8,10],'mix':[0,2,4,5,7,9,10],'ins':[0,1,5,7,8],'blues':[0,3,5,6,7,10],'penta':[0,2,4,7,9]}
class Mor:
    def __init__(s,bpm,temps,mes,ton,gam,swing=0):
        s.b=60/bpm;s.temps=temps;s.mes=mes;s.L=int(s.b*temps*mes*SR);s.g=np.zeros(s.L+SR*4);s.d=s.g.copy();s.ton=ton;s.gam=GAM[gam];s.sw=swing;s.nc=len(s.gam)
    def deg(s,d,o=0):return s.ton+12*o+12*(d//s.nc)+s.gam[d%s.nc]
    def note(s,ins,m,t,d,v=.5,pan=0):
        if s.sw and abs((t*2)%2-1)<.01:t+=s.sw
        y=ins(mf(m),d*s.b,v)*v if callable(ins) else COUPS[ins]*v
        i=int((t*s.b+R.normal(0,.003))*SR);i=max(i,0);j=min(len(s.g),i+len(y));y=y[:j-i];s.g[i:j]+=y*min(1,1-pan);s.d[i:j]+=y*min(1,1+pan)
    def rythme(s,motifs,v=.5,saut=()):
        for m in range(s.mes):
            if m in saut:continue
            for k,p in motifs.items():
                n=len(p)
                for i,c in enumerate(p):
                    if c!='.':s.note(k,0,m*s.temps+i*s.temps/n,0,v*(1 if c=='X' else .62)*R.uniform(.88,1.05),.25*np.sin(ord(k)))
    def melodie(s,ins,acc,ryt,seed,o=1,v=.5,pan=.1,forme='AABA',amp=9,orn=0,legato=.92,dbl=None):
        """Phrases de 4 mesures bâties sur un motif, notes d'accord sur les temps forts."""
        r=np.random.default_rng(seed);ph={}
        for q in sorted(set(forme)):
            rr=[ryt[r.integers(len(ryt))] for _ in range(2)];rr=[rr[0],rr[1],rr[0],None];cont=r.integers(-2,3,16);ph[q]=(rr,cont,int(r.integers(0,3)))
        for p in range(s.mes//4):
            q=forme[p%len(forme)]
            if q=='-':continue
            rr,cont,dep=ph[q];cur=dep*2+2
            for m in range(4):
                M=p*4+m;a=acc[M%len(acc)];ac=[a,a+2,a+4] if s.nc>=7 else [a,a+2,a+3];t=0;K=0
                rs=rr[m] if rr[m] is not None else [s.temps/2,s.temps/2] if p%2==0 else [s.temps*.75]
                for k,d in enumerate(rs):
                    if d<0:t-=d;continue
                    if abs(t-round(t))<.01 and (int(round(t))%2==0 or d>=1):
                        c=[x+s.nc*z for x in ac for z in(-1,0,1,2)];cible=cur+cont[(K+m*3)%16];cur=min(c,key=lambda x:abs(x-cible)+.01*abs(x-4))
                    else:cur+=int(np.sign(cont[(K+m*5)%16]) or 1)
                    if cur>amp:cur-=3 if s.nc>=7 else 2
                    if cur<-2:cur+=4
                    if p%4==3 and m==3 and k==0:cur=min([a,a+s.nc],key=lambda x:abs(x-cur))
                    n=s.deg(cur,o)
                    if orn and d>=1 and r.random()<orn:s.note(ins,s.deg(cur+1,o),M*s.temps+t,.12,v*.7,pan);s.note(ins,n,M*s.temps+t+.12,(d-.12)*legato,v,pan)
                    else:s.note(ins,n,M*s.temps+t,d*legato,v*(1.08 if t==0 else .95),pan)
                    if dbl:s.note(dbl[0],n+dbl[1],M*s.temps+t,d*legato,v*dbl[2],-pan)
                    t+=d;K+=1
    def acc(s,ins,a,mot,o=0,v=.3,pan=-.2,bas=None,obas=-1,vb=.55):
        """mot : liste (temps, durée, type) – type 'b' basse, 'q' quinte, 'a' accord, entier = arpège"""
        for m in range(s.mes):
            x=a[m%len(a)]
            for t,d,k in mot:
                T=m*s.temps+t
                if k=='b':s.note(bas or basse,s.deg(x,obas),T,d,vb)
                elif k=='q':s.note(bas or basse,s.deg(x+4 if s.nc>=7 else x+2,obas)-(12 if x>2 else 0),T,d,vb*.9)
                elif k=='a':
                    for j,z in enumerate((0,2,4) if s.nc>=7 else (0,2,3)):s.note(ins,s.deg(x+z,o),T+j*.012,d,v,pan)
                else:s.note(ins,s.deg(x+k,o),T,d,v,pan+(k%3)*.12)
    def fin(s,nom,rev=.18,dur=1.4,vol=.8):
        x=np.stack([s.g,s.d]);n=int(SR*dur);r=np.random.default_rng(9);ir=r.normal(0,1,(2,n))*np.exp(-np.arange(n)/SR*4.5/dur);ir=np.stack([lfilter(*butter(1,4500/SR*2),i) for i in ir]);ir/=np.sqrt((ir**2).sum(1,keepdims=True))
        w=np.stack([fftconvolve(x[i],ir[i])[:x.shape[1]+n] for i in(0,1)]);y=np.zeros((2,w.shape[1]));y[:,:x.shape[1]]=x;y+=w*rev
        z=y[:,:s.L].copy();q=y[:,s.L:2*s.L];z[:,:q.shape[1]]+=q   # boucle parfaite
        z-=z.mean(1,keepdims=True);z/=np.sqrt((z**2).mean())/.16*1/vol*.8;z=np.tanh(z*1.05)
        ecrit(nom,z,'mus_')
def ecrit(nom,y,pre='',q='3'):
    y=np.atleast_2d(y);p=(np.clip(y.T,-1,1)*32000).astype('<i2').tobytes()
    subprocess.run(['ffmpeg','-y','-loglevel','error','-f','s16le','-ar',str(SR),'-ac',str(y.shape[0]),'-i','-','-c:a','libvorbis','-q:a',q,O+pre+nom+'.ogg'],input=p,check=True)
def musiques():
    m=Mor(176,3,32,60,'maj');A=[0,0,4,4,4,4,0,0,0,0,3,3,1,4,0,0];m.acc(accordeon,A,[(0,.8,'b'),(1,.35,'a'),(2,.35,'a')],0,.16);m.melodie(accordeon,A,[[1,1,1],[1.5,.5,1],[2,1],[.5,.5,.5,.5,.5,.5],[1,.5,.5,1]],4,1,.62,.15,'AABA',9,.4);m.rythme({'b':'.XX','k':'X..'},.3);m.fin('menu')
    m=Mor(104,4,16,67,'maj');A=[0,4,5,3,0,4,3,4];m.acc(guitare,A,[(0,2,'b'),(0,.5,0),(.5,.5,2),(1,.5,4),(1.5,.5,2),(2,.5,7),(2.5,.5,4),(3,.5,2),(3.5,.5,4),(2,1.8,'q')],-1,.42);m.melodie(flute,A,[[1,.5,.5,1,1],[1.5,.5,2],[.5,.5,1,1,1],[2,1,1]],12,0,.55,.2);m.rythme({'b':'..X...X.','w':'...x..x.'},.35);m.fin('jardin',.22)
    m=Mor(112,4,24,60,'maj');A=[0,5,3,4];m.acc(uku,A,[(0,1,'b'),(.5,.3,'a'),(1.5,.3,'a'),(2,.8,'q'),(2.5,.3,'a'),(3,.8,'b'),(3.5,.3,'a')],0,.38);m.melodie(acier,A,[[.5,.5,1,.5,.5,1],[1,.5,.5,-.5,.5,1],[1.5,1.5,1],[.5,.5,.5,.5,2]],8,1,.5,.15,'AABAAB',dbl=(marimba,-12,.5));m.rythme({'k':'X...X...','m':'xXxXxXxX','w':'x..x..x.','s':'....x...'},.42);m.fin('plage')
    m=Mor(116,4,24,62,'maj');A=[0,0,3,0,0,5,4,4,3,3,0,5,3,4,0,0];m.acc(banjo,A,[(0,.9,'b'),(2,.9,'q')]+[(i*.5,.5,k) for i,k in enumerate((0,4,7,2,4,7,2,4))],0,.42);m.melodie(anche,A,[[1,1,1,1],[1.5,.5,1,1],[2,.5,.5,1],[1,.5,.5,2]],21,0,.5,.2,'AABAAB',8,.25);m.rythme({'b':'..X...X.','k':'x...x...'},.35);m.fin('camping')
    m=Mor(132,4,24,57,'min',.12);A=[0,0,3,3,4,4,0,0,3,3,0,0,1,4,0,4];m.acc(guitare,A,[(0,.8,'b'),(0,.3,'a'),(1,.25,'a'),(2,.8,'q'),(2,.3,'a'),(3,.25,'a')],0,.32);m.melodie(accordeon,A,[[.5,.5,.5,.5,1,1],[1,.5,.5,.5,.5,1],[1.5,.5,2],[.5,.5,1,.5,.5,1]],31,1,.6,.2,'AABAAC',9,.35);m.rythme({'b':'..X...X.'},.4);m.fin('paris')
    m=Mor(118,3,32,62,'dor');A=[0,0,6,6,0,0,4,0];m.acc(guitare,A,[(0,1.4,'b'),(0,.5,0),(.5,.5,4),(1,.5,7),(1.5,.5,4),(2,.5,2),(2.5,.5,4),(1.5,1.4,'q')],-1,.36);m.melodie(flute,A,[[.5,.5,.5,.5,.5,.5],[1,.5,1,.5],[.5,.5,.5,1.5],[1.5,.5,.5,.5]],44,1,.5,.15,'AABB',10,.3,dbl=(anche,-12,.45));m.rythme({'d':'X.....x.....','t':'...x.x...x.x','b':'x.xx.xx.xx.x'},.4);m.fin('bretagne',.2)
    m=Mor(84,4,16,65,'maj');A=[0,2,3,4,5,3,1,4];m.acc(nappe,A,[(0,3.9,'a'),(0,3.8,'b')],0,.22,0,nappe,-1,.4);m.acc(cloche,A,[(i*.5,.5,k) for i,k in enumerate((0,4,7,9,7,4,2,4))],0,.18);m.melodie(cloche,A,[[2,1,1],[1,1,2],[3,1],[1.5,.5,2]],52,1,.42,.15);m.rythme({'m':'x.x.x.x.'},.25);m.fin('montagne',.35,2.4)
    m=Mor(96,4,16,62,'phr');A=[0,0,1,0,0,3,1,0];m.acc(oud,A,[(0,1.4,'b'),(1.5,.4,0),(2,.8,'q'),(2.5,.4,4),(3,.4,2),(3.5,.4,0)],-1,.4);m.melodie(oud,A,[[.5,.25,.25,1,1,1],[1,.5,.5,2],[.5,.5,.5,.5,1,1],[1.5,.5,.5,.5,1]],61,0,.62,.15,'AABA',9,.6);m.melodie(anche,A,[[2,2],[3,1],[4]],62,1,.3,-.3,'-A-B',7,.5);m.rythme({'d':'X......xX.......','t':'..x.x.X...x.X.xx','m':'x.x.x.x.x.x.x.x.'},.6);m.fin('egypte',.25)
    m=Mor(76,4,16,62,'ins');A=[0,0,3,0,1,1,3,0];m.acc(koto,A,[(0,2,0),(.5,1,2),(1,1,3),(2,1,4),(3,1,2)],0,.42);m.melodie(koto,A,[[1,.5,.5,2],[1.5,.5,1,1],[.5,.5,1,2]],71,1,.55,.2,'AABA',7,.4);m.melodie(flute,A,[[3,1],[2,2],[4]],72,1,.42,-.2,'-A-B',7,.5);m.rythme({'T':'X.......x...x...','w':'............x...'},.5);m.fin('japon',.38,2.6)
    m=Mor(128,2,48,65,'maj');A=[0,0,4,4,4,4,0,0,0,0,3,3,1,4,0,0];m.acc(carre,A,[(0,.7,'b'),(.5,.3,'a'),(1,.7,'q'),(1.5,.3,'a')],0,.11);m.melodie(accordeon,A,[[.5,.5,.5,.5],[1,.5,.5],[.75,.25,1],[.25,.25,.5,1]],83,1,.5,.1,'AABAACBA',10,.2,dbl=(cloche,12,.35));m.rythme({'k':'X...X...','s':'..X...X.','b':'..x...x.','o':'......x.'},.45);m.fin('foire')
    m=Mor(80,4,16,57,'min');A=[0,0,5,5,3,3,6,6];m.acc(nappe,A,[(0,3.9,'a'),(0,3.8,'b')],0,.3,0,nappe,-1,.5);m.acc(cloche,A,[(i*.25,.25,k) for i,k in enumerate((0,4,7,9,11,9,7,4,2,4,7,11,14,11,7,4))],0,.13,.1);m.melodie(nappe,A,[[4],[2,2],[3,1]],91,1,.35,.2);m.fin('lune',.5,3)
    m=Mor(118,4,24,55,'blues',.16);A=[0,0,0,0,2,2,0,0,4,2,0,4]
    for M in range(24):
        x={0:0,2:5,4:7}[A[M%12]]
        for i,k in enumerate((0,4,7,9)):m.note(basse,43+x+k-(12 if x+k>9 else 0),M*4+i,.9,.6)
        for t in(.5,1.5,2.5,3.5) if M%2 else (.5,2.5):[m.note(epiano,55+x+k,M*4+t,.4,.24,-.2) for k in(4,10,14)]
    m.melodie(epiano,A,[[.5,.5,.5,.5,-1,1],[1,.5,.5,2],[-1,.5,.5,1,1],[1.5,.5,-1,1]],101,1,.6,.2,'AABAAC',9,.3);m.rythme({'k':'X.......x.......'[:8],'s':'..X...X.','h':'x.xxx.xx'},.4);m.fin('bar',.15)
    m=Mor(120,4,24,57,'min');A=[0,0,5,5,2,2,6,6];m.acc(scie,A,[(i*.5,.4,'b') for i in range(8)]+[(0,1.6,'a'),(2.5,1.2,'a')],0,.13,0,bsyn,-2,.5);m.melodie(scie,A,[[.5,.5,1,.5,.5,1],[1.5,.5,2],[1,1,.5,.5,1],[.5,.5,.5,.5,2]],111,1,.5,.15,'-AABAC',10,.1,dbl=(carre,0,.2));m.acc(carre,A,[(i*.25,.2,k) for i,k in enumerate((0,4,7,9)*4)],1,.07,.35);m.rythme({'k':'X.X.X.X.','s':'..X...X.','h':'xXxXxXxX','c':'..x...x.'},.55);m.fin('neon',.2)
def bruits():
    r=np.random.default_rng(11);B=lambda d:r.normal(0,1,int(SR*d));T=lambda d:np.arange(int(SR*d))/SR
    bp=lambda a,b,x:lfilter(*butter(2,[a/SR*2,min(.98,b/SR*2)],'band'),x);lp=lambda c,x:lfilter(*butter(2,c/SR*2),x)
    def mode(d,l):t=T(d);return sum(a*np.sin(TAU*f*t+i)*np.exp(-t*q) for i,(f,a,q) in enumerate(l))
    def E(n,y,v=.85):y=np.asarray(y,float);y=y/np.abs(y).max()*v;k=min(200,len(y)//4);y[-k:]*=np.linspace(1,0,k);ecrit(n,y,'',"4")
    t=T(.06);E('survol',np.sin(TAU*1400*t)*np.exp(-t*90),.25);t=T(.12);E('clic',np.sin(TAU*(700*t+2500*t*t))*np.exp(-t*40)+.3*bp(2000,6000,B(.12))*np.exp(-t*120),.6)
    E('valide',np.concatenate([marimba(mf(m),0)[:int(SR*.09)] for m in(72,76)]+[marimba(mf(79),0)]),.7);E('erreur',np.concatenate([marimba(mf(m),0)[:int(SR*.13)] for m in(60,)]+[marimba(mf(55),0)]),.7)
    E('metal',mode(.5,[(2950,1,18),(4870,.8,22),(7300,.5,30),(1650,.35,30),(9100,.3,40)])+bp(3000,12000,B(.5))*np.exp(-T(.5)*200)*.6)
    E('fer',mode(.8,[(1240,1,8),(2710,.8,11),(4350,.5,16),(6100,.3,24)])+bp(2000,9000,B(.8))*np.exp(-T(.8)*160)*.6)
    t=T(.3);E('sol',lp(500,B(.3))*np.exp(-t*30)*2+bp(1500,6000,B(.3))*np.exp(-t*45)*.5+np.sin(TAU*80*t)*np.exp(-t*28))
    E('bois',mode(.3,[(620,1,34),(1180,.7,42),(2300,.35,60)])+bp(800,4000,B(.3))*np.exp(-T(.3)*150)*.5);E('quille',mode(.35,[(980,1,30),(1740,.8,36),(2950,.5,48),(4100,.2,60)])+bp(1500,7000,B(.35))*np.exp(-T(.35)*140)*.7)
    s=np.zeros(int(SR*1.3))
    for i in range(16):
        k=int(SR*(abs(r.normal(0,.16)) if i else 0));q=r.uniform(.8,1.3);y=mode(.3,[(980*q,1,30),(1740*q,.8,36),(2950*q,.5,48)])*r.uniform(.3,1);s[k:k+len(y)]+=y
    E('strike',s);t=T(1.);E('roule',lp(260,B(1.))*(1+.3*np.sin(TAU*7*t)),.6);E('billard',mode(.12,[(2600,1,70),(4100,.7,90),(6900,.4,120)])+bp(2000,9000,B(.12))*np.exp(-T(.12)*400));E('bande',lp(420,B(.2))*np.exp(-T(.2)*40));E('poche',np.concatenate([lp(700,B(.12))*np.exp(-T(.12)*30)*2,mode(.3,[(420,1,20),(700,.6,26)])]))
    t=T(.5);E('corde',pince(98,.5,.8,.9)*np.exp(-t*12)+bp(500,3000,B(.5))*np.exp(-t*35)*.4);E('tension',bp(300,1400,B(.6))*np.repeat(r.random(60),int(SR*.01))*np.linspace(.4,1,int(SR*.6)),.35);t=T(.35);E('planter',np.sin(TAU*150*t)*np.exp(-t*24)+bp(700,3500,B(.35))*np.exp(-t*70)+.35*np.sin(TAU*46*t+3*np.sin(TAU*23*t))*np.exp(-t*8))
    t=T(.4);E('siffle',bp(1200,5000,B(.4))*np.sin(np.pi*t/.4)**2,.5);t=T(.35);E('filet',bp(2500,9000,B(.35))*np.exp(-np.abs(t-.07)*22),.7);t=T(.3);E('rebond',np.sin(TAU*(92*t+3*(1-np.exp(-t*40))))*np.exp(-t*17)+bp(600,2500,B(.3))*np.exp(-t*90)*.4);E('cercle',mode(.7,[(410,1,8),(930,.8,10),(1710,.5,14),(2600,.3,18)]))
    def tir(d,bas,ec):t=T(d);return B(d)*np.exp(-t*60)*1.3+lp(bas,B(d))*np.exp(-t*12)*3+lp(900,B(d))*np.exp(-t*ec)*.8+np.sin(TAU*(60*t+4*(1-np.exp(-t*30))))*np.exp(-t*14)
    E('tir',np.tanh(tir(.6,700,7)*1.2));E('sniper',np.tanh(tir(1.8,450,2.2)*1.6));E('pompe',np.tanh(tir(1.,350,4)*1.6));t=T(.5);y=np.zeros(len(t))
    for a in(.0,.16,.34):k=int(a*SR);w=bp(1500,8000,B(.09))*np.exp(-T(.09)*60);y[k:k+len(w)]+=w+mode(.09,[(1900,.6,50),(3300,.4,60)])[:len(w)]
    E('recharge',y,.7);E('vide',mode(.08,[(2400,1,80),(3900,.6,90)]),.5);t=T(.12);E('touche',np.sin(TAU*1900*t)*np.exp(-t*45)+np.sin(TAU*2850*t)*np.exp(-t*60),.6);t=T(.4);E('blesse',lp(600,B(.4))*np.exp(-t*14)+np.sin(TAU*(170*t-120*t*t))*np.exp(-t*9))
    y=np.zeros(int(SR*.9))
    for i in range(26):k=int(SR*abs(r.normal(0,.12)));f=r.uniform(2500,9500);w=mode(.3,[(f,1,r.uniform(20,50)),(f*1.51,.5,45)])*r.uniform(.2,1);y[k:k+len(w)]+=w
    E('verre',y+bp(3000,12000,B(.9))*np.exp(-T(.9)*40));t=T(1.4);E('explosion',np.tanh((lp(300,B(1.4))*np.exp(-t*3.5)*5+B(1.4)*np.exp(-t*20))*1.2));t=T(.2);E('eclate',B(.2)*np.exp(-t*50)+np.sin(TAU*300*t)*np.exp(-t*60))
    E('hockey',mode(.16,[(1500,1,55),(2700,.6,70),(4200,.3,90)])+bp(1000,6000,B(.16))*np.exp(-T(.16)*180));E('ping',mode(.1,[(1250,1,60),(3300,.4,90)]));E('pong',mode(.1,[(920,1,55),(2300,.4,80)]));t=T(.3);E('bumper',carre(520,.05)[:0].tolist() or np.sin(TAU*(380*t+900*t*t)+2*np.sin(TAU*190*t))*np.exp(-t*14)+mode(.3,[(2100,.5,9)]));E('flip',mode(.08,[(300,1,60),(1500,.6,120)])+bp(800,5000,B(.08))*np.exp(-T(.08)*200));E('cible',cloche(1318,.5)[:int(SR*.7)],.6)
    t=T(.25);E('tranche',bp(2000,9000,B(.25))*np.sin(np.pi*np.minimum(1,t/.16))**2*.7+lp(900,B(.25))*np.exp(-np.abs(t-.09)*60)*1.4);t=T(.25);E('couic',np.sin(TAU*(1500*t-2400*t*t)+1.5*np.sin(TAU*31*t))*np.exp(-t*9),.6);t=T(.35);E('bonk',np.sin(TAU*(230*t-90*t*t))*np.exp(-t*15)+bp(500,2500,B(.35))*np.exp(-t*80));t=T(.55);E('sifflet',(np.sin(TAU*2650*t+2.5*np.sin(TAU*38*t))+.15*bp(2000,4000,B(.55)))*np.minimum(1,np.minimum(t*60,(.55-t)*30)),.5);t=T(.3);E('frappe',np.sin(TAU*(75*t+5*(1-np.exp(-t*35))))*np.exp(-t*16)+bp(400,2200,B(.3))*np.exp(-t*70)*.8)
    t=T(.15);E('bip',np.sin(TAU*880*t)*np.minimum(1,(.15-t)*40),.45);t=T(.5);E('bip2',np.sin(TAU*1320*t)*np.exp(-t*5),.5);t=T(.35);E('lancer',bp(400,1800,B(.35))*np.sin(np.pi*t/.35)**2,.35);E('piece',np.concatenate([cloche(988,.1)[:int(SR*.08)],cloche(1319,.6)[:int(SR*.6)]]),.55)
    def seq(l,ins,n):
        y=np.zeros(int(SR*n));
        for t,m,d in l:w=ins(mf(m),d);k=int(t*SR);j=min(len(y),k+len(w));y[k:j]+=w[:j-k]
        return y
    v=[(0,67,.12),(.15,67,.12),(.3,67,.12),(.45,72,.4),(.45,76,.4),(.95,72,.18),(1.15,76,.18),(1.35,79,1),(1.35,84,1),(1.35,72,1)];E('victoire',seq(v,scie,2.6)+seq([(1.35,91,1),(1.5,96,1)],cloche,2.6)*.6);E('defaite',seq([(0,64,.25),(.3,63,.25),(.6,62,.25),(.9,61,.9)],anche,2.),.6);E('gong',mode(2.5,[(130,1,1.2),(211,.8,1.6),(317,.6,2),(488,.5,2.6),(702,.4,3.5)]))
    def clap(d,dens):
        n=int(SR*d);y=np.zeros(n+SR);t0=np.linspace(0,1,64)
        for i in range(int(dens*d)):
            k=int(r.uniform(0,n));f=r.uniform(900,2200);w=bp(f*.7,f*1.6,B(.03))*np.exp(-T(.03)*150);y[k:k+len(w)]+=w*r.uniform(.2,1)
        return y[:n]
    d=3.;t=T(d);E('bravo',clap(d,260)*np.minimum(1,np.minimum(t*5,(d-t)*.8))+sum(bp(600+200*i,1100+300*i,B(d)) for i in range(2))*.10*np.exp(-t*1.2)*np.minimum(1,t*5));d=1.6;t=T(d);y=sum(sum(np.sin(TAU*np.cumsum(f*(1.12-.25*t/d+.01*np.sin(TAU*5*t)))/SR*k)*a for k,a in((1,1),(2,.6),(3,.5),(4,.2))) for f in r.uniform(180,360,9));E('oh',lp(1500,y)*np.minimum(1,np.minimum(t*6,(d-t)*1.5)),.4)
    # ambiances en boucle
    def boucle(n,y):k=SR;y=np.asarray(y);z=y[:-k].copy();w=np.linspace(0,1,k);z[:k]=y[:k]*np.sqrt(w)+y[-k:]*np.sqrt(1-w);ecrit(n,z/np.abs(z).max()*.6,'amb_','1')
    d=13.;t=T(d);boucle('mer',lp(900,B(d))*(.35+.65*np.sin(np.pi*t/6)**4)+bp(1500,5000,B(d))*.25*np.sin(np.pi*(t-.5)/6)**8)
    y=lp(300,B(d))*.06
    for i in range(26):
        k=r.uniform(0,d-1.5);f=r.uniform(2300,4600);nn=r.integers(2,7)
        for j in range(nn):tt=T(.09);w=np.sin(TAU*(f*tt+r.uniform(-4000,4000)*tt**2)+r.uniform(0,3)*np.sin(TAU*30*tt))*np.sin(np.pi*tt/.09)**2*r.uniform(.05,.3);a=int((k+j*.13)*SR);y[a:a+len(w)]+=w
    boucle('oiseaux',y);y=lp(250,B(d))*.05+np.sin(TAU*4300*t)*np.clip(np.sin(TAU*17*t),0,1)*(np.sin(TAU*.7*t)>-.2)*.05
    for i in range(130):k=int(r.uniform(0,d-.1)*SR);w=bp(1000,7000,B(.02))*np.exp(-T(.02)*250)*r.pareto(2)*.25;y[k:k+len(w)]+=np.clip(w,-1,1)
    boucle('feu',y);boucle('vent',bp(180,700,B(d))*(.5+.3*np.sin(TAU*t/6.5)+.2*np.sin(TAU*t/2.6)));y=sum(bp(f,f*1.35,B(d))*np.clip(lp(3,B(d))*40,0,1.5) for f in(260,340,450,600,800,1100));boucle('foule',y);boucle('machine',np.sin(TAU*60*t)*.3+np.sin(TAU*120*t)*.2+lp(200,B(d))*.3)
if __name__=='__main__':
    if 'b' in sys.argv[1]:bruits()
    if 'm' in sys.argv[1]:musiques()
