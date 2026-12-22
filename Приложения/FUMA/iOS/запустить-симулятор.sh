#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
[[ $# == 2 && ($1 == release || $1 == test) ]] || exit 64
source ./профиль.sh.inc "$1"
id=$2
[[ $id =~ ^[a-fA-F0-9]{8}(-[a-fA-F0-9]{4}){3}-[a-fA-F0-9]{12}$ ]] || exit 64
source ../мобильный-пакет.sh.inc
dir=$(mobile_build iOS)
bundle+=.sheets
xcrun simctl bootstatus "$id" -b
bash обновить-пакет.sh "$id" "$dir/$1.app" "$bundle"
open -a "$(xcode-select -p)/../Applications/DeviceHub.app"
xcrun simctl launch "$id" "$bundle"
