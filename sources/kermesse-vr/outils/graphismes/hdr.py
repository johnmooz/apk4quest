import cv2,numpy as np,sys,os,glob
def lit(n,l=4096):
    f=glob.glob(f'/home/claude/lib/x/{n}/**/*_2k.hdr',recursive=True) or glob.glob(f'/home/claude/lib/hdr/{n}*')
    a=cv2.imread(f[0],cv2.IMREAD_ANYDEPTH|cv2.IMREAD_COLOR)[...,::-1]
    return a
def ton(a,ev=0.,blanc=6.,sat=1.):
    a=np.maximum(a,0)*2**ev
    l=a.max(2,keepdims=True)*.5+a.mean(2,keepdims=True)*.5+1e-6
    m=l*(1+l/blanc**2)/(1+l)
    c=a/l*m
    # débordement ramené vers le blanc
    ex=np.maximum(c.max(2,keepdims=True)-1,0); c=np.minimum(c+ex*.6,1)
    g=c.mean(2,keepdims=True); c=np.clip(g+(c-g)*sat,0,1)
    return np.where(c<.0031308,c*12.92,1.055*c**(1/2.4)-.055)
def auto(a):
    h=a.shape[0]//2;l=a[int(h*.3):h].mean(2);return np.log2(.75/np.exp(np.log(l+1e-4).mean()))
if __name__=='__main__':
    L=[]
    for n in sys.argv[2:]:
        a=lit(n);t=ton(a,auto(a));h=t.shape[0];y=np.unravel_index(cv2.GaussianBlur(a.mean(2),(0,0),4).argmax(),a.shape[:2])
        b=(cv2.resize(t[int(h*.12):int(h*.56)],(1600,int(1600*.22)),interpolation=3)*255).astype('u1')[...,::-1].copy()
        cv2.putText(b,f'{n} ev{auto(a):.1f} soleil az{y[1]/a.shape[1]*360:.0f} el{90-y[0]/a.shape[0]*180:.0f}',(6,20),0,.6,(0,0,0),3);cv2.putText(b,f'{n} ev{auto(a):.1f} soleil az{y[1]/a.shape[1]*360:.0f} el{90-y[0]/a.shape[0]*180:.0f}',(6,20),0,.6,(255,255,255),1);L.append(b)
    cv2.imwrite(sys.argv[1],np.vstack(L))
