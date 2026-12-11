#!/bin/bash
set -euo pipefail

root=$(cd -P "$(dirname "$0")/../../../.." && pwd)
cd "$root"
scratch=$(mktemp -d)
scratch=$(cd -- "$scratch" && pwd -P)
build=(swift build --jobs 3 --package-path Прототипы/память-структурирующих-операторов
    --scratch-path "$scratch/build")
"${build[@]}" --target FUMStructuringOperatorMemory >&2
bin=$("${build[@]}" --show-bin-path)
bundle=FUMStructuringOperatorMemory_FUMStructuringOperatorMemory.bundle
cp -R "$bin/$bundle" "$scratch/"
window=Приложения/FUMA/macOS/Sources/FUMTextWindow/ОкноТекстаFUMA.swift
formula=$(sed -n '/let размерМаски = (ширина: Int(min(2048/,/высота: Int(min(2048/p' "$window")
[[ $(printf '%s\n' "$formula" | wc -l | tr -d ' ') == 2 ]]
{
    cat <<'SWIFT'
import Foundation
import FUMStructuringOperatorMemory

func данные(_ путь: String) throws -> Data {
    try Data(contentsOf: URL(fileURLWithPath: путь))
}
func граф(_ пакет: String, _ файл: String = "определение") throws -> ОпределениеОператора {
    try .разобрать(данные("fuma/packages/\(пакет)/\(файл).json"))
}
let разбиение = try граф("текстовый-буфер", "разложить-строки")
let растр = try РендерСтрокиMetal(
    шрифт: данные("Приложения/FUMA/Операторы/Шрифт/Ресурсы/Synthax-Regular.ttf"),
    метрики: граф("метрики-ttf"), контур: граф("контур-ttf"),
    размещение: граф("текстовый-буфер", "кадр-строки"), шейдер: граф("растр-metal"),
    разбиение: (разбиение, граф("текстовый-буфер", "видимые-строки")),
    вписываниеЛиста: граф("текстовый-буфер", "вписать-лист"))
for (ширина, высота, масштаб) in [(1728, 1084, 1.0), (2560, 1440, 1.0), (5120, 2880, 2.0)] {
SWIFT
    printf '%s
' "$formula"
    cat <<'SWIFT'
    let кадр = try растр.кадрСтроки("p", выделение: 0..<0, ширина: размерМаски.ширина,
        высота: размерМаски.высота, размер: 36, х: 16, база: 33, поле: 16)
    let цель = SIMD2(ширина, высота)
    guard let геометрия = try кадр.геометрияЛиста(дляТекстуры: цель) else { fatalError() }
    let первое = (0..<ширина).first { геометрия.пиксельИсходника(x: $0, y: 33 * Int(масштаб)) != nil }!
    let поле = (0..<ширина).first { геометрия.пиксельИсходника(x: $0, y: 33 * Int(масштаб))?.x == 16 }!
    print("Текстура \(ширина)×\(высота) при \(масштаб)×: маска \(размерМаски.ширина)×\(размерМаски.высота), начало \(первое), левое поле \(поле), ожидаемое поле \(16 * Int(масштаб))")
}
SWIFT
} > "$scratch/масштаб.swift"
swiftc -swift-version 6 -strict-concurrency=complete -warnings-as-errors -I "$bin" \
    "$scratch/масштаб.swift" "$bin/"{FUMStructuringOperatorMemory,МодельГлифа}.o -o "$scratch/масштаб"
"$scratch/масштаб"
