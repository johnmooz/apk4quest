#!/bin/bash
# Exporte le jeu puis ajoute ce qu'il faut pour le Quest (chargeur OpenXR + manifeste VR)
set -e
O=/home/claude/outils;W=/tmp/apk;K=/home/claude/kermesse-vr.keystore
cd /home/claude/kermesse;rm -rf $W;mkdir -p $W
godot --headless --export-release Quest $W/brut.apk >$W/exp.log 2>&1
java -jar $O/apktool.jar d -s -f -o $W/d $W/brut.apk >/dev/null 2>&1
cp $O/so/libopenxr_loader.so $W/d/lib/arm64-v8a/
python3 - <<'P'
import re
p='/tmp/apk/d/AndroidManifest.xml';s=open(p).read()
add='''    <uses-feature android:name="android.hardware.vr.headtracking" android:required="true" android:version="1"/>
    <uses-permission android:name="org.khronos.openxr.permission.OPENXR"/>
    <uses-permission android:name="org.khronos.openxr.permission.OPENXR_SYSTEM"/>
    <queries>
        <provider android:authorities="org.khronos.openxr.runtime_broker;org.khronos.openxr.system_runtime_broker"/>
        <intent><action android:name="org.khronos.openxr.OpenXRRuntimeService"/></intent>
        <intent><action android:name="org.khronos.openxr.OpenXRApiLayerService"/></intent>
    </queries>
'''
s=s.replace('    <application',add+'    <application',1)
s=re.sub(r'(<application[^>]*>)',r'\1\n        <meta-data android:name="com.oculus.supportedDevices" android:value="quest2|questpro|quest3|quest3s"/>',s,1)
cat='<category android:name="com.oculus.intent.category.VR"/>\n                <category android:name="org.khronos.openxr.intent.category.IMMERSIVE_HMD"/>\n                '
i=s.index('android.intent.category.LAUNCHER');k=s.rindex('<category',0,i);s=s[:k]+cat+s[k:]
s=s.replace('android:authorities="fr.jonathan.kermessevr.fileprovider" android:exported="false" android:name="androidx.startup','android:authorities="fr.jonathan.kermessevr.androidx-startup" android:exported="false" android:name="androidx.startup')
s=s.replace('android:supportsPictureInPicture="true" ','').replace('android:resizeableActivity="true"','android:resizeableActivity="false"')
open(p,'w').write(s)
import glob
for f in glob.glob('/tmp/apk/d/res/values*/mipmaps.xml'):
    t=open(f).read().replace('name="themed_icon">false','name="themed_icon">@mipmap/icon_monochrome');open(f,'w').write(t)
y='/tmp/apk/d/apktool.yml';t=open(y).read().replace('minSdkVersion: 24','minSdkVersion: 29').replace('targetSdkVersion: 36','targetSdkVersion: 34');t=re.sub(r'\n- assets/[^\n]*\.ctex(?=\n)','',t);open(y,'w').write(t) # doNotCompress : les textures se compressent bien
P
java -jar $O/apktool.jar b -o $W/n.apk $W/d >$W/b.log 2>&1 || { tail -20 $W/b.log;exit 1; }
zipalign -f -p 4 $W/n.apk $W/a.apk
apksigner sign --ks $K --ks-pass file:$K.txt --ks-key-alias kermesse --v2-signing-enabled true --out $W/Kermesse_VR_Quest.apk $W/a.apk 2>/dev/null
apksigner verify -v --min-sdk-version 29 $W/Kermesse_VR_Quest.apk 2>/dev/null | head -5
ls -la $W/*.apk
