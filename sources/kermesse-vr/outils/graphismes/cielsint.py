import sys,cv2,numpy as np
sys.path.insert(0,'/home/claude/lib');from hdr import lit,ton,auto
for n,s,ev,t in(('bar','warm_bar',-1.6,(1,.92,.82)),('neon','circus_arena',-1.9,(.95,.75,1.35))):
    a=lit(s);i=ton(a,auto(a)+ev,4,1.1)*np.array(t);cv2.imwrite(f'/home/claude/kermesse/tex/ciel_{n}.jpg',(cv2.resize(np.clip(i,0,1),(1024,512),interpolation=3)*255).astype('u1')[...,::-1],[1,90])
