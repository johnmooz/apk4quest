# touffes de feuillage photo : on compose des rameaux avec de vraies feuilles photographiées
import cv2,numpy as np
X='/home/claude/lib/x/';O='/home/claude/kermesse/tex/';R=np.random.default_rng(4)
def sprites(f,mini=2500,s=11,ferme=5):
    im=cv2.imread(X+f).astype('f4');l=im.max(2);a=np.clip((cv2.GaussianBlur(l,(0,0),.7)-s)/16,0,1);k=cv2.morphologyEx((a>.5).astype('u1'),cv2.MORPH_CLOSE,np.ones((ferme,ferme)));n,lb,st,_=cv2.connectedComponentsWithStats(k);L=[]
    for i in range(1,n):
        x,y,w,h,ar=st[i]
        if ar<mini:continue
        m=(lb[y:y+h,x:x+w]==i);L.append(np.dstack([im[y:y+h,x:x+w]/255*m[...,None],a[y:y+h,x:x+w]*m]).astype('f4'))
    return L # bgr prémultiplié approx + alpha
def droit(s): # met la tige en bas, feuille vers le haut (axe principal)
    ys,xs=np.nonzero(s[...,3]>.5);p=np.stack([xs,ys],1).astype('f4');c=p.mean(0);_,_,v=np.linalg.svd(p-c,full_matrices=False);return c,np.arctan2(v[0][1],v[0][0])
def pose(C,s,p,ang,ech,lum=1.,teinte=(1,1,1),anc=None):
    h,w=s.shape[:2];anc=anc if anc is not None else(w/2,h);c,sn=np.cos(ang)*ech,np.sin(ang)*ech
    M=np.array([[c,-sn,p[0]-c*anc[0]+sn*anc[1]],[sn,c,p[1]-sn*anc[0]-c*anc[1]]],'f4');H,W=C.shape[:2]
    pts=np.array([[0,0],[w,0],[0,h],[w,h]],'f4')@M[:,:2].T+M[:,2];x0,y0=np.floor(pts.min(0)).astype(int)-1;x1,y1=np.ceil(pts.max(0)).astype(int)+1;x0,y0,x1,y1=max(x0,0),max(y0,0),min(x1,W),min(y1,H)
    if x1<=x0 or y1<=y0:return
    M[:,2]-=(x0,y0);d=cv2.warpAffine(s,M,(int(x1-x0),int(y1-y0)),flags=cv2.INTER_AREA if ech<.5 else cv2.INTER_LINEAR);a=d[...,3:]
    C[y0:y1,x0:x1,:3]=C[y0:y1,x0:x1,:3]*(1-a)+d[...,:3]*lum*np.array(teinte,'f4');C[y0:y1,x0:x1,3:]=C[y0:y1,x0:x1,3:]*(1-a)+a
def feuille_std(L,flip=False):
    out=[]
    for s in L:
        h,w=s.shape[:2]
        if w>h:s=np.rot90(s).copy()
        out.append(s)
    return out
def rameau(n,L,te,prof=3,larg=.5,ef=.16,tige=(.10,.16,.22),nr=9): # vignette 1024 -> n
    N=1024;C=np.zeros((N,N,4),'f4')
    br=[];o=np.array([N/2,N*.99])
    for q in range(nr):
        t=(q+.6)/nr;s=-1 if q%2 else 1;b=np.array([N/2+np.sin(t*3)*20,N*(.97-.78*t)]);an=s*(1.15-.65*t)+R.normal()*.1;l=N*larg*(1-.45*t)*(.75 if q==0 else 1);e=b+np.array([np.sin(an),-np.cos(an)])*l*.9;br.append((b,e,an))
    br.append((o,np.array([N/2,N*.12]),0))
    F=[]
    for b,e,an in br:
        m=int(np.linalg.norm(e-b)/(N*ef*.30))
        for j in range(1,m+1):
            u=j/m;p=b+(e-b)*u;sd=1 if j%2 else -1;F.append((p,an+(sd*R.uniform(.5,1.15) if j<m else 0)+R.normal()*.18,R.uniform(.75,1.15)))
    F=[F[i] for i in R.permutation(len(F))]
    for c in range(prof):
        k=(c+1)/prof
        if c==prof-1 or c==0:
            for b,e,_ in br:cv2.line(C,tuple(map(int,b)),tuple(map(int,e)),tuple(float(x)*(.6+.5*k) for x in tige)+(1.,),7 if _==0 else 4,cv2.LINE_AA)
        for p,a,z in F[c::prof]:
            s=L[R.integers(len(L))];e=N*ef*z/s.shape[0];v=(.50+.55*k)*R.uniform(.86,1.12);tt=np.array(te[R.integers(len(te))]);pose(C,s,p,a,e,v,tt)
    return cv2.resize(C,(n,n),interpolation=cv2.INTER_AREA)
