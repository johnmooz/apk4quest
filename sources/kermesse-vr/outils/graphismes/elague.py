# retire les modèles et textures que le jeu n'utilise pas, réduit certains reliefs
import json,glob,re,os,cv2
K='/home/claude/kermesse/';src=''.join(open(f).read() for f in glob.glob(K+'src/**/*.gd',recursive=True))
J=json.load(open(K+'mod/index.json'));S=set(re.findall(r'"([\w%]+)"',src));fam={s.split('%d')[0] for s in S if '%d' in s}
g={n for n in J if n in S or any(n.startswith(p) and n[len(p):].isdigit() for p in fam)}
for n in sorted(set(J)-g):print('-',n,end=' ');del J[n];os.path.exists(K+f'mod/{n}.bin') and os.remove(K+f'mod/{n}.bin')
json.dump(J,open(K+'mod/index.json','w'),separators=(',',':'))
ut={s[k].replace('.jpg','').replace('.png','') for v in J.values() for s in v['s'] for k in('tex','n','orm') if s[k]}
for f in glob.glob(K+'mod/*.jpg')+glob.glob(K+'mod/*.png'):
    if os.path.basename(f).rsplit('.',1)[0] not in ut:os.remove(f);os.path.exists(f+'.import') and os.remove(f+'.import')
D=re.search(r'const D := \{(.*?)\n# teinte|const D := \{(.*?)\}\n',open(K+'src/mat.gd').read(),re.S).group(0);tx=set(re.findall(r'\["(\w+)"',D))
for f in glob.glob(K+'tex/*.jpg'):
    n=os.path.basename(f)[:-4];b=n[:-2] if n.endswith('_n') else n
    if b.startswith('ciel') or b.startswith('t_fronton') or b=='grille' or b in tx:continue
    print('-tex',n,end=' ');os.remove(f);os.path.exists(f+'.import') and os.remove(f+'.import')
for n in 'ecorce tuile ardoise planche2 pre moellon palme brique bois pierre lattes damier'.split():
    f=K+f'tex/{n}_n.jpg';a=cv2.imread(f)
    if a.shape[0]>512:cv2.imwrite(f,cv2.resize(a,(512,512),interpolation=3),[1,92])
print()
