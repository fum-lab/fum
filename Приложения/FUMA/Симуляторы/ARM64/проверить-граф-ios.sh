#!/bin/bash
set -euo pipefail
[[ $# == 3 && $1 =~ ^[A-Fa-f0-9-]{36}$ ]] || exit 64
here=$(cd "$(dirname "$0")" && pwd -P)
tmp=$(mktemp -d "${TMPDIR:-/tmp}/fum-ios.XXXXXXXX")
trap 'find "$tmp" -depth -delete' EXIT
node "$here/выпустить-граф-json-a64.mjs" "$2" "$3" > "$tmp/graph.c"
printf '\nint main(void) { return fuma_check_graph(); }\n' >> "$tmp/graph.c"
xcrun --sdk iphonesimulator clang -target arm64-apple-ios27.0-simulator \
    -isysroot "$(xcrun --sdk iphonesimulator --show-sdk-path)" \
    -I "$here" -O2 -Werror "$tmp/graph.c" -o "$tmp/probe"
xcrun simctl spawn -s "$1" "$tmp/probe"
echo 'PASS FUMA iOS Simulator'
