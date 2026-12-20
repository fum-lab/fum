#!/bin/bash
set -euo pipefail
checks=$(cd -P "$(dirname "$0")" && pwd)
source "$checks/отказ-установки.sh"
bash "$checks/отказ-установки.sh"
app=${1:?путь к локальной FUMA.app}
rev=${2:?точная ревизия}
packer=$(cd -P "$(dirname "$0")/../script" && pwd)/собрать-архив-редактора.sh
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
archive="$work/Проверка FUMA.zip"
deny() {
    local code=0
    bash "$packer" "$1" "$2" "$archive" > "$work/out" 2> "$work/err" || code=$?
    require_install_rejection "$code" "$work/out" "$archive" || exit 1
}
wrong=0000000000000000000000000000000000000000
deny "$app" "$wrong"
grep -q 'Ревизия не совпадает' "$work/err"
if lipo -verify_arch arm64 "$app/Contents/MacOS/fum-text-window"; then
    mkdir "$work/состав"
    incomplete="$work/состав/FUMA.app"
    ditto "$app" "$incomplete"
    helper="$incomplete/Contents/MacOS/fum-replay-input"
    mv "$helper" "$work/исходный-повтор"
    codesign --force --sign - "$incomplete"
    codesign --verify --deep --strict "$incomplete"
    deny "$incomplete" "$rev"
    grep -q 'fum-replay-input' "$work/err"
    minimum=$(plutil -extract LSMinimumSystemVersion raw "$incomplete/Contents/Info.plist")
    printf 'int main(void) { return 0; }\n' |
        xcrun clang -arch x86_64 -mmacosx-version-min="$minimum" -x c - -o "$helper"
    codesign --force --sign - "$helper"
    codesign --force --sign - "$incomplete"
    codesign --verify --deep --strict "$incomplete"
    deny "$incomplete" "$rev"
    grep -q 'fum-replay-input' "$work/err"
    # Синтетическая фикстура проверяет выбор архитектуры без запуска кода.
    mv "$helper" "$incomplete/Contents/MacOS/fum-text-window"
    codesign --force --sign - "$incomplete"
    bash "$packer" "$incomplete" "$rev" "$work/intel.zip"
    [[ -s $work/intel.zip ]]
    if [[ $(/usr/sbin/sysctl -n hw.optional.arm64 2>/dev/null || true) == 1 ]]; then
        intel_digest=$(shasum -a 256 < "$work/intel.zip" | cut -d' ' -f1)
        bash "$packer" --проверить-архив "$work/intel.zip" "$rev" "$intel_digest" >/dev/null
        code=0
        bash "$packer" --установить-архив "$work/intel.zip" "$rev" "$intel_digest" "$work/Intel" \
            > "$work/out" 2> "$work/err" || code=$?
        require_install_rejection "$code" "$work/out" "$work/Intel" || exit 1
        grep -q 'arm64' "$work/err"
    fi
    # Только вторая архитектура требует другую версию macOS.
    printf 'int main(void) { return 0; }\n' |
        xcrun clang -arch x86_64 -mmacosx-version-min=13.0 -x c - -o "$work/intel13"
    mv "$work/исходный-повтор" "$helper"
    lipo -thin arm64 "$app/Contents/MacOS/fum-text-window" -output "$work/arm" 2>/dev/null ||
        cp "$app/Contents/MacOS/fum-text-window" "$work/arm"
    lipo -create "$work/arm" "$work/intel13" -output "$incomplete/Contents/MacOS/fum-text-window"
    codesign --force --sign - "$incomplete"
    deny "$incomplete" "$rev"
    grep -q 'Минимальная версия macOS' "$work/err"
fi
mkdir "$work/минимум"
older="$work/минимум/FUMA.app"
ditto "$app" "$older"
wrong_minimum=13.0
if [[ $(plutil -extract LSMinimumSystemVersion raw "$older/Contents/Info.plist") == 13.0 ]]; then
    wrong_minimum=12.0
