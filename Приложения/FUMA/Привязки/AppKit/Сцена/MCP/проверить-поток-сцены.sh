#!/bin/bash
set -euo pipefail

history=${1:?Укажите абсолютный каталог истории сцены}
version=${2:?Укажите UUID принятого открытия сцены}
[[ $# = 2 && $history = /* ]] || exit 2
app="$PWD/.fum-sdk/app-modules-27/debug"
check=Приложения/FUMA/Привязки/AppKit/Сцена/MCP/проверить.zsh
build="$PWD/.fum-sdk/arm64-apple-macos27.3/проверка-потока-сцены"

exported=$("$app/fum-mcp" --поток-сцены "$history" "$version")
program=$(jq -ce '.["поток"][]' <<<"$exported")
expected=$(jq -ceS '.["ответы"] | map_values(fromjson)' <<<"$exported")

link_profile() {
    xcrun vtool -arch arm64 -show-build "$1" | awk '
        $1 == "platform" { platform = $2 }
        $1 == "minos" { minimum = $2 }
        $1 == "sdk" { sdk = $2 }
        END {
            if (platform != "MACOS" || minimum !~ /^[0-9]+([.][0-9]+)+$/ ||
                sdk !~ /^[0-9]+([.][0-9]+)+$/) exit 2
            print minimum, sdk
        }'
}

# AppKit учитывает версию SDK, объявленную в Mach-O, при выборе геометрии окна.
profile=$(link_profile "$app/fum")
if [[ $(link_profile "$app/fum-mcp") != "$profile" ]]; then
    echo 'У рантайма и MCP различаются параметры линковки macOS' >&2
    exit 2
fi
read -r minimum sdk <<<"$profile"
mkdir -p "$build"
"$app/fum" --перевести-вызовы-в-swift <<<"$program" |
    xcrun swiftc -module-name FUMASceneFlow -swift-version 6 -strict-concurrency=complete -warnings-as-errors \
        -target "arm64-apple-macos$minimum" -Xlinker -platform_version -Xlinker macos \
        -Xlinker "$minimum" -Xlinker "$sdk" -module-cache-path "$build/cache" -o "$build/сцена" -
if [[ $(link_profile "$build/сцена") != "$profile" ]]; then
    echo 'Параметры линковки перевода отличаются от рантайма' >&2
    exit 2
fi

compare() {
    local actual
    actual=$(/bin/zsh -f "$check" "$1" "$2" поток-сцены <<<"$program" | jq -ceS .)
    if [[ $actual != "$expected" ]]; then
        printf '%s\n' "$1 отличается от подтверждённого открытия сцены" >&2
        printf '%s\n' "$expected" "$actual" "$program" | jq -cs '
            .[0] as $expected | .[1] as $actual | .[2:][] |
            select($actual[.id] != $expected[.id]) | {id, "операция": ."операция"}
        ' >&2
        return 1
    fi
}
compare fum "$app/fum"
compare mcp "$app/fum-mcp"
compare swift "$build/сцена"
jq -e --arg version "$version" '{"версия":$version,"ответов":length}' <<<"$expected"
