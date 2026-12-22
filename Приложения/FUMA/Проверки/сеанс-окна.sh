#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
work=$(mktemp -d)
trap 'find "$work" -depth -delete' EXIT
export HOME="$work" FUMA_CHECK_LINUX=0
script=Приложения/FUMA/macOS/script
arm=Приложения/FUMA/Симуляторы/ARM64
cache="$HOME/Library/Application Support/FUMA/Builds/Linux"
mkdir -p "$work/$script" "$work/$arm" "$cache" "$work/Contents/Resources"
cp macOS/script/запустить-linux.sh "$work/$script/"
cd "$work"
echo release=test > "$arm/выпуск-linux.sh"
mkdir -p .fum-sdk/linux-test-kvm
echo kernel > .fum-sdk/linux-test-kvm/Image
image="$work/Contents/Resources/FUMOS.Image"
echo guest > "$image"
window="$script/окно-linux.tcl"
echo window > "$window"
session() { bash "$script/запустить-linux.sh" --идентификатор "$@"; }
changed() {
    local old=$1 current
    shift
    current=$(session "$@")
    [[ -n $current && $current != "$old" ]]
}
pack() { (cd "$cache" && shasum -a 256 сеанс.cpio.gz > session.sha256); }
echo init > "$cache/сеанс.cpio.gz"
pack
linux=$(session)
guest=$(session --fumos "$image")
[[ $linux == fum-linux-* && $guest == fum-fumos-* ]]
[[ $(session) == "$linux" && $(session --fumos "$image") == "$guest" ]]
echo edit >> "$window"
changed "$linux"
changed "$guest" --fumos "$image"
echo window > "$window"
echo edit >> .fum-sdk/linux-test-kvm/Image
changed "$linux"
[[ $(session --fumos "$image") == "$guest" ]]
echo kernel > .fum-sdk/linux-test-kvm/Image
echo edit >> "$image"
[[ $(session) == "$linux" ]]
changed "$guest" --fumos "$image"
echo edit >> "$cache/сеанс.cpio.gz"
if session 2>/dev/null; then exit 1; fi
pack
changed "$linux"
echo "PASS идентификаторы сеансов Apple VM"
