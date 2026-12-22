#!/bin/bash
# Отдельный пакет. Обе части приложения взяты из проверяемого APK без пересборки.
set -euo pipefail
serial=${1:?Укажите Android Emulator}
apk=${2:-"$HOME/Library/Application Support/FUMA/Builds/Android/FUMA.apk"}
[[ $serial =~ ^emulator-[0-9]+$ && $apk == /* && -s $apk ]]
src=$(cd "$(dirname "$0")" && pwd -P)
sdk=${ANDROID_SDK_ROOT:-"$HOME/Library/Android/sdk"}
export JAVA_HOME=${JAVA_HOME:-"/Applications/Android Studio.app/Contents/jbr/Contents/Home"}
export PATH="$JAVA_HOME/bin:$sdk/build-tools/36.0.0:$PATH"
platform="$sdk/platforms/android-37.0/android.jar"
device() { "$sdk/platform-tools/adb" -s "$serial" "$@"; }
package=org.fum.fumos.sheets.gesturetest
work=$(mktemp -d)
installed=0
cleanup() {
    if [[ $installed == 1 ]]; then device uninstall "$package"; fi
    find "$work" -depth -delete
}
trap cleanup EXIT
cd "$work"
apksigner verify "$apk"
mkdir classes dex
javac --release 11 -classpath "$platform" -d classes "$src/SwipeTest.java"
d8 --min-api 36 --lib "$platform" --output dex classes/org/fum/fuma/SwipeTest.class
mv dex/classes.dex classes2.dex
unzip -q "$apk" classes.dex lib/arm64-v8a/libsheets.so
sed -e "s/org\.fum\.fumos\.sheets/$package/" -e "s|</manifest>|<instrumentation android:name=\"org.fum.fuma.SwipeTest\" android:targetPackage=\"$package\"/></manifest>|" "$src/AndroidManifest.xml" > AndroidManifest.xml
aapt2 link -I "$platform" --manifest AndroidManifest.xml --min-sdk-version 36 --target-sdk-version 37 -o test.apk
zip -q -0 test.apk classes.dex classes2.dex lib/arm64-v8a/libsheets.so
zipalign -P 16 4 test.apk aligned.apk
apksigner sign --ks "$HOME/.android/fuma-sheets-debug.p12" --ks-pass pass:android --out signed.apk aligned.apk
[[ $(device shell getprop ro.kernel.qemu) == 1 ]]
packages=$(device shell pm list packages "$package")
[[ -z $packages ]]
device install --no-incremental -R signed.apk
installed=1
device shell am instrument -w "$package/org.fum.fuma.SwipeTest" | tee result
grep -qx 'INSTRUMENTATION_RESULT: swipe=PASS' result
grep -qx 'INSTRUMENTATION_RESULT: systemKeys=PASS' result
grep -qx 'INSTRUMENTATION_CODE: -1' result
