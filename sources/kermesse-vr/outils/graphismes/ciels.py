import sys,subprocess,numpy as np,cv2,os
sys.path.insert(0,'/home/claude/lib');from hdr import lit,ton,auto
# nom : source, ev en plus, blanc, saturation, recul d'horizon (rangées /1024), teinte
D={"jardin":("golden_gate_hills",-.25,5,1.12),"plage":("kloofendal_48d_partly_cloudy_puresky",-.35,5,1.18),"camping":("champagne_castle_1",-.2,5,1.25),"paris":("kloppenheim_06_puresky",-.1,5,1.25),
"bretagne":("sunflowers_puresky",-.2,5,1.25),"montagne":("horn-koppe_snow",-.35,5,1.15),"egypte":("goegap",-.55,5,.95),"japon":("citrus_orchard_puresky",.0,5,1.35),"foire":("rogland_clear_night",-2.6,5,1.5)}
def s2l(c):return c**2.2
def mont(m,az,el,em,W=8192):
    H=int(W*em/360);b=np.frombuffer(subprocess.run(['./mont',str(m),str(W),str(H),str(em),str(az),str(el)],stdout=-1).stdout,'f4').reshape(H,W,4);cov=(b[...,3:]>0).astype('f4');b=np.concatenate([b*cov,cov],2)
    return cv2.resize(b,(W//2,H//2),interpolation=cv2.INTER_AREA)
O='/home/claude/kermesse/tex/'
for n in sys.argv[1:] or D:
    s,ev,bl,sa=D[n];a=lit(s).astype('f4');E=auto(a)+ev;y=np.unravel_index(cv2.GaussianBlur(a.mean(2),(0,0),4).argmax(),a.shape[:2]);azs=y[1]/2048*360-180;els=90-y[0]/1024*180
    a=cv2.resize(np.minimum(a,300),(4096,2048),interpolation=cv2.INTER_CUBIC);a=np.maximum(a,0)
    t=ton(a,E,bl,sa).astype('f4')
    if n in('plage','egypte'):t=t*np.array([.90,1.07,.99],'f4')
    if n=='foire':t=np.clip((t-.17)*1.25,0,1)*np.array([.80,.88,1.30],'f4')+np.array([.02,.025,.06],'f4')
    if n=='camping':t=t*np.array([1.10,1.0,.92],'f4')
    fl=cv2.GaussianBlur(t,(0,0),1.6);t=np.clip(t+(t-fl)*.7,0,1)
    if n in('montagne','japon'):
        m=0 if n=='montagne' else 1;em=30 if m==0 else 22
        # montagne : relief dans le repère de la photo (nord = milieu de l'image)
        b=mont(m,azs if m==0 else azs,max(els,16 if m else 24),em);h=b.shape[0];y1=1030;cov=b[...,4:];base=np.maximum(cov,1e-4);al=b[...,3:4]/base
        z=t[y1-h:y1];hz=s2l(cv2.GaussianBlur(t[960:1000].mean(0,keepdims=True),(601,1),0));hz=hz*(.92 if m==0 else .95)
        im=b[...,:3]/base*(.62 if m==0 else .55)
        if m:im=im*np.array([1.15,.92,.98])
        al=al if m==0 else al**1.9;im=im*al+hz*(1-al);im=np.clip(im/(1+im*.12),0,1)**(1/2.2);t[y1-h:y1]=z*(1-cov)+im*cov;t[y1:]=cv2.GaussianBlur(t[y1-12:y1].mean(0,keepdims=True),(301,1),0)
    # sous l'horizon : prolonge doucement la couleur moyenne du bas
    H0=1032 if n in('montagne','japon') or n in('plage','paris','bretagne') else 1060
    if n in('plage','paris','bretagne'):t[1018:]=t[1010:1018].mean(0,keepdims=True)
    bas=cv2.GaussianBlur(t[H0-14:H0].mean(0,keepdims=True),(401,1),0);k=np.clip((np.arange(2048)-H0+40)/60,0,1)[:,None,None];t=t*(1-k)+bas*k
    t=t.astype('f4');cv2.imwrite(O+f'ciel_{n}.jpg',(np.clip(t,0,1)*255+np.random.rand(*t.shape[:2],1)-.5).clip(0,255).round().astype('u1')[...,::-1],[1,88])
    lin=t[1000:1024].reshape(-1,3).mean(0);zen=t[200:900].reshape(-1,3).mean(0)
    print(n,'soleil az %.0f el %.0f'%(azs,els),'horizon',lin.round(2),'ciel',zen.round(2),os.path.getsize(O+f'ciel_{n}.jpg')//1024,'Ko')
