#!/usr/bin/env bash
# Builds QasimGoldIntelligence-v1.apk without Gradle.
#
# Requirements: a JDK (17+) and the Android SDK command-line tools
# (build-tools 34 + platform android-34). Point ANDROID_TOOLCHAIN at a
# folder containing jdk/ and android-sdk/, or install them normally and
# set JAVA_HOME / ANDROID_HOME. Default: ../qasim-transfer/toolchain
# (the existing local toolchain on Qasim's build machine).
set -euo pipefail
cd "$(dirname "$0")"

TOOLCHAIN="${ANDROID_TOOLCHAIN:-$PWD/../qasim-transfer/toolchain}"
if [ -d "$TOOLCHAIN/jdk" ]; then export JAVA_HOME="$TOOLCHAIN/jdk"; fi
if [ -d "$TOOLCHAIN/android-sdk" ]; then export ANDROID_HOME="$TOOLCHAIN/android-sdk"; fi
: "${JAVA_HOME:?Set ANDROID_TOOLCHAIN or JAVA_HOME to a JDK 17+}"
: "${ANDROID_HOME:?Set ANDROID_TOOLCHAIN or ANDROID_HOME to the Android SDK}"
export PATH="$JAVA_HOME/bin:$PATH"

BT="$ANDROID_HOME/build-tools/34.0.0"
PLATFORM="$ANDROID_HOME/platforms/android-34/android.jar"
OUT="build"
APK="QasimGoldIntelligence-v1.apk"
rm -rf "$OUT"
mkdir -p "$OUT/classes" "$OUT/dex" "$OUT/assets/icons"

# The APK bundles exactly the same single-file app as the PWA.
cp index.html "$OUT/assets/index.html"
cp icons/icon-192.png "$OUT/assets/icons/icon-192.png"

# 1. Compile resources and link the APK skeleton.
"$BT/aapt2" compile --dir android/app/src/main/res -o "$OUT/res.zip"
"$BT/aapt2" link \
  -I "$PLATFORM" \
  --manifest android/app/src/main/AndroidManifest.xml \
  -A "$OUT/assets" \
  --min-sdk-version 26 \
  --target-sdk-version 34 \
  --version-code 1 \
  --version-name 1.0 \
  -o "$OUT/app-unsigned.apk" \
  "$OUT/res.zip"

# 2. Compile Java and dex it.
find android/app/src/main/java -name '*.java' > "$OUT/sources.txt"
"$JAVA_HOME/bin/javac" -source 8 -target 8 \
  -classpath "$PLATFORM" \
  -d "$OUT/classes" @"$OUT/sources.txt"
"$BT/d8" --lib "$PLATFORM" --min-api 26 \
  --output "$OUT/dex" $(find "$OUT/classes" -name '*.class')

# 3. Add classes.dex, align, and sign with a local debug key
#    (created once; never commit it — see .gitignore).
(cd "$OUT/dex" && zip -q ../app-unsigned.apk classes.dex)
"$BT/zipalign" -f 4 "$OUT/app-unsigned.apk" "$OUT/app-aligned.apk"

if [ ! -f debug.keystore ]; then
  "$JAVA_HOME/bin/keytool" -genkeypair -keystore debug.keystore \
    -storepass android -keypass android -alias androiddebugkey \
    -keyalg RSA -keysize 2048 -validity 10000 \
    -dname "CN=Qasim Gold Intelligence,O=Qasim,C=GB" >/dev/null 2>&1
fi
"$BT/apksigner" sign --ks debug.keystore \
  --ks-pass pass:android --key-pass pass:android \
  --out "$APK" "$OUT/app-aligned.apk"

"$BT/apksigner" verify "$APK"
ls -lh "$APK"
echo "BUILD OK: $PWD/$APK"
