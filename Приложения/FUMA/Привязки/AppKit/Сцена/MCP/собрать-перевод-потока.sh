#!/bin/bash
set -euo pipefail

runtime=${1:?Укажите абсолютный путь к fum}
mcp=${2:?Укажите абсолютный путь к fum-mcp}
executable=${3:?Укажите абсолютный путь к результату перевода}
[[ $# = 3 && $runtime = /* && $mcp = /* && $executable = /* ]] || exit 2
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
"$runtime" --перевести-вызовы-в-swift |
    xcrun swiftc -module-name FUMASceneFlow -swift-version 6 -strict-concurrency=complete -warnings-as-errors \
        -target "arm64-apple-macos$minimum" -Xlinker -platform_version -Xlinker macos \
        -Xlinker "$minimum" -Xlinker "$sdk" -module-cache-path "$build/cache" -o "$executable" -
if [[ $(link_profile "$executable") != "$profile" ]]; then
    echo 'Параметры линковки перевода отличаются от рантайма' >&2
    exit 2
fi
