#!/bin/bash
# Повторная компоновка с одним комплектом. Установка в симуляторы не нужна.
set -euo pipefail
cd "$(dirname "$0")/.."
work=$(mktemp -d)
trap 'find "$work" -depth -delete' EXIT
if [[ -z ${FUMA_SHEETS:-} ]]; then
    export FUMA_SHEETS="$work/common"
    mkdir "$FUMA_SHEETS"
    bash Симуляторы/ARM64/собрать-листы.sh "$FUMA_SHEETS"
fi
for sdk in iphonesimulator xrsimulator; do
    for profile in test release; do
        prefix="$work/$sdk-$profile"
        for n in 1 2; do
            app="$prefix-$n.app"
            bash iOS/собрать.sh "$app" "$profile" "$sdk"
            codesign --verify --strict "$app"
            xcrun dwarfdump --uuid "$app/FUMA" | grep -Eq '^UUID: [A-Fa-f0-9-]{36} '
        done
        for file in FUMA Info.plist комплект.sha256; do
            cmp "$prefix-1.app/$file" "$prefix-2.app/$file"
        done
        echo "PASS повтор $sdk $profile"
    done
done
