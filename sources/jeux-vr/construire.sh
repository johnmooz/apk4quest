#!/bin/bash
# Fabrique un APK par jeu. Usage : construire.sh COPIES ICONES SORTIE CLE.jks MOT_DE_PASSE.txt [nom de page…]
# Paquets Ubuntu : aapt dalvik-exchange zipalign apksigner libandroid-23-java, plus un JDK.
set -e
ICI="$(cd "$(dirname "$0")"&&pwd)";COPIES=$(realpath "$1");ICONES=$(realpath "$2");mkdir -p "$3";SORTIE=$(realpath "$3");CLE=$(realpath "$4");MDP=$(realpath "$5");shift 5
JAR=/usr/lib/android-sdk/platforms/android-23/android.jar;T=$(mktemp -d);mkdir "$T/classes"
javac -nowarn -source 8 -target 8 -bootclasspath $JAR -d "$T/classes" "$ICI"/java/fr/jonathan/jeux/*.java 2>&1|grep -v "warning\|Picked up"||true
(cd "$T/classes"&&dalvik-exchange --dex --min-sdk-version=24 --output="$T/classes.dex" . 2>&1|grep -v "Picked up"||true)
un(){ IFS=$'\t' read -r page nom paquet port version apk<<<"$1";local s=${paquet##*.} D=$T/${paquet##*.};mkdir -p "$D/res/mipmap-xxxhdpi" "$D/a";cp "$ICONES/$s.png" "$D/res/mipmap-xxxhdpi/icone.png";ln -s "$COPIES/$s/jeu" "$D/a/jeu"
cat >"$D/AndroidManifest.xml" <<M
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android" package="$paquet" android:versionCode="$version" android:versionName="$version.0">
 <uses-sdk android:minSdkVersion="24" android:targetSdkVersion="25"/>
 <uses-permission android:name="android.permission.INTERNET"/>
 <uses-feature android:name="android.hardware.touchscreen" android:required="false"/>
 <application android:label="$nom" android:icon="@mipmap/icone" android:hardwareAccelerated="true" android:allowBackup="true">
  <meta-data android:name="com.oculus.supportedDevices" android:value="quest2|questpro|quest3|quest3s"/>
  <meta-data android:name="jeu.nom" android:value="\\u200b$nom"/>
  <meta-data android:name="jeu.page" android:value="$page"/>
  <meta-data android:name="jeu.port" android:value="$port"/>
  <activity android:name="fr.jonathan.jeux.Principal" android:exported="true" android:launchMode="singleTask" android:configChanges="orientation|screenSize|keyboard|keyboardHidden|screenLayout|uiMode|smallestScreenSize" android:theme="@android:style/Theme.Material.NoActionBar.Fullscreen">
   <intent-filter><action android:name="android.intent.action.MAIN"/><category android:name="android.intent.category.LAUNCHER"/></intent-filter>
  </activity>
  <service android:name="fr.jonathan.jeux.Serveur" android:exported="false"/>
 </application>
</manifest>
M
aapt package -f -M "$D/AndroidManifest.xml" -S "$D/res" -A "$D/a" -I $JAR -F "$D/brut.apk"
cp "$T/classes.dex" "$D/";(cd "$D"&&aapt add brut.apk classes.dex>/dev/null);zipalign -f 4 "$D/brut.apk" "$D/aligne.apk"
apksigner sign --ks "$CLE" --ks-pass "file:$MDP" --out "$SORTIE/$apk" "$D/aligne.apk" 2>/dev/null;rm -f "$SORTIE/$apk.idsig";rm -rf "$D";echo "$apk"; }
export -f un;export T COPIES ICONES SORTIE CLE MDP JAR
python3 - "$ICI/jeux.json" "$@" <<'P' | xargs -0 -P2 -I{} bash -ec 'un "$1"' _ {}
import json,sys
from xml.sax.saxutils import escape
sys.stdout.write(''.join('\t'.join(map(str,(j['page'],escape(j['nom'],{'"':'&quot;',"'":"\\'"}),j['paquet'],j['port'],j['version'],j['apk'])))+'\0' for j in json.load(open(sys.argv[1])) if len(sys.argv)<3 or j['page'] in sys.argv[2:]))
P
rm -rf "$T"
