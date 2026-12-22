#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d "${TMPDIR:-/tmp}/fum-profiles.XXXXXXXX")
trap 'find "$tmp" -depth -delete' EXIT
reject() {
    local rc=0
    "$@" || rc=$?
    [[ $rc == 64 ]]
}
reject bash запустить-симулятор.sh release
reject bash запустить-симулятор.sh unknown invalid
reject bash собрать.sh "$tmp/invalid.app" unknown
[[ ! -e "$tmp/invalid.app" ]]
check() {
    local app="$tmp/$1.app"
    bash собрать.sh "$app" "$1"
    codesign --verify --strict "$app"
    [[ $(plutil -extract CFBundleIdentifier raw "$app/Info.plist") == "$2" ]]
    [[ $(plutil -extract CFBundleName raw "$app/Info.plist") == "$3" ]]
}
export FUMA_CANVAS_DIR="$tmp/картины"
mkdir "$FUMA_CANVAS_DIR"
check release fum.app.sheet.simulator FUMA
jq -e '. == []' "$tmp/release.app/картины.json" >/dev/null
for name in Холст Лиса; do
    printf '%s' 'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=' | base64 -D > "$FUMA_CANVAS_DIR/$name.png"
done
check test fum.app.sheet.simulator.test "FUMA Test"
jq -e 'map(."картина") == ["Холст","Лиса"] and
    (.[0]."текст"|startswith("Вода качнула")) and
    (.[1]."текст"|startswith("Лиса у тёмного"))' "$tmp/test.app/картины.json" >/dev/null
[[ ! -e "$tmp/test.app/Маяк.png" ]]
for name in Холст Лиса; do cmp "$FUMA_CANVAS_DIR/$name.png" "$tmp/test.app/$name.png"; done
echo 'PASS iOS profiles'
arm=../Симуляторы/ARM64
bash "$arm/выпустить-жест-листа.sh" > "$tmp/gesture.c"
cat >> "$tmp/gesture.c" <<'END'
#include <assert.h>
int main(void) {
    assert(fum_sheet_drag(0,3,-80,1) == 1);
    assert(fum_sheet_drag(2,3,-80,1) == 0);
    assert(fum_sheet_drag(0,3,80,1) == 2);
    assert(fum_sheet_drag(0,3,1,80) == 0);
    assert(fum_sheet_drag(3,3,0,0) == -1);
    assert(fum_sheet_drag(0,3,-80,1) == 1);
}
END
clang -Werror -I "$arm" "$tmp/gesture.c" -o "$tmp/gesture"
"$tmp/gesture"
echo 'PASS FUMA gestures'
