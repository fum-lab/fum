#!/bin/bash
# Изолируем установленные приложения и проверяем отказ до обращения к устройству.
set -euo pipefail
cd "$(dirname "$0")/.."
work=$(mktemp -d)
trap 'find "$work" -depth -delete' EXIT
export HOME="$work" FUMA_AVD=fuma_android_test
export ANDROID_SDK_ROOT="$work/sdk"
mkdir "$work/bin"
export PATH="$work/bin:$PATH"
printf '#!/bin/bash\nexit 99\n' > "$work/bin/xcrun"
chmod +x "$work/bin/xcrun"
reject() {
    local rc=0
    bash "$@" >"$work/log" 2>&1 || rc=$?
    if [[ $rc != 66 ]] || ! grep -Fq 'собрать-платформы.sh' "$work/log"; then
        echo "Нет отказа при пропуске сборки $1 ($rc)" >&2
        exit 1
    fi
}
for profile in release test; do
    reject iOS/запустить-симулятор.sh "$profile" 00000000-0000-0000-0000-000000000000
done
reject macOS/script/запустить-android.sh
reject собрать-платформы.sh --проверить-ввод-uikit
source ./мобильный-пакет.sh.inc
base="$HOME/Library/Application Support/FUMA/Builds"
# Копия без каталога проверок исключает рекурсию и реальную установку.
cp собрать-платформы.sh мобильный-пакет.sh.inc "$work/"
reject_build() {
    local rc=0
    bash "$work/собрать-платформы.sh" macOS >"$work/build.log" 2>&1 || rc=$?
    if [[ $rc != 66 ]] || ! grep -Fq "$1" "$work/build.log"; then
        echo "Не отклонён путь сборки $1 ($rc)" >&2
        exit 1
    fi
}
mkdir -p "${base%/*}" "$work/other"
ln -s "$work/other" "$base"
reject_build Builds
unlink "$base"
mkdir -p "$base/Android"
reject_build Android
rmdir "$base/Android"
echo old > "$base/iOS"
reject_build iOS
unlink "$base/iOS"
mkdir -p "$base/run/Android" "$base/run/iOS/"{test,release}.app
for platform in Android iOS; do
    dir="$base/run/$platform"
    ln -s "$dir" "$base/$platform"
    echo kit > "$dir/комплект.sha256"
    if [[ $platform == Android ]]; then
        echo new > "$dir/FUMA.apk"
    else
        for file in "$dir"/{release,test}.app/{FUMA,Info.plist,комплект.sha256}; do echo new > "$file"; done
    fi
    mobile_manifest "$dir" "$platform" > "$dir/запуск.sha256"
    [[ $(mobile_build "$platform") == "$(cd "$dir" && pwd -P)" ]] || exit 1
done
echo old > "$base/Android/FUMA.apk"
reject macOS/script/запустить-android.sh
echo old > "$base/iOS/test.app/FUMA"
reject собрать-платформы.sh --проверить-ввод-uikit
reject iOS/запустить-симулятор.sh test 00000000-0000-0000-0000-000000000000
echo 'PASS mobile launch'
