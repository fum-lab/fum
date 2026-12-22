#!/bin/bash
set -euo pipefail
out=${1:?Нужен новый APK}
[[ $out == /*.apk && ! -e $out && ! -L $out ]]
src=$(cd "$(dirname "$0")" && pwd -P)
here=$(cd "$src/../../Симуляторы/ARM64" && pwd -P)
sdk=${ANDROID_SDK_ROOT:-"$HOME/Library/Android/sdk"}
ndk=${ANDROID_NDK_HOME:-"$sdk/ndk/30.0.16248370"}
export JAVA_HOME=${JAVA_HOME:-"/Applications/Android Studio.app/Contents/jbr/Contents/Home"}
export PATH="$JAVA_HOME/bin:$PATH"
tools="$sdk/build-tools/36.0.0"
platform="$sdk/platforms/android-37.0/android.jar"
tmp=$(mktemp -d)
trap 'find "$tmp" -depth -delete' EXIT
cd "$tmp"
source "$here/комплект-листов.sh.inc"
assembly=photos.S
printf '.section .rodata\n.global photos\nphotos:\n' > "$assembly"
source "$here/картины.sh.inc"
mkdir -p classes zip/lib/arm64-v8a assets
cp комплект.sha256 assets/
cc=("$ndk/toolchains/llvm/prebuilt/darwin-x86_64/bin/aarch64-linux-android36-clang" -O2 -Werror -fPIC -I "$here" -I .)
"${cc[@]}" -Dfuma_check_graph=check_drag -c drag.c
"${cc[@]}" -shared -Wl,-z,max-page-size=16384,-z,defs graph.c drag.o "$here/кадр-процесса.c" photos.S "$src/кадр.c" -o zip/lib/arm64-v8a/libsheets.so
javac --release 11 -classpath "$platform" -d classes "$src/Sheets.java"
"$tools/d8" --min-api 36 --lib "$platform" --output zip classes/org/fum/fuma/*.class
"$tools/aapt2" link -I "$platform" --manifest "$src/AndroidManifest.xml" --min-sdk-version 36 --target-sdk-version 37 -A assets -o raw.apk
# Дата ZIP совпадает с записями aapt2. Метки файловой системы в APK не нужны.
(
    cd zip
    export TZ=UTC
    files=(classes.dex lib/arm64-v8a/libsheets.so)
    touch -t 198001010000.00 "${files[@]}"
    zip -q -0 -X ../raw.apk "${files[@]}"
)
"$tools/zipalign" -P 16 4 raw.apk aligned.apk
# Локальная подпись только для эмулятора. Ключ остаётся вне репозитория.
key="$HOME/.android/fuma-sheets-debug.p12"
if [[ ! -e $key ]]; then
    (umask 077; mkdir -p "$HOME/.android"
     keytool -genkeypair -keystore "$key" -storetype PKCS12 -storepass android -alias androiddebugkey \
       -keyalg RSA -keysize 2048 -validity 3650 -dname "CN=Android Debug,O=Android,C=US")
fi
"$tools/apksigner" sign --ks "$key" --ks-pass pass:android --out signed.apk aligned.apk
"$tools/apksigner" verify signed.apk
"$tools/zipalign" -c -P 16 4 signed.apk
(set -C; cat signed.apk > "$out")
