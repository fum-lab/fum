#!/bin/bash
set -euo pipefail

modules=$1
scratch=$2
definition=$3
mkdir -p -- "$scratch"
# Swift Build объединяет объекты цели, другая схема SwiftPM перечисляет их в карте.
includes=(-I "$modules")
link=()
if [[ -f $modules/FUMStructuringOperatorMemory.o ]]; then
    link=("$modules/FUMStructuringOperatorMemory.o" "$modules/МодельГлифа.o")
else
    base=$(cd "$modules" && pwd -P)
    includes=(-I "$base/Modules")
    for target in FUMStructuringOperatorMemory МодельГлифа; do
        directory="$base/$target.build"
        test -f "$base/Modules/$target.swiftmodule"
        objects=$(jq -er '[.[] | .object // empty] | select(length>0) | .[]' "$directory/output-file-map.json")
        while IFS= read -r object; do
            [[ ${object%/*} == "$directory" && $object == *.o ]] || exit 1
            link+=("$object")
        done <<< "$objects"
    done
fi
for object in "${link[@]}"; do test -f "$object"; done
if [[ $(uname -s) == Linux ]]; then
    root=$(cd "$(dirname "$0")/../../../../.." && pwd -P)
    includes+=(-I "$root/Прототипы/память-структурирующих-операторов/Sources/CLinuxGraph")
    link+=(-lcrypto)
fi

if [[ ${4-} == --из-образа ]]; then
    [[ $# == 5 ]] || exit 2
    cp "$definition" "$scratch/Граф.swift"
    cmp "$scratch/Граф.swift" "$5"
    set -- "$modules" "$scratch" "$definition"
else
cat > "$scratch/перевод.swift" <<'SWIFT'
import Foundation
import FUMStructuringOperatorMemory

do {
    let bytes = try Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[1]))
    let definition = try ОпределениеОператора.разобрать(bytes)
    print(try ПереводГрафаВSwift.исходник(definition))
} catch let error as ОшибкаИсполнения {
    FileHandle.standardError.write(Data("\(error.код): \(error.пояснение)\n".utf8))
    exit(2)
} catch {
    FileHandle.standardError.write(Data("перевод-Swift: \(error)\n".utf8))
    exit(2)
}
SWIFT
translator="$scratch/перевод"
if [[ $# == 5 ]]; then
    # Общий переводчик существует только в пределах одной сборки с теми же модулями.
    [[ ${5%/*} == "${scratch%/*}" && $modules == "${scratch%/*}/modules/debug" ]] || exit 1
    origin=$5
    translator="$origin/перевод"
    [[ -d $origin && ! -L $origin && -f $translator && ! -L $translator && -x $translator ]] || exit 1
    cmp -s "$scratch/перевод.swift" "$origin/перевод.swift" || exit 1
else
    swiftc -swift-version 6 "${includes[@]}" "$scratch/перевод.swift" "${link[@]}" -o "$translator"
fi
"$translator" "$definition" > "$scratch/Граф.swift"
fi
if [[ $# == 4 || $# == 5 ]]; then
    cp "$4" "$scratch/main.swift"
else
cat > "$scratch/main.swift" <<'SWIFT'
import Foundation
import FUMStructuringOperatorMemory

let inputs = try JSONDecoder().decode([String].self, from: FileHandle.standardInput.readDataToEndOfFile())
var results: [String] = []
for input in inputs {
    do {
        results.append(try выполнитьГраф(input))
    } catch let error as ОшибкаИсполнения {
        results.append(String(decoding: try JSONEncoder().encode(error.код), as: UTF8.self))
    }
}
FileHandle.standardOutput.write(try JSONEncoder().encode(results))
SWIFT
fi
swiftc -j 1 -swift-version 6 -strict-concurrency=complete -warnings-as-errors "${includes[@]}" \
    "$scratch/Граф.swift" "$scratch/main.swift" "${link[@]}" -o "$scratch/граф"
