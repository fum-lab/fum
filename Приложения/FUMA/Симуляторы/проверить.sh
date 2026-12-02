#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/../../.."
b=Приложения/FUMA/Симуляторы
src=Приложения/FUMA/macOS/Sources/ИсполнениеОператора
case "${1:-}" in
  linux|qemu) exec bash "$b/linux.sh" "$1";;
  ios) sdk=iphonesimulator; runtime=iOS; os=ios;;
  tvos) sdk=appletvsimulator; runtime=tvOS; os=tvos;;
  visionos) sdk=xrsimulator; runtime=xrOS; os=xros;;
  watchos) sdk=watchsimulator; runtime=watchOS; os=watchos;;
  *) echo "linux | qemu | ios | tvos | visionos | watchos" >&2; exit 2;;
esac
v=$(xcrun --sdk "$sdk" --show-sdk-version)
id=$(xcrun simctl list devices available -j | jq -er --arg r "com.apple.CoreSimulator.SimRuntime.$runtime-${v//./-}" '.devices[$r][0].udid')
dir="$PWD/.fum-sdk/sim-$os"
mkdir -p "$dir"
flags=(-swift-version 6 -strict-concurrency=complete -warnings-as-errors -target "arm64-apple-${os}${v}-simulator" -sdk "$(xcrun --sdk "$sdk" --show-sdk-path)" -module-cache-path "$dir/cache")
xcrun --sdk "$sdk" swiftc "${flags[@]}" "$src"/{КаталогAPI,ПотокНативныхВызовов}.swift "$b"/{ПривязкиAPI,Минимум,main}.swift -o "$dir/fum"
spawn(){ xcrun simctl spawn -s "$id" "$dir/$1" "${@:2}" < "$b/вход"; }
spawn fum --поток-нативных-вызовов | jq -cS 'del(."процесс")' | cmp "$b/эталон" -
spawn fum --перевести-вызовы-в-swift > "$dir/перевод.swift"
cmp "$b/apple-перевод.swift" "$dir/перевод.swift"
xcrun --sdk "$sdk" swiftc "${flags[@]}" "$dir/перевод.swift" -o "$dir/перевод"
spawn перевод | jq -cS 'del(."процесс")' | cmp "$b/эталон" -
echo "$runtime $v OK"
