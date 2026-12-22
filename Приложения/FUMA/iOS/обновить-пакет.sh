#!/bin/bash
set -euo pipefail
[[ $# == 3 ]] || exit 64
id=$1
app=$(cd "$2" && pwd -P)
bundle=$3
case "$bundle" in
    fum.app.sheet.simulator.sheets|fum.app.sheet.simulator.test.sheets) vision=false ;;
    fum.app.sheet.simulator.vision.sheets|fum.app.sheet.simulator.test.vision.sheets) vision=true ;;
    *) exit 64 ;;
esac
codesign --verify --strict "$app"
plutil -convert json -o - "$app/Info.plist" |
    jq -e --arg bundle "$bundle" --argjson vision "$vision" '
        .CFBundleIdentifier == $bundle and
        (if $vision then .UIDeviceFamily == [7]
         elif has("UIDeviceFamily") then
            (.UIDeviceFamily | type == "array" and length > 0 and all(. == 1 or . == 2))
         else true end)' >/dev/null || {
    echo "Профиль пакета не соответствует $bundle" >&2
    exit 66
}
matches() {
    local installed
    installed=$(xcrun simctl get_app_container "$id" "$bundle" app) || return 1
    cmp -s "$installed/FUMA" "$app/FUMA" &&
        cmp -s "$installed/комплект.sha256" "$app/комплект.sha256" &&
        cmp -s "$installed/Info.plist" "$app/Info.plist"
}
if ! matches 2>/dev/null; then
    xcrun simctl install "$id" "$app"
    matches || { echo "После установки $bundle отличается от сборки" >&2; exit 1; }
    echo "Обновлён $bundle"
else
    echo "Сверен $bundle"
fi
