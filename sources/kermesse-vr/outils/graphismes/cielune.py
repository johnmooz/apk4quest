import cv2,numpy as np,sys
sys.path.insert(0,'/home/claude/lib');from hdr import lit
R=np.random.default_rng(3);W,H=4096,2048
a=cv2.resize(np.minimum(lit('rogland_clear_night').astype('f4'),5),(W,H),interpolation=2);g=a.mean(2);bg=cv2.GaussianBlur(cv2.resize(g,(512,256),interpolation=3),(0,0),9);bg=cv2.resize(bg,(W,H));k=np.clip((g-bg*1.5)/bg.mean(),0,None);k=np.clip(k*.55,0,1)*0;k=np.roll(k,900,1)
v=np.clip((np.arange(H)[:,None]/H*180-0),0,180);m=np.clip((70-v)/12,0,1)
k=k*m;c=np.dstack([k]*3)
# étoiles fines partout
n=14000;u=R.random(n)*W;z=np.arccos(1-1.02*R.random(n))/np.pi*H;b=R.pareto(1.6,n)*.10+.05
for x,y,q in zip(u.astype(int),z.astype(int),np.clip(b,0,1)):
    if y<H//2+20:c[y,x]=np.maximum(c[y,x],q*np.array([1,.95,.9])**R.uniform(-1,1))
c=np.maximum(c,cv2.GaussianBlur(c,(0,0),.7)*1.4)
# Voie lactée
band=cv2.GaussianBlur(bg,(0,0),3);band=np.roll(np.clip(band/np.median(band)-1,0,1),900,1)*m*.010;c+=band[...,None]*np.array([1,.95,1.1])
# Terre
def fb(x,y,z,o,s):
    import itertools
    r=np.zeros_like(x);A=.5
    def h(i,j,k):q=(np.sin(i*127.1+j*311.7+k*74.7+s)*43758.5453);return q-np.floor(q)
    for _ in range(o):
        i,j,k=np.floor(x),np.floor(y),np.floor(z);f=[x-i,y-j,z-k];f=[t*t*(3-2*t) for t in f];t=0
        for d in itertools.product((0,1),repeat=3):t=t+h(i+d[0],j+d[1],k+d[2])*np.prod([f[e] if d[e] else 1-f[e] for e in range(3)],axis=0)
        r+=A*t;A*=.5;x,y,z=x*2.03,y*2.03,z*2.03
    return r
S=420;yy,xx=np.mgrid[:S,:S];X=(xx-S/2)/(S*.44);Y=-(yy-S/2)/(S*.44);r=np.hypot(X,Y);Z=np.sqrt(np.clip(1-r*r,0,1));t=.4;X2=X*np.cos(t)-Y*np.sin(t);Y2=X*np.sin(t)+Y*np.cos(t)
la=fb(X2*1.7+5,Y2*1.7+2,Z*1.7+9,7,1);terre=np.clip((la-.50)*22,0,1);ar=fb(X2*4+1,Y2*4,Z*4,5,4);w=fb(X2*1.5+3,Y2*3+1,Z*1.5,4,7)
nu=np.clip((fb(X2*2.6+w*2.2+1,Y2*4.2+w*1.4+4,Z*2.6,8,9)-.47)*4.2,0,1)**1.1;gl=np.clip((np.abs(Y2)-.84+ar*.12)*9,0,1)
mer=np.array([.012,.055,.17]);sol=np.array([.10,.15,.05])*(1-ar[...,None])*1.6+np.array([.34,.25,.13])*ar[...,None];C=mer*(1-terre[...,None])+sol*terre[...,None];C=C*(1-gl[...,None])+.8*gl[...,None];C=C*(1-nu[...,None])+np.array([.92,.94,.97])*nu[...,None]
L=np.array([.62,.35,.70]);L/=np.linalg.norm(L);d=np.clip(X*L[0]+Y*L[1]+Z*L[2]+.03,0,1)[...,None];fr=(1-Z)[...,None]**2.6;C=C*d*1.5+np.array([.25,.5,1.])*fr*d**.6*1.1;al=np.clip((1-r)*S*.44/1.5,0,1)[...,None];halo=np.exp(-np.clip(r-1,0,9)*26)[...,None]*np.array([.15,.32,.75])*np.clip(X*L[0]+Y*L[1]+.35,0,1)[...,None]*(r>1)[...,None]
ox,oy=int(W*.41),int(H*.29);s=c[oy:oy+S,ox:ox+S];c[oy:oy+S,ox:ox+S]=s*(1-al)*(r>1)[...,None]+halo+C*al
im=(np.clip(c,0,1)**(1/2.2)*255+R.random((H,W,1))*.9).clip(0,255).astype('u1')[...,::-1];im[1100:]=2
cv2.imwrite('/home/claude/kermesse/tex/ciel_lune.jpg',im,[1,93]);cv2.imwrite('/tmp/a.png',im[300:1050,1100:2700])
