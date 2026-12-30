#!/bin/bash
# Version téléphone et tablette Android : export simple, sans casque
set -e
O=/home/claude/outils;W=/tmp/apka;K=/home/claude/kermesse-vr.keystore
cd /home/claude/kermesse;rm -rf $W;mkdir -p $W
godot --headless --export-release Android $W/brut.apk >$W/exp.log 2>&1
java -jar $O/apktool.jar d -s -f -o $W/d $W/brut.apk >/dev/null 2>&1
python3 - <<'P'
import re
p='/tmp/apka/d/AndroidManifest.xml';s=open(p).read()
s=s.replace('android:authorities="fr.jonathan.kermesse.fileprovider" android:exported="false" android:name="androidx.startup','android:authorities="fr.jonathan.kermesse.androidx-startup" android:exported="false" android:name="androidx.startup')
open(p,'w').write(s)
import glob
for f in glob.glob('/tmp/apka/d/res/values*/mipmaps.xml'):
    t=open(f).read().replace('name="themed_icon">false','name="themed_icon">@mipmap/icon_monochrome');open(f,'w').write(t)
y='/tmp/apka/d/apktool.yml';t=open(y).read();t=re.sub(r'\n- assets/[^\n]*\.ctex(?=\n)','',t);open(y,'w').write(t) # doNotCompress : les textures se compressent bien
P
java -jar $O/apktool.jar b -o $W/n.apk $W/d >$W/b.log 2>&1 || { tail -20 $W/b.log;exit 1; }
zipalign -f -p 4 $W/n.apk $W/a.apk
apksigner sign --ks $K --ks-pass file:$K.txt --ks-key-alias kermesse --v2-signing-enabled true --out $W/Kermesse_Android.apk $W/a.apk 2>/dev/null
apksigner verify -v --min-sdk-version 24 $W/Kermesse_Android.apk 2>/dev/null | head -5
ls -la $W/*.apk
