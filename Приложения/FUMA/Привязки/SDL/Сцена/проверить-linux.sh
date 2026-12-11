#!/bin/bash
set -euo pipefail

if [[ $(uname -s) != Linux || $# -gt 1 || (${1:-} != "" && $1 != --окно) ]]; then
    echo "Использование на Linux: $0 [--окно]" >&2
    exit 64
fi
dir=$(cd "$(dirname "$0")" && pwd -P)
root=$(cd "$dir/../../../../.." && pwd -P)
shared="$root/Приложения/FUMA/macOS/Sources/FUMTextWindow"
runtime="$root/Прототипы/память-структурирующих-операторов"
scratch=$(mktemp -d)
mkdir -p "$scratch/Sources/ПроверкаСцены"
cp -R "$dir/CSDL3" "$scratch/Sources/"
cp "$dir/"{ПолотноСцены,Проверка}.swift "$scratch/Sources/ПроверкаСцены/"
cp "$shared/"{ГеометрияКнопкиСцены,ПереходКнопкиСцены,ЦветКнопкиСцены}.swift "$scratch/Sources/ПроверкаСцены/"
cat > "$scratch/Package.swift" <<'SWIFT'
// swift-tools-version: 6.0
import Foundation
import PackageDescription

let runtime = ProcessInfo.processInfo.environment["FUMA_SCENE_RUNTIME_SOURCE"]!
let package = Package(
    name: "ПроверкаСценыSDL",
    dependencies: [.package(name: "FUMStructuringOperatorMemory", path: runtime)],
    targets: [
        .systemLibrary(name: "CSDL3", providers: [.apt(["libsdl3-dev"])]),
        .executableTarget(name: "ПроверкаСцены", dependencies: [
            "CSDL3", .product(name: "FUMStructuringOperatorMemory", package: "FUMStructuringOperatorMemory")
        ], swiftSettings: [.unsafeFlags(["-strict-concurrency=complete", "-warnings-as-errors"])])
    ]
)
SWIFT
if [[ $# == 0 ]]; then export SDL_VIDEODRIVER=dummy; fi
echo "Сборка Linux: $scratch" >&2
FUMA_SCENE_RUNTIME_SOURCE="$runtime" swift run --jobs 3 --package-path "$scratch" ПроверкаСцены \
    "$root/fuma/packages/переход-сцены/определение.json" "$@"
