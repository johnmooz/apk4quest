#!/bin/bash
# Fabrique Jeux_VR_Quest.apk et les icônes de raccourci. Usage : construire.sh CONTENU ICONES DEPOT CLE.jks MOT_DE_PASSE.txt VERSION
# Paquets Ubuntu : aapt dalvik-exchange zipalign apksigner libandroid-23-java, plus un JDK. Le dossier de travail reste dans /tmp.
set -e
ICI="$(cd "$(dirname "$0")"&&pwd)";CONTENU=$(realpath "$1");ICONES=$(realpath "$2");DEPOT=$(realpath "$3");CLE=$(realpath "$4");MDP=$(realpath "$5");V=$6
JAR=/usr/lib/android-sdk/platforms/android-23/android.jar;T=$(mktemp -d);R=$DEPOT/raccourcis;mkdir -p "$R"
compiler(){ mkdir -p "$T/$2/c";javac -nowarn -source 8 -target 8 -bootclasspath $JAR -d "$T/$2/c" $(find "$1" -name '*.java') 2>&1|grep -v "warning\|Picked up\|^Note"||true;(cd "$T/$2/c"&&dalvik-exchange --dex --min-sdk-version=24 --output="$T/$2/classes.dex" . 2>&1|grep -v "Picked up"||true);[ -s "$T/$2/classes.dex" ]; }
finir(){ (cd "$1"&&aapt add brut.apk classes.dex>/dev/null);zipalign -f 4 "$1/brut.apk" "$1/aligne.apk";apksigner sign --ks "$CLE" --ks-pass "file:$MDP" --v4-signing-enabled false --out "$2" "$1/aligne.apk" 2>/dev/null; }
compiler "$ICI/raccourci" r;compiler "$ICI/java" p
un(){ IFS=$'\t' read -r nom page paquet version apk<<<"$1";local s=${paquet##*.} D=$T/i-${paquet##*.};mkdir -p "$D/res/mipmap-xxxhdpi";cp "$ICONES/$s.png" "$D/res/mipmap-xxxhdpi/icone.png"
cat >"$D/AndroidManifest.xml" <<M
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android" package="$paquet" android:versionCode="$version" android:versionName="$version.0">
 <uses-sdk android:minSdkVersion="24" android:targetSdkVersion="25"/>
 <uses-feature android:name="android.hardware.touchscreen" android:required="false"/>
 <application android:label="$nom" android:icon="@mipmap/icone" android:allowBackup="false">
  <meta-data android:name="com.oculus.supportedDevices" android:value="quest2|questpro|quest3|quest3s"/>
  <meta-data android:name="jeu.page" android:value="$page"/>
  <activity android:name="fr.jonathan.raccourci.Icone" android:exported="true" android:theme="@android:style/Theme.Material.Dialog.NoActionBar">
   <intent-filter><action android:name="android.intent.action.MAIN"/><category android:name="android.intent.category.LAUNCHER"/></intent-filter>
  </activity>
 </application>
</manifest>
M
aapt package -f -M "$D/AndroidManifest.xml" -S "$D/res" -I $JAR -F "$D/brut.apk";cp "$T/r/classes.dex" "$D/";finir "$D" "$R/$apk";cp "$R/$apk" "$T/icones/$s.apk"; }
mkdir "$T/icones";export -f un finir;export T ICONES R CLE MDP JAR
python3 - "$ICI/jeux.json" <<'P' | xargs -0 -P2 -I{} bash -ec 'un "$1"' _ {}
import json,sys
from xml.sax.saxutils import escape
sys.stdout.write(''.join('\t'.join(map(str,(escape(j['nom'],{'"':'&quot;',"'":"\\'"}),j['page'],j['paquet'],j['version'],j['apk'])))+'\0' for j in json.load(open(sys.argv[1]))))
P
D=$T/p;mkdir -p "$D/res/mipmap-xxxhdpi" "$D/a";cp "$ICI/icone.png" "$D/res/mipmap-xxxhdpi/";cp -r "$CONTENU/jeu" "$D/a/jeu";cp -r "$T/icones" "$D/a/icones"
cat >"$D/AndroidManifest.xml" <<M
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android" package="fr.jonathan.jeuxvr" android:versionCode="$V" android:versionName="$V.0">
 <uses-sdk android:minSdkVersion="24" android:targetSdkVersion="25"/>
 <uses-permission android:name="android.permission.INTERNET"/>
 <uses-permission android:name="android.permission.REQUEST_INSTALL_PACKAGES"/>
 <uses-feature android:name="android.hardware.touchscreen" android:required="false"/>
 <application android:label="Jeux VR" android:icon="@mipmap/icone" android:hardwareAccelerated="true" android:allowBackup="true">
  <meta-data android:name="com.oculus.supportedDevices" android:value="quest2|questpro|quest3|quest3s"/>
  <activity android:name=".Principal" android:exported="true" android:launchMode="singleTask" android:configChanges="orientation|screenSize|keyboard|keyboardHidden|screenLayout|uiMode|smallestScreenSize" android:theme="@android:style/Theme.Material.NoActionBar.Fullscreen">
   <intent-filter><action android:name="android.intent.action.MAIN"/><category android:name="android.intent.category.LAUNCHER"/></intent-filter>
  </activity>
  <service android:name=".Serveur" android:exported="false"/>
 </application>
</manifest>
M
aapt package -f -M "$D/AndroidManifest.xml" -S "$D/res" -A "$D/a" -I $JAR -F "$D/brut.apk";finir "$D" "$DEPOT/Jeux_VR_Quest.apk";ls -la "$DEPOT/Jeux_VR_Quest.apk"
