# mod.py : modèles photoscannés (Poly Haven CC0) allégés pour le casque -> mod/<nom>.bin + textures
import json,glob,sys,os,struct,re,numpy as np,cv2,meshoptimizer as mo
import ctypes as C
from meshoptimizer import simplifier as _s
_f=C.c_float;_p=C.POINTER(C.c_float);_u=C.POINTER(C.c_uint);_z=C.c_size_t
_s.lib.meshopt_simplifyWithAttributes.argtypes=[_u,_u,_z,_p,_z,_z,_p,_z,_p,_z,C.POINTER(C.c_ubyte),_z,_f,C.c_uint,_p];_s.lib.meshopt_simplifyWithAttributes.restype=_z
X='/home/claude/lib/x/';O='/home/claude/kermesse/mod/';os.makedirs(O,exist_ok=True)
# nom court : (modèle, triangles visés, taille texture, options) — inc/exc : motifs de noms d'objets, sep : un fichier par objet, recentre
M={
'table_pn':('wooden_picnic_table',3000,1024,{}),'table_jardin':('outdoor_table_chair_set_01',2600,512,{}),
'tabouret':('metal_stool_01',2200,512,{}),'tabouret2':('bar_chair_round_01',1800,512,{}),'canape':('sofa_02',2200,512,{}),'table_ronde':('round_wooden_table_01',2000,512,{}),'fauteuil':('mid_century_lounge_chair',2500,512,{}),
'flechettes':('dartboard',900,512,{}),'cadre1':('fancy_picture_frame_01',900,512,{}),'cadre2':('fancy_picture_frame_02',1500,512,{}),'cadre3':('hanging_picture_frame_02',700,512,{'exc':'','matexc':'glass'}),'horloge':('wall_clock',1200,512,{'matexc':'glass'}),
'bouteilles':('wine_bottles_01',1100,512,{'sep':1}),'tonneau':('wine_barrel_01',1800,512,{}),'lampe':('hanging_industrial_lamp',2200,512,{}),'lampion':('chinese_chandelier',2600,512,{}),'lanterne':('wooden_lantern_01',2600,512,{'matexc':'glass'}),
'reverbere':('street_lamp_01',4200,1024,{'matexc':'glass'}),'bouee':('lifebuoy',1200,512,{}),'ukulele':('Ukulele_01',1800,512,{}),'nain':('garden_gnome',2600,512,{}),'arrosoir':('watering_can_metal_01',1800,512,{}),'foyer':('stone_fire_pit',2400,1024,{}),
'caisse':('wooden_crate_02',1500,512,{}),'canon':('cannon_01',6500,1024,{}),'jardiniere':('planter_box_02',1500,512,{}),'pot1':('potted_plant_01',5000,1024,{'exc':'pebbles','alpha':1}),'pot2':('potted_plant_02',5000,1024,{'exc':'dirt','alpha':1}),'pot4':('potted_plant_04',2500,512,{}),
'ballon':('dirty_football',1800,1024,{'centre':1}),'hachette':('hatchet',2500,1024,{}),'hache':('wooden_axe',2500,1024,{}),'carabine':('bolt_action_rifle_7_62',9000,1024,{'exc':'bullet|scope|wrap'}),
'pomme':('food_apple_01',900,512,{'centre':1}),'kiwi':('food_kiwi_01',700,512,{'centre':1}),'citronvert':('food_lime_01',700,512,{'centre':1}),'citron':('lemon',700,512,{'centre':1}),'grenade':('food_pomegranate_01',900,512,{'centre':1}),
'maillet':('wooden_hammer_01',1500,512,{}),'canard':('rubber_duck_toy',1500,512,{}),'roc1':('boulder_01',1400,1024,{}),'roc2':('namaqualand_boulder_02',1200,1024,{}),'roc3':('namaqualand_boulder_04',1200,1024,{}),'rocm':('rock_moss_set_01',900,1024,{'sep':1}),'rocs':('rock_moss_set_02',700,1024,{'sep':1}),
'lune1':('moon_rock_01',900,512,{'inc':'LOD1','fois':6}),'lune2':('moon_rock_02',900,512,{'fois':6}),'lune3':('moon_rock_03',900,512,{'fois':8}),'lune4':('moon_rock_04',900,512,{'fois':8}),'souche':('tree_stump_01',2000,1024,{}),
'balise':('ocean_buoy',2500,512,{}),'baril':('Barrel_01',900,512,{}),'baril2':('Barrel_02',900,512,{}),'chaise':('plastic_monobloc_chair_01',1300,512,{}),'coffre':('treasure_chest',2600,512,{}),'munitions':('ammo_box',900,512,{}),'jerrycan':('metal_jerrycan',1300,512,{}),'caisse_mil':('wooden_military_crate',2000,512,{}),
'beton':('concrete_road_barrier',900,512,{}),'pneu':('old_tyre',900,512,{}),'coussins':('throw_pillows_01',900,512,{}),'voilier':('dutch_ship_medium',14000,1024,{'alpha':1}),'coquillage':('lambis_shell',700,512,{}),'tronc':('dead_tree_trunk_02',1300,1024,{}),'seau':('wooden_bucket_01',1000,512,{}),'cheval':('horse_statue_01',2500,512,{}),
'herbe1':('grass_medium_01',0,1024,{'inc':'(tall|small_a|small_b)','sep':1,'alpha':1}),'herbe2':('grass_medium_02',0,512,{'sep':1,'alpha':1}),'fleur1':('flower_gazania',500,512,{'sep':1,'alpha':1}),'fleur2':('flower_ursinia',600,512,{'sep':1,'alpha':1}),'fleur3':('flower_empodium',0,512,{'sep':1,'alpha':1}),'pissenlit':('dandelion_01',500,512,{'sep':1,'alpha':1}),
'fougere':('fern_02',0,512,{'sep':1,'alpha':1}),'aloes':('quiver_tree_02',4500,1024,{}),'arbuste':('othonna_cerarioides',5000,1024,{'inc':'_[de]$','sep':1,'alpha':1}),'celandine':('celandine_01',500,512,{'sep':1,'alpha':1})}
CT={5120:'i1',5121:'u1',5122:'<i2',5123:'<u2',5125:'<u4',5126:'<f4'};NC={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4}
class G:
    def __init__(s,m):
        s.d=glob.glob(X+m+'/1k/')[0];s.g=json.load(open(glob.glob(s.d+'*.gltf')[0]));s.b=[np.memmap(s.d+b['uri'],'u1','r') for b in s.g['buffers']]
    def acc(s,i):
        a=s.g['accessors'][i];v=s.g['bufferViews'][a['bufferView']];dt=np.dtype(CT[a['componentType']]);n=NC[a['type']];st=v.get('byteStride',0);o=v.get('byteOffset',0)+a.get('byteOffset',0);b=s.b[v['buffer']]
        if st and st!=dt.itemsize*n: r=np.lib.stride_tricks.as_strided(b[o:],(a['count'],dt.itemsize*n),(st,1)).copy().view(dt)
        else:r=np.frombuffer(b[o:o+a['count']*n*dt.itemsize].tobytes(),dt)
        r=r.reshape(-1,n) if n>1 else r.reshape(-1)
        if a.get('normalized'):r=r.astype('f4')/np.iinfo(dt).max
        return r
    def noeuds(s):
        def mat(n):
            if 'matrix' in n:return np.array(n['matrix']).reshape(4,4).T
            T=np.eye(4);q=n.get('rotation',[0,0,0,1]);x,y,z,w=q;R=np.array([[1-2*(y*y+z*z),2*(x*y-z*w),2*(x*z+y*w)],[2*(x*y+z*w),1-2*(x*x+z*z),2*(y*z-x*w)],[2*(x*z-y*w),2*(y*z+x*w),1-2*(x*x+y*y)]]);T[:3,:3]=R*np.array(n.get('scale',[1,1,1]));T[:3,3]=n.get('translation',[0,0,0]);return T
        out=[]
        def va(i,P):
            n=s.g['nodes'][i];T=P@mat(n)
            if 'mesh' in n:out.append((n['name'],T,s.g['meshes'][n['mesh']]))
            for c in n.get('children',[]):va(c,T)
        for i in s.g['scenes'][0]['nodes']:va(i,np.eye(4))
        return out
    def image(s,t):
        if t is None:return None
        return s.d+s.g['images'][s.g['textures'][t['index']].get('source',0)]['uri']
