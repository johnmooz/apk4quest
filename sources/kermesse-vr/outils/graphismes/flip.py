import cv2,numpy as np
O='/home/claude/kermesse/tex/';E='/tmp/ess/';R=np.random.default_rng(5);S=2;W,H=512*S,968*S;lw=.282
def ph(f,box=None):
    a=cv2.imread(f);return a if box is None else a[box[1]:box[3],box[0]:box[2]]
def P(x,y):return (int((x+lw)/(2*lw)*W),int((1-y/1.02)*H))
def u(r):return int(r/(2*lw)*W)
def rgb(c):return tuple(float(x)*255 for x in c[::-1])
TH=[((.75,.14,.16),(1,.82,.35),(.10,.42,.42),(1,.95,.85)),((.10,.10,.32),(.40,.85,1),(.55,.25,.75),(.95,.95,1)),((.04,.32,.46),(.35,.95,.80),(.95,.55,.35),(.92,1,1)),((.22,.07,.07),(1,.50,.12),(.80,.16,.10),(1,.90,.70))]
FO=[ph(E+'lieu_foire.png',(120,20,1000,740)),ph(E+'lieu_lune.png',(150,0,900,615)),ph(E+'lieu_plage.png',(60,60,1000,800)),ph(E+'lieu_japon.png',(180,150,780,600))]
def cadre(im,w,h):
    s=max(w/im.shape[1],h/im.shape[0]);a=cv2.resize(im,None,fx=s,fy=s,interpolation=cv2.INTER_CUBIC);y=(a.shape[0]-h)//2;x=(a.shape[1]-w)//2;return a[y:y+h,x:x+w].copy()
def etoile(I,c,r,col,n=5,k=.45,a0=-np.pi/2):
    p=[(c[0]+np.cos(a0+i*np.pi/n)*(r if i%2==0 else r*k),c[1]+np.sin(a0+i*np.pi/n)*(r if i%2==0 else r*k)) for i in range(2*n)];cv2.fillPoly(I,[np.array(p,'i4')],rgb(col),16)
def lampe(I,c,r,col):
    cv2.circle(I,c,int(r*1.35),(235,235,235),-1,16);cv2.circle(I,c,int(r*1.2),(25,25,25),-1,16);cv2.circle(I,c,int(r),rgb([x*.55 for x in col]),-1,16);g=I.copy();cv2.circle(g,(c[0]-int(r*.2),c[1]-int(r*.25)),int(r*.62),rgb([min(1,x*1.15+.1) for x in col]),-1,16);I[:]=cv2.addWeighted(g,.85,I,.15,0)
A=np.zeros((2*484,4*512,3),'u1') if 0 else None;pl=[]
for t,(a,b,c,d) in enumerate(TH):
    y,x=np.mgrid[:H,:W].astype('f4');cx,cy=P(-.018,.55);r=np.hypot(x-cx,y-cy);th=np.arctan2(y-cy,x-cx);base=np.array(rgb(a));fon=np.array(rgb([v*.32 for v in a]));k=np.clip(r/(H*.62),0,1)[...,None];I=base*(1-k)+fon*k
    ray=(np.sin(th*12)>0)[...,None];col=np.array(rgb([a[i]*.55+c[i]*.45 for i in range(3)]));I=np.where(ray,I*.45+col*.55*(1-k*.75),I);I=I.astype('u1').copy()
    # photo en haut, fondue
    f=cadre(cv2.convertScaleAbs(FO[t],alpha=1.15,beta=6),W,int(H*.52));m=np.clip(1-np.arange(f.shape[0])/f.shape[0],0,1)[:,None,None]**.8*.85;I[:f.shape[0]]=(I[:f.shape[0]]*(1-m)+f*m).astype('u1')
    # disque central
    for q,(rr,co) in enumerate(((.232,d),(.224,b),(.205,a),(.150,d),(.144,c))):cv2.circle(I,(cx,cy),u(rr),rgb(co),-1,16)
    for i in range(24):
        if i%2:continue
        a0=i*np.pi/12;p=[(cx,cy)]+[(cx+np.cos(a0+j*np.pi/48)*u(.144),cy+np.sin(a0+j*np.pi/48)*u(.144)) for j in range(5)];cv2.fillPoly(I,[np.array(p,'i4')],rgb([v*.62 for v in c]),16)
    etoile(I,(cx,cy),u(.105),d,5,.5);etoile(I,(cx,cy),u(.094),b,5,.5);etoile(I,(cx,cy),u(.055),a,5,.5)
    for i in range(16):an=i*np.pi/8;lampe(I,(int(cx+np.cos(an)*u(.187)),int(cy+np.sin(an)*u(.187))),u(.0115),b if i%2 else c)
    for i in range(7):q=P(-.018,.20+i*.03);p=np.array([[q[0],q[1]-u(.013)],[q[0]+u(.011),q[1]+u(.008)],[q[0]-u(.011),q[1]+u(.008)]],'i4');cv2.fillPoly(I,[p],(20,20,20),16);cv2.fillPoly(I,[((p-p.mean(0))*.72+p.mean(0)).astype('i4')],rgb(b),16)
    for sx in(-1,1):
        for i in range(4):lampe(I,P(-.018+sx*(.055+i*.032),.215+i*.028),u(.010),[b,c,d,b][i])
        for i in range(3):etoile(I,P(-.018+sx*.205,.60+i*.075),u(.022),d);etoile(I,P(-.018+sx*.205,.60+i*.075),u(.015),b)
    for i,tx in enumerate(''):
        an=np.pi*(1.14+.72*i/7)
        q=(cx+np.cos(an)*u(.255),cy+np.sin(an)*u(.255));s=cv2.getTextSize(tx,cv2.FONT_HERSHEY_TRIPLEX,2.1,8)[0];o=(int(q[0]-s[0]/2),int(q[1]+s[1]/2));cv2.putText(I,tx,o,cv2.FONT_HERSHEY_TRIPLEX,2.1,(15,15,15),16,16);cv2.putText(I,tx,o,cv2.FONT_HERSHEY_TRIPLEX,2.1,rgb(b),5,16)
    for i in range(3):lampe(I,P(-.10+i*.085,.86),u(.012),[b,c,b][i])
    # moitié basse sombre et liserés
    for rr in(.0,.006):cv2.polylines(I,[np.array([P(-.262+rr,.02),P(-.262+rr,.99),P(.224-rr,.99),P(.224-rr,.02)],'i4')],False,rgb(b if rr else d),4,16)
    pl.append(cv2.resize(I,(512,968),interpolation=cv2.INTER_AREA))
    g=cadre(cv2.convertScaleAbs(FO[t],alpha=1.25,beta=8),1024,840);v=np.clip(1.15-np.hypot(*np.meshgrid(np.linspace(-1,1,1024),np.linspace(-1,1,840)))*.55,0,1)[...,None];g=(g*v).astype('u1')
    if t==3:# volcan en éruption
        pass
    cv2.imwrite(O+f't_fronton{t}.jpg',cv2.resize(g,(512,420),interpolation=3),[1,92])
for t in range(4):cv2.imwrite(O+f't_plateau{t}.jpg',cv2.resize(pl[t],(512,1024),interpolation=3),[1,93])
cv2.imwrite('/tmp/a.jpg',np.hstack(pl))