def ecrit(nom,C):
    a=C[...,3:];c=C[...,:3]/np.maximum(a,1e-3);k=(a[...,0]>.5).astype('f4');acc=c*k[...,None];s=k.copy();r=acc.copy();dn=k>0
    for q in(1.5,3,6,12,24,48):
        ga=cv2.GaussianBlur(acc,(0,0),q);gs=cv2.GaussianBlur(s,(0,0),q);v=~dn&(gs>1e-3);r[v]=(ga/np.maximum(gs,1e-6)[...,None])[v];dn|=v
    al=np.clip((a[...,0]-.12)/.7,0,1);cv2.imwrite(O+nom+'.png',(np.dstack([np.clip(r,0,1),al])*255).round().astype('u1'));print(nom,C.shape,'couvert %.2f'%(al>.5).mean())
def planche(nom,L,te,**k):
    A=np.zeros((1024,1024,4),'f4')
    for i in range(4):A[(i//2)*512:(i//2)*512+512,(i%2)*512:(i%2)*512+512]=np.pad(rameau(496,L,te,**k),((8,8),(8,8),(0,0)))
    ecrit(nom,A)
if __name__=='__main__':
    isl=feuille_std(sprites('island_tree_01/1k/textures/island_tree_01_leaves_diff_1k.jpg'));isl=[s if (s[:s.shape[0]//4,:,3].sum()<s[-s.shape[0]//4:,:,3].sum()) or 1 else s for s in isl]
    sea=feuille_std([s for s in sprites('searsia_lucida/1k/textures/searsia_lucida_diff_1k.jpg') if .3<s[...,3].mean() and s.shape[0]<220 and s.shape[1]<260 ])
    print(len(isl),len(sea))
    # verts : (b,g,r)
    planche('f_arbre',isl,[(.75,1.12,.62),(.65,1.0,.55),(.7,1.22,.72),(.6,.95,.62)],ef=.085,nr=15,larg=.47)
    planche('f_buis',isl,[(.72,.98,.50),(.6,.86,.45),(.75,1.12,.60)],ef=.075,nr=16,larg=.47)
    planche('f_clair',sea,[(.7,1.1,.85),(.62,1.0,.85),(.6,.95,.70)],ef=.08,nr=15,larg=.47)
    fl=[s for s in sprites('flower_empodium/1k/textures/flower_empodium_diff_1k.jpg',2000) if .35<s[...,3].mean() and .7<s.shape[0]/s.shape[1]<1.4]
    print('fleurs',len(fl));F=[]
    for s in fl:
        l=s[...,:3].mean(2,keepdims=True);h,w=l.shape[:2];y,x=np.mgrid[:h,:w];r=np.hypot((x-w/2)/w,(y-h/2)/h)[...,None]*2;q=np.clip(l*1.6,0,1)*(np.array([.98,.90,1.03])*np.clip(r*1.4,0,1)+np.array([.74,.56,.98])*(1-np.clip(r*1.4,0,1)));F.append(np.dstack([q,s[...,3]]).astype('f4'))
    planche('f_cerisier',F,[(1,1,1),(1.04,1.05,1.02),(.95,.9,1),(1.1,1.1,1.05)],ef=.055,nr=17,larg=.48,tige=(.12,.13,.20))
    # sapin : rameaux photographiés tels quels
    tw=sorted(sprites('fir_sapling_medium/1k/textures/fir_sapling_medium_twigs_diff_1k.jpg',1500,ferme=9),key=lambda s:-s[...,3].sum());tw=[s for s in tw if s.shape[1]<450 and s.shape[0]<450][:7];print('rameaux',[s.shape for s in tw])
    for nom,nei in(('f_sapin',0),('f_sapin_neige',1)):
        N=1024;A=np.zeros((N,N,4),'f4')
        for i in range(2):# deux palmes 512x1024
            C=np.zeros((N,512,4),'f4');big=[s for s in tw[:4]]
            cv2.line(C,(256,N-1),(256,90),(.10,.14,.20,1.),9,cv2.LINE_AA)
            for c in range(2):
                for q in range(13):
                    t=q/12;sd=-1 if (q+c)%2 else 1;s=big[R.integers(len(big))];p=(256+sd*4,N*(.97-.84*t));l=(265*(1-.62*t))*(1 if q else .8);pose(C,s,p,sd*(1.12-.45*t)+R.normal()*.07,l/s.shape[0]*(1.0 if c else 1.05),(.62,1.12)[c],(1,1.02,.92))
                s=big[0];pose(C,s,(256,250),R.normal()*.05,250/s.shape[0],(.62,1.12)[c])
            if nei:
                g=C[...,1];b=cv2.GaussianBlur(R.random((N//8,64)).astype('f4'),(0,0),1.6);b=cv2.resize(b,(512,N));b=(b-b.min())/(b.max()-b.min());m=np.clip((b-.36)*7,0,1)*C[...,3];gon=cv2.GaussianBlur(m,(0,0),3);neige=np.clip(gon*1.7-.25,0,1);col=np.array([1.,.97,.93],'f4')*(.80+.2*np.clip(g[...,None]*3,0,1))
                C=np.dstack([C[...,:3]*(1-neige[...,None])+col*neige[...,None],np.maximum(C[...,3],neige)]).astype('f4')
            A[:,i*512:i*512+512]=C
        ecrit(nom,A)
    lamh=[s for s in sorted(sprites('grass_medium_02/1k/textures/grass_medium_02_diff_1k.jpg',2500),key=lambda s:-s.shape[0]) if s.shape[0]>380 and s.shape[0]/s.shape[1]>4][:4]
    # touffes d'herbe : grappes de la photo
    g=cv2.imread(X+'grass_medium_01/1k/textures/grass_medium_01_diff_1k.jpg').astype('f4');l=g.max(2);a=np.clip((cv2.GaussianBlur(l,(0,0),.6)-9)/16,0,1)
    bas=sorted([s for s in sprites('grass_medium_01/1k/textures/grass_medium_01_diff_1k.jpg',900,ferme=9) if s.shape[1]>s.shape[0]*1.1 and s.shape[0]<170],key=lambda s:-s[...,3].sum())[:6];print('touffes',[s.shape for s in bas])
    A=np.zeros((512,1024,4),'f4')
    for i in range(2):
        B=np.zeros((1024,1024,4),'f4')
        for q in range(150):
            pr=q/150;x=512+R.normal()*170;h=R.uniform(380,960)*(1-abs(x-512)/900);pen=(x-512)*.55+R.normal()*150;la=R.uniform(7,13);v=(.35+.75*pr)*R.uniform(.85,1.15);sec=R.random()<.12;col=np.array([.115,.44,.31] if not sec else [.30,.60,.66])*v
            t=np.linspace(0,1,14);px=x+pen*t**2.1;py=1022-h*t*(1-.12*t);w=la*(1-t**1.7)*.5+.6;g=np.concatenate([np.stack([px-w,py],1),np.stack([px+w,py],1)[::-1]]).round().astype('i4');cv2.fillPoly(B,[g],tuple(map(float,col))+(1.,),cv2.LINE_AA)
            cv2.polylines(B,[np.stack([px,py],1).round().astype('i4')],False,tuple(float(min(1,k*1.35)) for k in col)+(1.,),2,cv2.LINE_AA)
        B[...,:3]*=(.55+.6*np.clip((1024-np.arange(1024))/600,0,1))[:,None,None];A[:,i*512:i*512+512]=cv2.resize(B,(512,512),interpolation=cv2.INTER_AREA)
    ecrit('f_herbe',A)
    # palme
    bl=sorted(sprites('grass_medium_02/1k/textures/grass_medium_02_diff_1k.jpg',2500),key=lambda s:-s.shape[0])
    lam=[s for s in bl if s.shape[0]>380 and s.shape[0]/s.shape[1]>4][:4];print('lames',[s.shape for s in lam]);N=1024;C=np.zeros((N,512,4),'f4')
    for c in range(2):
        for q in range(46):
            t=q/45
            for sd in(-1,1):
                s=lam[R.integers(len(lam))];w=np.sin(np.pi*min(1,t*.86+.12))**.7;l=245*w+26;p=(256+sd*3,N*(.985-.93*t));pose(C,s,p,sd*(1.25-.85*t)+R.normal()*.06,l/s.shape[0],(.55,1.0)[c]*R.uniform(.88,1.12),(.62,1.02,.62))
    cv2.line(C,(256,N-1),(256,40),(.22,.42,.42,1.),10,cv2.LINE_AA);ecrit('f_palme',C)
