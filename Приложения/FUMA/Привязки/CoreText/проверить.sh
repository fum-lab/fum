#!/bin/bash
set -euo pipefail
tool=${1:?Укажите путь к фум-привязки}
base=Приложения/FUMA/Привязки
dir=$base/CoreText
src=Приложения/FUMA/macOS/Sources/ИсполнениеОператора
input="$dir/проверка.jsonl"
jq -s 'map(.["операция"])|unique' "$input" | cmp - "$dir/выборка.json"
"$tool" --общие-привязки-sdk "$dir/выборка.json" "$base"/arm64-apple-{macos27.3,ios27.3,ios27.3-simulator} | cmp - "$dir/выборка.swift"

for sdk in macosx iphoneos iphonesimulator; do
    case "$sdk" in
        macosx) target=arm64-apple-macos27.3; platform=MACOS;;
        iphoneos) target=arm64-apple-ios27.3; platform=IOS;;
        iphonesimulator) target=arm64-apple-ios27.3-simulator; platform=IOSSIMULATOR;;
    esac
    work=".fum-sdk/$target/coretext"
    mkdir -p "$work"
    sed -n '/^public enum ОшибкаКомандногоИсполнения:/,/^}/p' "$src/КомандноеИсполнение.swift" > "$work/main.swift"
    echo 'try await ПотокНативныхВызовов.обслужить(аргументы: Array(CommandLine.arguments.dropFirst()))' >> "$work/main.swift"
    flags=(-target "$target" -sdk "$(xcrun --sdk "$sdk" --show-sdk-path)" -swift-version 6
           -strict-concurrency=complete -warnings-as-errors -module-cache-path "$work/.cache")
    xcrun --sdk "$sdk" swiftc "${flags[@]}" "$src/КаталогAPI.swift" "$src/ПотокНативныхВызовов.swift" \
        "$dir/выборка.swift" "$work/main.swift" -o "$work/fum"
    xcrun --sdk "$sdk" swiftc "${flags[@]}" "$dir/перевод.swift" -o "$work/перевод"
    for exe in fum перевод; do
        test "$(xcrun vtool -show-build "$work/$exe" | awk '$1=="platform"{print $2}')" = "$platform"
    done
    if [[ $sdk == iphoneos ]]; then
        echo "$target сборка"
        continue
    fi
    if [[ $sdk == iphonesimulator ]]; then
        devices=$(xcrun simctl list devices available -j)
        device=$(jq -ec '.devices["com.apple.CoreSimulator.SimRuntime.iOS-27-3"] |
            sort_by(.state != "Booted") | .[0]' <<<"$devices")
        id=$(jq -er '.udid' <<<"$device")
        if [[ $(jq -r '.state' <<<"$device") == Shutdown ]]; then
            xcrun simctl boot "$id"
            trap 'xcrun simctl shutdown "$id"' EXIT
        fi
        xcrun simctl bootstatus "$id" >/dev/null
        run() { xcrun simctl spawn -s "$id" "$PWD/$work/$1" "${@:2}" < "$input"; }
    else
        run() { "$work/$1" "${@:2}" < "$input"; }
    fi
    run fum --перевести-вызовы-в-swift | cmp - "$dir/перевод.swift"
    run fum --поток-нативных-вызовов | jq -cS 'del(.["процесс"])' > "$work/ответ"
    run перевод | jq -cS 'del(.["процесс"])' | cmp - "$work/ответ"
    jq -se '
        length==8 and map(.id)==[range(1;9)|tostring] and
        (.[0:3]|map(.["результат"]|fromjson))==["@kind","@font",18] and
        all(.[3:7][]; (.["результат"]|tonumber) > 0) and .[7]["ошибка"]=="тип-ссылки"
    ' "$work/ответ" >/dev/null
    echo "$target 8/8"
done
