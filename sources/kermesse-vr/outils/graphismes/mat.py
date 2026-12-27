# textures photo (Poly Haven, ambientCG, CC0) ramenées à une clarté neutre : la teinte vient des sommets
import cv2,numpy as np,glob
X='/home/claude/lib/x/';O='/home/claude/kermesse/tex/'
D={'herbe':'Grass004','pre':'forrest_ground_01','sable':'aerial_beach_01','greve':'coast_sand_01','gravier':'gravel_floor_02','neige':'Snow010A','bois':'oak_veneer_01','fil':'walnut_veneer','planches':'weathered_planks','parquet':'herringbone_parquet',
'pierre':'rock_boulder_dry','moellon':'stone_wall','gres':'sandstone_blocks_05','brique':'brick_wall_006','tuile':'clay_roof_tiles_02','ardoise':'roof_slates_03','uni':'painted_plaster_wall','feutre':'scuba_suede','tissu':'rough_linen','ecorce':'Bark014','palme':'palm_bark',
'lune':'moon_01','moquette':'polar_fleece','damier':'floor_tiles_06','pave':'cobblestone_floor_08','caoutchouc':'rubberized_track','planche2':'weathered_brown_planks','lattes':'wood_floor'}
PET=set('uni feutre tissu fil caoutchouc moquette palme'.split());V={}
for k,s in D.items():
    d=(glob.glob(X+s+'/1*/*_diff_1k.jpg')+glob.glob(X+s+'/1*/*_col_1k.jpg')+glob.glob(X+s+'/1*/*Color.jpg'))[0];n=(glob.glob(X+s+'/1*/*nor_gl_1k.jpg')+glob.glob(X+s+'/1*/*NormalGL.jpg'))[0]
    a=(cv2.imread(d).astype('f4')/255)**2.2;N=cv2.imread(n);t=512 if k in PET else 1024
    a=cv2.resize(a,(1024,1024),interpolation=3);N=cv2.resize(N,(1024,1024),interpolation=3)
    if k!='lune':# enlève les grandes taches qui trahissent la répétition
        w=np.tile(a,(3,3,1));h=a.shape[0];g=cv2.resize(cv2.GaussianBlur(cv2.resize(w,(384,384),interpolation=3),(0,0),22),(3*h,3*h))[h:2*h,h:2*h];q=.65 if k not in('damier','gres','moellon','pave') else .3;a=a/(g/g.mean((0,1)))**q
    m=a.mean((0,1));c=np.maximum(m.max()*1.25,.42) if k!='neige' else .85
    b=a/m*c;ex=np.maximum(b-1,0);b=np.clip(b,0,1);V[k]=(m/c)[::-1]
    im=cv2.resize((b**(1/2.2)*255).round().astype('u1'),(t,t),interpolation=3);cv2.imwrite(O+k+'.jpg',im,[1,90]);cv2.imwrite(O+k+'_n.jpg',cv2.resize(N,(t,t),interpolation=3),[1,92])
print('const VRAI := {'+', '.join('"%s": Color(%.2f, %.2f, %.2f)'%((k,)+tuple(np.clip(v,0,1)**(1/2.2))) for k,v in V.items())+'}')
