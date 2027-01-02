import glob,re,os
K='/home/claude/kermesse/'
for f in glob.glob(K+'tex/ciel_*.jpg.import')+glob.glob(K+'tex/refl_*.import')+glob.glob(K+'tex/*_r.jpg.import')+glob.glob(K+'img/*.import')+glob.glob(K+'menu/*.import')+glob.glob(K+'icone.png.import'):
    s=open(f).read();t=re.sub(r'compress/mode=\d','compress/mode=1',s);t=t.replace('mipmaps/generate=true','mipmaps/generate=%s'%('true' if '/menu/' in f or '/img/' in f or '_r.jpg' in f else 'false')).replace('detect_3d/compress_to=1','detect_3d/compress_to=0');t=re.sub(r'lossy_quality=[\d.]+','lossy_quality='+('0.7' if '_r.jpg' in f else '0.9' if 'ciel_' in f or 'refl_' in f else '0.94'),t)
    if t!=s:open(f,'w').write(t);print(os.path.basename(f))
