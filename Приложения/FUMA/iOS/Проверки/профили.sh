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
unset FUMA_SHEETS
export FUMA_CANVAS_DIR="$tmp/картины"
mkdir "$FUMA_CANVAS_DIR"
if bash собрать.sh "$tmp/missing.app" test; then exit 1; fi
[[ ! -e "$tmp/missing.app" ]]
for name in Холст Лиса Маяк; do
    printf '%s' 'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=' | base64 -D > "$FUMA_CANVAS_DIR/$name.png"
done
export FUMA_SHEETS="$tmp/листы"
mkdir "$FUMA_SHEETS"
bash ../Симуляторы/ARM64/собрать-листы.sh "$FUMA_SHEETS"
check release fum.app.sheet.simulator FUMA
check test fum.app.sheet.simulator.test "FUMA Test"
for profile in release test; do
    cmp "$FUMA_SHEETS/комплект.sha256" "$tmp/$profile.app/комплект.sha256"
done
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