def reduit(p,n,uv,idx,cible):
    if cible<=0 or len(idx)//3<=cible:return p,n,uv,idx
    q=np.unique(np.concatenate([p,n,uv],1),axis=0,return_inverse=True);V=q[0].astype('f4');idx=q[1].reshape(-1)[idx].astype('u4')
    P=np.ascontiguousarray(V[:,:3]);A=np.ascontiguousarray(V[:,3:]);out=np.zeros(len(idx),'u4');err=np.zeros(1,'f4')
    w=np.array([.35,.35,.35,.5,.5],'f4');k=mo.simplify_with_attributes(out,idx,P,A,w,target_index_count=int(cible*3),target_error=.08,result_error=err)
    if k>cible*3*1.35:
        out2=np.zeros(len(idx),'u4');k2=mo.simplify(out2,idx,P,target_index_count=int(cible*3),target_error=.15);
        if k2<k:out,k=out2,k2
        if k>cible*3*1.35:
            Q,inv=np.unique(P,axis=0,return_inverse=True);i3=inv.reshape(-1)[idx].astype('u4');out3=np.zeros(len(idx),'u4');k3=mo.simplify_sloppy(out3,i3,np.ascontiguousarray(Q),target_index_count=int(cible*3),target_error=1.) if False else 0
            out2=np.zeros(len(idx),'u4');k2=mo.simplify_with_attributes(out2,idx,P,A,w*.3,target_index_count=int(cible*3),target_error=1.,options=32,result_error=err)
            if 0<k2<k:out,k=out2,k2
    out=out[:k];u,inv=np.unique(out,return_inverse=True);V=V[u];return V[:,:3],V[:,3:6],V[:,6:8],inv.astype('u4')
