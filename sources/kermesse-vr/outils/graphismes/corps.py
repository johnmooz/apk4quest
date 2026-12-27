# personnages sculptés : volumes fondus (champs de distance) -> maillage lisse allégé. UV = masques de couleur
import numpy as np,struct,json,sys
from skimage.measure import marching_cubes
sys.path.insert(0,'/home/claude/gen/v2');import mod
from mod import reduit
O='/home/claude/kermesse/mod/'
def grille(mn,mx,h):
    ax=[np.arange(mn[i],mx[i]+h,h,dtype='f4') for i in range(3)];return np.stack(np.meshgrid(*ax,indexing='ij'),-1)
def ell(P,c,r):
    q=(P-np.array(c,'f4'))/np.array(r,'f4');k=np.linalg.norm(q,axis=-1);k2=np.linalg.norm(q/np.array(r,'f4'),axis=-1)+1e-9;return k*(k-1)/k2
def cap(P,a,b,ra,rb=None):
    a,b=np.array(a,'f4'),np.array(b,'f4');rb=ra if rb is None else rb;ba=b-a;t=np.clip(((P-a)@ba)/(ba@ba),0,1);return np.linalg.norm(P-a-t[...,None]*ba,axis=-1)-(ra+(rb-ra)*t)
def su(a,b,k):h=np.clip(.5+.5*(b-a)/k,0,1);return b*(1-h)+a*h-k*h*(1-h)
def inter(a,b,k):return -su(-a,-b,k)
def sub(a,b,k):return -su(-a,b,k)
def sort(nom,D,mn,h,tri,masque=None):
    V,F,N,_=marching_cubes(D,0,spacing=(h,)*3);V=(V+np.array(mn)).astype('f4');N=N.astype('f4')
    # normales par gradient (lisses), vers l'extérieur
    g=np.gradient(D,h);ix=np.clip(((V-np.array(mn))/h).round().astype(int),0,np.array(D.shape)-1);n=np.stack([g[i][ix[:,0],ix[:,1],ix[:,2]] for i in range(3)],1);n/=np.linalg.norm(n,axis=1,keepdims=True)+1e-9
    U=np.zeros((len(V),2),'f4') if masque is None else masque(V,n).astype('f4');I=F.reshape(-1).astype('u4');c=np.cross(V[F[:,1]]-V[F[:,0]],V[F[:,2]]-V[F[:,0]]);
    if (c*n[F[:,0]]).sum()<0:I=I.reshape(-1,3)[:,::-1].reshape(-1)
    P,NN,UU,I=reduit(V,n.astype('f4'),U,np.ascontiguousarray(I),tri);open(O+nom+'.bin','wb').write(struct.pack('<III',1,len(P),len(I))+np.ascontiguousarray(P).astype('<f4').tobytes()+np.ascontiguousarray(NN).astype('<f4').tobytes()+np.ascontiguousarray(UU).astype('<f4').tobytes()+I.reshape(-1,3)[:,::-1].astype('<i4').tobytes());d=(P.max(0)-P.min(0));print(nom,len(F),'->',len(I)//3,d.round(3));J[nom]={'s':[{'tex':'','n':'','r':.5,'m':0,'a':0,'orm':'','c':[1,1,1]}],'d':[round(float(x),3) for x in d],'t':len(I)//3}
J=json.load(open(O+'index.json'))
def sym(P):Q=P.copy();Q[...,0]=np.abs(Q[...,0]);return Q
# ---- tête
h=.0026;mn=(-.135,-.20,-.150);P=grille(mn,(.135,.145,.135),h);S=sym(P)
d=ell(P,(0,.030,.012),(.097,.108,.112));d=su(d,ell(P,(0,-.035,-.022),(.074,.082,.082)),.045);d=su(d,ell(P,(0,-.088,-.062),(.030,.022,.026)),.035)
d=su(d,ell(S,(.050,-.020,-.066),(.026,.022,.022)),.030)            # pommettes
d=su(d,ell(S,(.032,.050,-.090),(.030,.0085,.012)),.022)             # arcades
OE=(.0365,.018,-.0815);d=sub(d,ell(S,(.037,.018,-.106),(.022,.014,.018)),.018)
paup=np.linalg.norm(S-np.array(OE,'f4'),axis=-1)-.0236;d=su(d,paup,.007)
fente=ell(S,(OE[0]+.0005,OE[1]+.0002,OE[2]-.022),(.0172,.0088,.030));d=sub(d,fente,.0022)
d=su(d,cap(P,(0,.026,-.098),(0,-.010,-.117),.0062,.0092),.014);d=su(d,ell(P,(0,-.0135,-.1165),(.0125,.0098,.0120)),.007);d=su(d,ell(S,(.0125,-.0165,-.1075),(.0072,.0065,.0095)),.006);d=sub(d,ell(S,(.0062,-.0225,-.1145),(.0036,.0034,.0050)),.003)
y=P[...,1]-.55*np.clip(np.abs(P[...,0]),0,.03)**1.5*3.2*0;c=np.abs(P[...,0])/.027;co=.0055*c**2
d=su(d,ell(P-np.stack([0*P[...,0],co,.018*c**2*.55],-1),(0,-.0440,-.1035),(.0245,.0050,.0085)),.006);d=su(d,ell(P-np.stack([0*P[...,0],co,.018*c**2*.55],-1),(0,-.0535,-.1015),(.0205,.0062,.0090)),.006)
bz=np.maximum(np.abs(P[...,1]-(-.0484+co))-.0010,np.maximum(np.abs(P[...,0])-.027,P[...,2]+.085));d=sub(d,bz,.0024)
d=su(d,cap(P,(0,-.07,.020),(0,-.20,.022),.047,.050),.030)
o=ell(S,(.100,.004,.014),(.011,.031,.021));o=sub(o,ell(S,(.112,.006,.008),(.010,.021,.013)),.006);d=su(d,o,.006)
def mt(V,n):
    x,y,z=np.abs(V[:,0]),V[:,1],V[:,2];co=.0055*(x/.027)**2;l=np.exp(-(((y-co+.0488)/.0078)**4+(x/.0265)**6))*(z<-.075);j=np.exp(-(((x-.052)/.022)**2+((y+.022)/.020)**2))*(z<-.03);nz=np.exp(-((x/.012)**2+((y+.012)/.010)**2))*(z<-.10);return np.stack([l,np.clip(j*.8+nz*.45,0,1)],1)
sort('tete',d,mn,h,3600,mt)
# ---- cheveux : courts en mèches, et mi-longs
def mech(P,n,amp):
    a=np.arctan2(P[...,0],-(P[...,2]-.02));f=np.arctan2(np.hypot(P[...,0],P[...,2]-.012),P[...,1]-.03);return amp*(np.sin(a*n+np.sin(f*7)*1.6)*.6+np.sin(a*n*2.3+f*9+1)*.4)*np.clip(f*1.4,0,1)
R=grille((-.15,-.17,-.15),(.15,.18,.155),.003);T=sym(R)
for nom,k in(('cheveux0',0),('cheveux1',1)):
    b=ell(R,(0,.040,.018),(.108,.116,.120))-mech(R,17 if k==0 else 11,.0052);b=su(b,ell(R,(.030,.128,-.050),(.055,.026,.045))-mech(R,14,.005),.030) # houppe
    if k:b=su(b,ell(R,(0,-.045,.055),(.096,.100,.066))-mech(R,13,.005),.03)
    vis=np.maximum(ell(R,(0,-.018,-.110),(.082,.082 if k==0 else .088,.095)),-1e9);b=sub(b,vis,.010)
    b=np.maximum(b,-(R[...,1]+(.045 if k==0 else .150)-.0*R[...,2])) if k else inter(b,-(R[...,1]+.052-.35*np.clip(R[...,2]+.02,-.1,.02)),.012)
    b=sub(b,ell(T,(.103,-.002,.010),(.020,.034,.024)),.006);sort(nom,b,(-.15,-.17,-.15),.003,2300)
# ---- buste (origine sous la tête ; épaules en y=-.09)
mn=(-.25,-.66,-.17);h=.0052;P=grille(mn,(.25,.04,.17),h);S=sym(P)
d=ell(P,(0,-.20,.0),(.158,.150,.108));d=su(d,ell(P,(0,-.42,.0),(.134,.200,.100)),.07);d=su(d,ell(P,(0,-.55,.0),(.142,.070,.104)),.05);d=su(d,cap(S,(.02,-.045,.008),(.165,-.092,.004),.046,.050),.045);d=su(d,ell(S,(.060,-.17,-.068),(.062,.052,.036)),.045);d=su(d,cap(P,(0,.0,.010),(0,-.08,.004),.057,.066),.035)
d=sub(d,cap(P,(0,.06,.004),(0,-.004,.010),.050,.049),.006);d=inter(d,-(P[...,1]+.600),.008)
pl=np.sin((P[...,1]*34+np.abs(P[...,0])*30*np.sign(P[...,2])+np.sin(P[...,0]*23)*1.3))*np.clip((-P[...,1]-.36)/.2,0,1)*.0030;d=d-pl
co=np.linalg.norm(np.stack([np.hypot(P[...,0],P[...,2]-.006)-.0555,(P[...,1]+.006+.30*(P[...,2]))*.75],-1),axis=-1)-.0125;d=np.minimum(d,co)
def mb(V,n):
    r=np.hypot(V[:,0],V[:,2]-.006);c=((V[:,1]+.006+.30*V[:,2])>-.018)&(r<.075);p=(np.abs(V[:,0])<.017)&(V[:,1]>-.17)&(V[:,2]<0);o=(V[:,1]<-.578);return np.stack([np.clip(c*1.+p*.7+o*.8,0,1),0*r],1)
sort('buste',d,mn,h,2000,mb)
# ---- jambes (origine aux hanches, pieds en -.97)
mn=(-.20,-.90,-.17);P=grille(mn,(.20,.09,.17),h);S=sym(P)
d=ell(P,(0,-.01,.004),(.148,.085,.108));d=su(d,cap(S,(.080,-.04,0),(.082,-.46,-.006),.086,.061),.05);d=su(d,cap(S,(.082,-.46,-.006),(.084,-.86,.006),.059,.055),.03)
pl=(np.sin(S[...,1]*46+S[...,0]*28+np.sin(S[...,2]*30)*2)*np.clip(1-np.abs(S[...,1]+.46)/.10,0,1)+np.sin(S[...,1]*62+S[...,0]*20)*np.clip(1-np.abs(S[...,1]+.80)/.09,0,1)*1.2+np.sin(S[...,1]*50+S[...,2]*30+S[...,0]*30)*np.clip(1-np.abs(S[...,1]+.09)/.08,0,1)*.7)*.0034
d=d-pl;d=inter(d,-(P[...,1]+.885),.006);d=inter(d,P[...,1]-.055,.01)
def mj(V,n):x=np.abs(V[:,0]);return np.stack([np.clip((np.abs(x-.142+(-V[:,1])*.0)<.003)*0+(V[:,1]<-.868)*.6+(V[:,1]>.030)*.6,0,1),0*x],1)
sort('jambes',d,mn,h,1800,mj)
# ---- baskets
mn=(-.075,-.11,-.20);h=.0036;P=grille(mn,(.075,.05,.12),h)
d=ell(P,(0,-.045,-.055),(.046,.040,.115));d=su(d,cap(P,(0,.02,.036),(0,-.04,.036),.046,.048),.03);d=sub(d,cap(P,(0,.06,.036),(0,.012,.036),.040),.006);d=inter(d,-(P[...,1]+.062),.006)
s2=np.maximum(np.maximum(ell(P,(0,-.07,-.035),(.054,.2,.130)),P[...,1]+.052),-(P[...,1]+.082));d=np.minimum(d,s2)
la=np.minimum.reduce([cap(P,(-.026,-.012+.0,-.058-.0+k*.022),(.026,-.012,-.058+k*.022),.0035)+0*P[...,0] for k in range(1)]);
def mc(V,n):return np.stack([np.clip((V[:,1]<-.050)*1.+(V[:,2]<-.128)*1.,0,1),((np.abs(np.sin((V[:,2]+.02)*150))>.80)&(np.abs(V[:,0])<.024)&(n[:,1]>.45)&(V[:,2]>-.115)&(V[:,2]<-.01))*1.],1)
sort('basket',d,mn,h,800,mc)
json.dump(J,open(O+'index.json','w'),separators=(',',':'))
