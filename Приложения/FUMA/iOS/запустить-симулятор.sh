#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
[[ $# == 2 && ($1 == release || $1 == test) ]] || exit 64
source ./профиль.sh.inc "$1"
id=$2
[[ $id =~ ^[a-fA-F0-9]{8}(-[a-fA-F0-9]{4}){3}-[a-fA-F0-9]{12}$ ]] || exit 64
xcrun simctl bootstatus "$id" -b
app="$HOME/Library/Application Support/FUMA/Builds/iOS/$1.app"
if [[ -d "$app" ]]; then
    bundle+=.sheets
    bash обновить-пакет.sh "$id" "$app" "$bundle"
elif ! xcrun simctl get_app_container "$id" "$bundle" app >/dev/null 2>&1; then
    tmp=$(mktemp -d "${TMPDIR:-/tmp}/fum-launch.XXXXXXXX")
    trap 'find "$tmp" -depth -delete' EXIT
    bash собрать.sh "$tmp/FUMA.app" "$1"
    xcrun simctl install "$id" "$tmp/FUMA.app"
fi
open -a "$(xcode-select -p)/../Applications/DeviceHub.app"
xcrun simctl launch "$id" "$bundle"
