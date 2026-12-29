#!/usr/bin/env bash
# APK sin firmar: apktool (lo de siempre) + el código Java de java/ con el reproductor Media3 en un segundo dex.
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p build/lib build/cls
[ -f build/apktool.jar ] || curl -fsSL -o build/apktool.jar https://github.com/iBotPeaches/Apktool/releases/download/v2.10.0/apktool_2.10.0.jar
G=https://dl.google.com/dl/android/maven2 C=https://repo1.maven.org/maven2 V=1.5.1
aar(){ [ -f "build/lib/$2.jar" ] || { curl -fsSL -o build/x.aar "$G/$1/$2/$3/$2-$3.aar"; unzip -qo build/x.aar classes.jar -d build/x; mv build/x/classes.jar "build/lib/$2.jar"; unzip -p build/x.aar proguard.txt > "build/lib/$2.pro" 2>/dev/null || true; }; }
jar(){ [ -f "build/lib/$3.jar" ] || curl -fsSL -o "build/lib/$3.jar" "$1/$2/$3/$4/$3-$4.jar"; }
for m in common container database datasource decoder exoplayer exoplayer-hls extractor; do aar androidx/media3 media3-$m $V; done
jar $G androidx/annotation annotation-jvm 1.8.1
jar $G androidx/collection collection 1.2.0
jar $C com/google/guava guava 33.3.1-android
jar $C com/google/guava failureaccess 1.0.2
SDK=${ANDROID_HOME:-$ANDROID_SDK_ROOT}
AJ=$(ls -d "$SDK"/platforms/android-3[4-9]/android.jar | sort -V | tail -1); BT=$(ls -d "$SDK"/build-tools/* | sort -V | tail -1)
echo "Con $AJ y $BT"
CP=$(ls build/lib/*.jar | paste -sd:)
rm -rf build/cls/*; javac -nowarn -source 8 -target 8 -bootclasspath "$AJ:$BT/core-lambda-stubs.jar" -cp "$CP" -d build/cls $(find java -name '*.java') 2>&1 | grep -v "^warning\|^Note" || [ "${PIPESTATUS[0]}" = 0 ]
(cd build/cls && zip -qr ../app.jar .)
cat > build/reglas.pro <<'P'
-keep class com.alex.misturnos.media.** { *; }
-keepattributes *Annotation*
-dontobfuscate
-dontwarn **
-ignorewarnings
P
rm -rf build/dex; mkdir build/dex
java -cp "$BT/lib/d8.jar" com.android.tools.r8.R8 --release --min-api 24 --lib "$AJ" --pg-conf build/reglas.pro $(for p in build/lib/*.pro; do [ -s "$p" ] && echo --pg-conf "$p"; done) --output build/dex build/app.jar build/lib/*.jar 2>&1 | grep -iv "warning\|missing class" | tail -20 || true
[ -f build/dex/classes.dex ]
python3 mkweb.py
java -jar build/apktool.jar b app -o unsigned.apk
cp build/dex/classes.dex build/classes2.dex; (cd build && zip -q ../unsigned.apk classes2.dex)
ls -la build/classes2.dex unsigned.apk
