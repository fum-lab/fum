#!/bin/bash
set -euo pipefail

runtime=${1:?Укажите абсолютный путь к fum}
mcp=${2:?Укажите абсолютный путь к fum-mcp}
executable=${3:?Укажите абсолютный путь к результату перевода}
[[ $runtime = /* && $mcp = /* && $executable = /* ]] || exit 2
shift 3
split=false
if [[ ${1-} = --файлы ]]; then
    split=true
    shift
fi
[[ $# = 0 || ( $# = 1 && $1 = --события ) ]] || exit 2
build=${executable%/*}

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
profile=$(link_profile "$runtime")
if [[ $(link_profile "$mcp") != "$profile" ]]; then
    echo 'У рантайма и MCP различаются параметры линковки macOS' >&2
    exit 2
fi
read -r minimum sdk <<<"$profile"
mkdir -p "$build"
flags=(-module-name FUMASceneFlow -swift-version 6 -strict-concurrency=complete -warnings-as-errors
    -target "arm64-apple-macos$minimum" -Xlinker -platform_version -Xlinker macos
    -Xlinker "$minimum" -Xlinker "$sdk" -module-cache-path "$build/cache" -o "$executable")
if $split; then
    manifest=$("$runtime" --перевести-вызовы-в-swift --файлы "$@")
    names=$(jq -er 'keys | if index("main.swift") != null and all(test("^(main|часть-[0-9]+)[.]swift$"))
        then .[] else error("Неожиданный состав Swift-файлов") end' <<<"$manifest")
    mkdir -p "$build/исходники"
    sources=()
    while IFS= read -r name; do
        source_file="$build/исходники/$name"
        jq -erj --arg name "$name" '.[$name] | strings' <<<"$manifest" >"$source_file"
        sources+=("$source_file")
    done <<<"$names"
    xcrun swiftc "${flags[@]}" "${sources[@]}"
else
    "$runtime" --перевести-вызовы-в-swift "$@" | xcrun swiftc "${flags[@]}" -
fi
if [[ $(link_profile "$executable") != "$profile" ]]; then
    echo 'Параметры линковки перевода отличаются от рантайма' >&2
    exit 2
fi
