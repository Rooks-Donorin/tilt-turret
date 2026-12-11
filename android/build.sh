#!/bin/sh
# Builds tilt-turret.apk. Needs: aapt dalvik-exchange zipalign apksigner android-sdk-platform-23
set -e
cd "$(dirname "$0")"
JAR=/usr/lib/android-sdk/platforms/android-23/android.jar
rm -rf build && mkdir -p build/classes build/assets
cp ../index.html build/assets/
javac --release 8 -classpath $JAR -d build/classes src/com/tiltturret/game/MainActivity.java
dalvik-exchange --dex --output=build/classes.dex build/classes
aapt package -f -M AndroidManifest.xml -S res -A build/assets -I $JAR -F build/unsigned.apk
(cd build && aapt add unsigned.apk classes.dex >/dev/null)
zipalign -f -p 4 build/unsigned.apk build/aligned.apk
KEY=${KEYSTORE:-$HOME/tilt-turret.keystore}
[ -f "$KEY" ] || keytool -genkeypair -keystore "$KEY" -storepass tiltturret -keypass tiltturret -alias key -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=Tilt Turret"
apksigner sign --ks "$KEY" --ks-pass pass:tiltturret --out ../tilt-turret.apk build/aligned.apk