TEX={}
def texture(g,mi,nom,t,alpha):
    m=g.g['materials'][mi];pb=m.get('pbrMetallicRoughness',{});d=g.image(pb.get('baseColorTexture'));cle=os.path.basename(d) if d else m['name'];
    if cle in TEX:return TEX[cle]
    b=nom+('' if not any(v['tex'].startswith(nom) for v in TEX.values() if v['tex']) else '_%d'%len(TEX));r={'tex':'','n':'','r':pb.get('roughnessFactor',1),'m':pb.get('metallicFactor',1),'a':0,'orm':'','c':pb.get('baseColorFactor',[1,1,1,1])[:3]}
    if d:
        im=cv2.imread(d);a=None;H,W=im.shape[:2];tt=(min(t,W),min(t,H))
        arm=g.image(pb.get('metallicRoughnessTexture'));A=cv2.imread(arm) if arm else None
        nr=g.image(m.get('normalTexture'))
        if A is not None:
            A=cv2.resize(A,(W,H));me=A[...,0].mean()/255;ro=A[...,1].mean()/255;oc='arm' in arm
            if oc:im=(im*((A[...,2:3]/255.)**.8)).astype('u1')
            ms=A[...,0].std()/255;r['r']=round(float(ro),2);r['m']=round(float(me),2) if pb.get('metallicFactor',1)>0 else 0
            if (ms>.12 or A[...,1].std()/255>.16) and not alpha:r['orm']=b+'_o';cv2.imwrite(O+b+'_o.jpg',cv2.resize(A,(max(256,tt[0]//2),max(256,tt[1]//2)),interpolation=3),[1,88])
        if alpha and m.get('alphaMode') in('MASK','BLEND',None):
            lum=im.max(2).astype('f4')
            if (lum<9).mean()>.12:
                a=np.clip((cv2.GaussianBlur(lum,(0,0),.8)-9)/16,0,1);k=(a>.6).astype('u1')
                # la couleur déborde sous le vide pour éviter le liseré noir
                c=im.astype('f4');w=k.astype('f4');acc=c*w[...,None];s=w.copy();
                res=acc.copy();dn=s.copy()
                for q in(2,4,8,16,32):
                    ga=cv2.GaussianBlur(acc,(0,0),q);gs=cv2.GaussianBlur(s,(0,0),q);v=(dn<.5)&(gs>1e-3);res[v]=(ga/np.maximum(gs,1e-6)[...,None])[v];dn[v]=1
                im=np.where(k[...,None]>0,im,np.clip(res,0,255)).astype('u1');r['a']=1
        im=cv2.resize(im,tt,interpolation=3)
        if a is not None:im=np.dstack([im,(cv2.resize(a,tt,interpolation=3)*255).astype('u1')])
        ext='.png' if a is not None else '.jpg';cv2.imwrite(O+b+ext,im,[1,92] if ext=='.jpg' else []);r['tex']=b+ext
        if nr:cv2.imwrite(O+b+'_n.jpg',cv2.resize(cv2.imread(nr),(min(512,tt[0]),min(512,tt[1])),interpolation=3),[1,92]);r['n']=b+'_n.jpg'
        if r['orm']:r['orm']+='.jpg'
    TEX[cle]=r;return r
def objet(nom,mod,cible,t,ech): # modèles ambientCG (OBJ)
    d=X+mod+'/LQ-1K-JPG/';V=[];U=[];F=[]
    for l in open(d+mod+'_LQ-1K-JPG.obj'): # OBJ
        p=l.split()
        if not p:continue
        if p[0]=='v':V.append([float(x) for x in p[1:4]])
        elif p[0]=='vt':U.append([float(x) for x in p[1:3]])
        elif p[0]=='f':
            q=[tuple(int(z or 0) for z in x.split('/')[:2]) for x in p[1:]]
            for k in range(1,len(q)-1):F.append((q[0],q[k],q[k+1]))
    V=np.array(V,'f4');U=np.array(U,'f4');V=(V-(V.max(0)+V.min(0))/2)*ech;T=np.array(F);iv=T[...,0]-1;fn=np.cross(V[iv[:,1]]-V[iv[:,0]],V[iv[:,2]]-V[iv[:,0]]);N=np.zeros_like(V)
    for k in range(3):np.add.at(N,iv[:,k],fn)
    N/=np.linalg.norm(N,axis=1,keepdims=True)+1e-9;P=V[iv].reshape(-1,3);NN=N[iv].reshape(-1,3);UU=U[T[...,1]-1].reshape(-1,2).copy();UU[:,1]=1-UU[:,1];P,NN,UU,I=reduit(P,NN,UU,np.arange(len(P),dtype='u4'),cible)
    open(O+nom+'.bin','wb').write(struct.pack('<III',1,len(P),len(I))+P.astype('<f4').tobytes()+NN.astype('<f4').tobytes()+UU.astype('<f4').tobytes()+I.reshape(-1,3)[:,::-1].astype('<i4').tobytes())
    for a,b in(('Color',''),('NormalGL','_n')):cv2.imwrite(O+nom+b+'.jpg',cv2.resize(cv2.imread(d+mod+'_LQ-1K-JPG_'+a+'.jpg'),(t,t),interpolation=3),[1,92])
    dd=(P.max(0)-P.min(0));print(nom,len(T),'->',len(I)//3,dd);return {nom:{'s':[{'tex':nom+'.jpg','n':nom+'_n.jpg','r':.35,'m':0,'a':0,'orm':'','c':[1,1,1]}],'d':[round(float(x),3) for x in dd],'t':len(I)//3}}
def fait(nom):
    if nom=='pasteque':return objet(nom,'3DMelon001',1100,1024,1)
    if nom=='mangue':return objet(nom,'3DMango001',800,512,1)
    mod,cible,t,o=M[nom];
    if not os.path.isdir(X+mod):print('absent',mod);return {}
    g=G(mod);TEX.clear();L=[]
    for (nn,T,me) in g.noeuds():
        if o.get('inc') and not re.search(o['inc'],nn):continue
        if o.get('exc') and re.search(o['exc'],nn):continue
        ps=[]
        for p in me['primitives']:
            mi=p.get('material',0)
            if o.get('matexc') and re.search(o['matexc'],g.g['materials'][mi]['name'],re.I):continue
            P=g.acc(p['attributes']['POSITION']).astype('f4');N=g.acc(p['attributes']['NORMAL']).astype('f4');U=g.acc(p['attributes']['TEXCOORD_0']).astype('f4');I=g.acc(p['indices']).astype('u4')
            P=P@T[:3,:3].T.astype('f4')+T[:3,3].astype('f4');N=N@np.linalg.inv(T[:3,:3]).astype('f4');N/=np.linalg.norm(N,axis=1,keepdims=True)+1e-9;ps.append((mi,P,N,U,I))
        if ps:L.append((nn,ps))
    if o.get('sep'):gr=[(nom+'_%d'%k,[l]) for k,l in enumerate(L)]
    else:gr=[(nom,L)]
    R={}
    for n2,obs in gr:
        S={}
        for _,ps in obs:
            for mi,P,N,U,I in ps:
                s=S.setdefault(mi,[[],[],[],[],0]);s[0].append(P);s[1].append(N);s[2].append(U);s[3].append(I+s[4]);s[4]+=len(P)
        S={k:[np.concatenate(v[q]) for q in range(4)] for k,v in S.items()};tot=sum(len(v[3])//3 for v in S.values());A=np.concatenate([v[0] for v in S.values()]);mn,mx=A.min(0),A.max(0);c=np.array([(mn[0]+mx[0])/2,(mn[1]+mx[1])/2 if o.get('centre') else mn[1] if not o.get('sol') else 0,(mn[2]+mx[2])/2],'f4');e=o.get('fois',1)
        d=b'';surf=[];nt=0
        for mi,(P,N,U,I) in S.items():
            P,N,U,I=reduit(P,N,U,I,cible*len(I)/3/tot if cible else 0);P=(P-c)*e;d+=struct.pack('<II',len(P),len(I))+P.astype('<f4').tobytes()+N.astype('<f4').tobytes()+U.astype('<f4').tobytes()+I.reshape(-1,3)[:,::-1].astype('<i4').tobytes();nt+=len(I)//3
            surf.append(texture(g,mi,nom,t,o.get('alpha')))
        open(O+n2+'.bin','wb').write(struct.pack('<I',len(S))+d);R[n2]={'s':[dict(x) for x in surf],'d':[round(float(x),3) for x in (mx-mn)*e],'t':nt}
        print('%-14s %6d -> %5d tri  %s %s'%(n2,tot,nt,R[n2]['d'],[ (x['tex'],x['r'],x['m'],x['a']) for x in surf]))
    return R
if __name__=='__main__':
    f=O+'index.json';J=json.load(open(f)) if os.path.exists(f) else {}
    for n in sys.argv[1:] or list(M)+['pasteque','mangue']:J.update(fait(n))
    json.dump(J,open(f,'w'),separators=(',',':'))
