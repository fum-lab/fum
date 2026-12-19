#!/bin/bash
set -euo pipefail

modules=$1
scratch=$2
definition=$3
mkdir -p -- "$scratch"
link=("$modules/FUMStructuringOperatorMemory.o" "$modules/МодельГлифа.o")
for object in "${link[@]}"; do test -f "$object"; done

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
    swiftc -swift-version 6 -I "$modules" "$scratch/перевод.swift" "${link[@]}" -o "$translator"
fi
"$translator" "$definition" > "$scratch/Граф.swift"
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
swiftc -j 1 -swift-version 6 -strict-concurrency=complete -warnings-as-errors -I "$modules" \
    "$scratch/Граф.swift" "$scratch/main.swift" "${link[@]}" -o "$scratch/граф"
