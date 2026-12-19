#!/bin/bash
probe=${1:?}
here=$(cd "$(dirname "$0")" && pwd -P)
set -euo pipefail
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
compiler="$here/../../../Приложения/FUMA/Операторы/Лингвистика/Транслитерация-строки/скомпилировать.sh"
cat > "$tmp/замер.swift" <<'SWIFT'
import Foundation
let table = "[[0,0,0,1],[0,0,1,0],[0,1,0,0],[0,1,1,0],[1,0,0,1],[1,0,1,0],[1,1,0,1],[1,1,1,1]]"
let variants = [3,9,27]
let inputs = variants.map { width in
    (0..<(27/width)).map { part in
        width == 27 ? table : "{\"примеры\":\(table),\"ширина\":\(width),\"порция\":\(part)}"
    }
}
let reference = "[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,0,0,0]"
var times = [[UInt64]](repeating: [], count: 3)
for round in 0..<10 {
    for k in 0..<3 {
        let i = (round+k)%3
        let queries = inputs[i]
        let expected = try queries.map { try выполнитьГраф($0) }
        precondition("[" + expected.map { String($0.dropFirst().dropLast()) }.joined(separator:",") + "]" == reference)
        let start = DispatchTime.now().uptimeNanoseconds
        for _ in 0..<10 {
            for j in queries.indices {
                let output = try выполнитьГраф(queries[j])
                precondition(output == expected[j])
            }
        }
        let elapsed = DispatchTime.now().uptimeNanoseconds - start
        if round > 0 { times[i].append(elapsed/10) }
    }
}
for i in variants.indices { print(variants[i], times[i].sorted()[4], "нс") }
SWIFT
bash "$compiler" "$(dirname "$probe")" "$tmp" "$here/выбрать-наблюдения.fuma" "$tmp/замер.swift"
"$tmp/граф"
