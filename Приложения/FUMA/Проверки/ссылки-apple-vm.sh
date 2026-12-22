#!/bin/bash
set -euo pipefail
script=$(cd "$(dirname "$0")/../macOS/script" && pwd -P)/значки-ярлыков.sh
src="$HOME/Applications/FUMA/Launchers/AppleVM"
work=$(mktemp -d)
trap 'find "$work" -depth -delete' EXIT
dir="$work/Applications/FUMA/Launchers"
desk="$work/Desktop"
mkdir -p "$dir/AppleVM" "$desk"
update() {
    HOME="$work" FUMA_LAUNCHERS_DIR= bash "$script" --desktop-macos
}
for name in FUMA.macOS{,.test}.app; do
    ditto "$src/$name" "$dir/AppleVM/$name"
    ln -s "$dir/$name" "$desk/$name"
done
update
update
for name in FUMA.macOS{,.test}.app; do
    [[ $(readlink "$desk/$name") == "$dir/AppleVM/$name" ]]
    unlink "$desk/$name"
done
update
[[ ! -L "$desk/FUMA.macOS.app" && ! -L "$desk/FUMA.macOS.test.app" ]]
ln -s unrelated "$desk/FUMA.macOS.app"
echo keep > "$desk/FUMA.macOS.test.app"
update
[[ $(readlink "$desk/FUMA.macOS.app") == unrelated && $(cat "$desk/FUMA.macOS.test.app") == keep ]]
unlink "$desk/FUMA.macOS.app"
ln -s "$dir/FUMA.macOS.app" "$desk/FUMA.macOS.app"
mv "$dir/AppleVM/FUMA.macOS.app" "$work/saved.app"
if update; then exit 1; fi
[[ $(readlink "$desk/FUMA.macOS.app") == "$dir/FUMA.macOS.app" ]]
echo "PASS ссылки Apple VM"
