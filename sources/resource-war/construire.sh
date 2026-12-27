#!/bin/bash
# Fabrique ResourceWar_Quest.apk. Usage : construire.sh DOSSIER_DU_JEU_ALLÉGÉ CLE.jks MOT_DE_PASSE.txt SORTIE.apk VERSION CODE
# DOSSIER : sortie de preparer.py. Paquets Ubuntu : aapt dalvik-exchange zipalign apksigner libandroid-23-java, plus un JDK.
set -e
ICI="$(cd "$(dirname "$0")"&&pwd)";JEU=$(realpath "$1");CLE=$(realpath "$2");MDP=$(realpath "$3");SORTIE=$(realpath -m "$4");V=$5;CODE=$6
JAR=/usr/lib/android-sdk/platforms/android-23/android.jar;T=$(mktemp -d);trap 'rm -rf "$T"' EXIT
mkdir -p "$T/bouchons" "$T/classes" "$T/res/mipmap-xxxhdpi" "$T/a"
javac -nowarn -source 8 -target 8 -bootclasspath $JAR -d "$T/bouchons" "$ICI"/bouchons/android/webkit/*.java 2>/dev/null
javac -nowarn -source 8 -target 8 -bootclasspath "$JAR:$T/bouchons" -d "$T/classes" "$ICI"/java/fr/jonathan/resourcewar/*.java 2>&1|grep -v "warning\|Picked up"||true
(cd "$T/classes"&&dalvik-exchange --dex --min-sdk-version=24 --output="$T/classes.dex" . 2>&1|grep -v "Picked up"||true)
[ -s "$T/classes.dex" ]
python3 "$ICI/icone.py" "$ICI/icone.png" "$T/res/mipmap-xxxhdpi/icone.png"
ln -s "$JEU" "$T/a/jeu"
cat >"$T/AndroidManifest.xml" <<M
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android" package="fr.jonathan.resourcewar" android:versionCode="$CODE" android:versionName="$V" android:installLocation="auto">
 <uses-sdk android:minSdkVersion="26" android:targetSdkVersion="32"/>
 <uses-permission android:name="android.permission.INTERNET"/>
 <uses-permission android:name="android.permission.ACCESS_NETWORK_STATE"/>
 <uses-feature android:name="android.hardware.touchscreen" android:required="false"/>
 <application android:label="Resource War" android:icon="@mipmap/icone" android:hardwareAccelerated="true" android:largeHeap="true" android:allowBackup="true" android:usesCleartextTraffic="true">
  <meta-data android:name="com.oculus.supportedDevices" android:value="quest2|questpro|quest3|quest3s"/>
  <activity android:name=".Principal" android:exported="true" android:launchMode="singleTask" android:screenOrientation="landscape" android:configChanges="orientation|screenSize|smallestScreenSize|screenLayout|keyboard|keyboardHidden|navigation|uiMode|fontScale|locale|layoutDirection|touchscreen" android:theme="@android:style/Theme.Material.NoActionBar.Fullscreen">
   <layout android:maxWidth="1280dp" android:maxHeight="800dp"/>
   <intent-filter><action android:name="android.intent.action.MAIN"/><category android:name="android.intent.category.LAUNCHER"/></intent-filter>
  </activity>
 </application>
</manifest>
M
aapt package -f -M "$T/AndroidManifest.xml" -S "$T/res" -A "$T/a" -I $JAR -0 webp -0 avif -0 ogg -0 woff2 -F "$T/brut.apk"
cd "$T";unzip -qo brut.apk AndroidManifest.xml -d m;python3 "$ICI/manifeste.py" m/AndroidManifest.xml
aapt remove brut.apk AndroidManifest.xml>/dev/null;cp m/AndroidManifest.xml .;aapt add brut.apk AndroidManifest.xml classes.dex>/dev/null
zipalign -f 4 brut.apk aligne.apk
apksigner sign --ks "$CLE" --ks-pass "file:$MDP" --out "$SORTIE" aligne.apk 2>&1|grep -v "Picked up"||true
rm -f "$SORTIE.idsig";apksigner verify --min-sdk-version 26 "$SORTIE" 2>&1|grep -v "Picked up"||true;ls -l "$SORTIE"
