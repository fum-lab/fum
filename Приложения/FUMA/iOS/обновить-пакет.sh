#!/bin/bash
set -euo pipefail
id=$1
app=$(cd "$2" && pwd -P)
bundle=$3
case "$bundle" in
    fum.app.sheet.simulator.sheets|fum.app.sheet.simulator.test.sheets) ;;
    fum.app.sheet.simulator.vision.sheets|fum.app.sheet.simulator.test.vision.sheets)
        [[ $(plutil -extract UIDeviceFamily json -o - "$app/Info.plist") == '[7]' ]] ;;
    *) exit 64 ;;
esac
codesign --verify --strict "$app"
[[ $(plutil -extract CFBundleIdentifier raw "$app/Info.plist") == "$bundle" ]]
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
