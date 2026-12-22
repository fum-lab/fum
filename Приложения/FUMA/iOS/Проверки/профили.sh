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
check release fum.app.sheet.simulator FUMA
check test fum.app.sheet.simulator.test "FUMA Test"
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