fi
plutil -replace LSMinimumSystemVersion -string "$wrong_minimum" "$older/Contents/Info.plist"
codesign --force --sign - "$older"
deny "$older" "$rev"
grep -q 'Минимальная версия macOS' "$work/err"
ditto "$app" "$work/FUMA.app"
printf 'x' >> "$work/FUMA.app/Contents/MacOS/fum-text-window"
deny "$work/FUMA.app" "$rev"
grep -q 'Подпись пакета повреждена' "$work/err"
ln -s "$app" "$work/FUMA.app/link"
deny "$work/FUMA.app" "$rev"
grep -q 'ссылки' "$work/err"
bash "$packer" "$app" "$rev" "$archive"
mkdir "$work/получатель"
ditto -x -k "$archive" "$work/получатель"
copy="$work/получатель/FUMA.app"
codesign --verify --deep --strict "$copy"
diff -qr "$app" "$copy"
[[ -x $copy/Contents/MacOS/fum-text-window ]]
minimum=$(plutil -extract LSMinimumSystemVersion raw "$copy/Contents/Info.plist")
for binary in "$copy"/Contents/MacOS/*; do
    actual=$(otool -l "$binary" | awk '$1 == "minos" {print $2}' | sort -u)
    [[ $actual == "$minimum" ]] || { echo "${binary##*/}: $actual != $minimum" >&2; exit 1; }
done
code=0
bash "$packer" "$app" "$rev" "$archive" > "$work/out" 2> "$work/err" || code=$?
require_install_rejection "$code" "$work/out" || exit 1
unzip -tq "$archive"

digest=$(shasum -a 256 < "$archive" | cut -d' ' -f1)
receive() {
    DEVELOPER_DIR="$work/нет-Xcode" PATH=/usr/bin:/bin:/usr/sbin:/sbin /bin/bash "$packer" --проверить-архив "$1" "$2" "$digest" > "$work/out" 2> "$work/err"
}
receive "$archive" "$rev" || { cat "$work/err" >&2; exit 1; }
[[ $(cat "$work/out") == "$rev" ]]
code=0
receive "$archive" "$wrong" || code=$?
require_install_rejection "$code" "$work/out" || exit 1
grep -q 'Ревизия не совпадает' "$work/err"
cp "$archive" "$work/изменён.zip"
printf x >> "$work/изменён.zip"
code=0
receive "$work/изменён.zip" "$rev" || code=$?
require_install_rejection "$code" "$work/out" || exit 1
grep -q 'SHA-256' "$work/err"
ln -s "$archive" "$work/ссылка.zip"
code=0
receive "$work/ссылка.zip" "$rev" || code=$?
require_install_rejection "$code" "$work/out" || exit 1

destination="$work/Новая версия"
install_copy() {
    DEVELOPER_DIR="$work/нет-Xcode" PATH=/usr/bin:/bin:/usr/sbin:/sbin /bin/bash "$packer" --установить-архив "$1" "$2" "$digest" "$destination" > "$work/out" 2> "$work/err"
}
# Подменяем только показание версии системы в тестовой копии установщика.
(
    original=$packer
    packer="$work/system.sh"
    for version in 13.10.1 unknown "$minimum"; do
        sed "s@/usr/bin/sw_vers -productVersion@printf $version@" "$original" > "$packer"
        destination="$work/macOS-$version"
        code=0
        install_copy "$archive" "$rev" || code=$?
        if [[ $version == "$minimum" ]]; then
            [[ $code == 0 && -d $destination/FUMA.app ]] || exit 1
        else
            require_install_rejection "$code" "$work/out" "$destination" || exit 1
            grep -Fq "Требуется macOS $minimum" "$work/err" || exit 1
        fi
    done
)
for bad in "$work/изменён.zip" "$work/ссылка.zip"; do
    code=0
    install_copy "$bad" "$rev" || code=$?
    require_install_rejection "$code" "$work/out" "$destination" || exit 1
done
code=0
install_copy "$archive" "$wrong" || code=$?
require_install_rejection "$code" "$work/out" "$destination" || exit 1
install_copy "$archive" "$rev" || { cat "$work/err" >&2; exit 1; }
[[ $(cat "$work/out") == "$destination/FUMA.app" ]]
codesign --verify --deep --strict "$destination/FUMA.app"
diff -qr "$app" "$destination/FUMA.app"
echo сохранить > "$destination/метка"
code=0
install_copy "$archive" "$rev" || code=$?
require_install_rejection "$code" "$work/out" || exit 1
[[ $(cat "$destination/метка") == сохранить ]] || exit 1
diff -qr "$app" "$destination/FUMA.app"
