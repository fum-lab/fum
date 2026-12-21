#!/bin/bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd -P)
modules=$(cd "$1" && pwd -P)
out=$2
[[ $(uname -sm) == 'Darwin arm64' ]] || exit 2
mkdir -p "$out"
cd "$out"
cat > эталон.swift <<'SWIFT'
@_silgen_name("fum_plain")
public func сумма(_ p: UnsafePointer<Int64>, _ n: Int) -> Int64 {
    var s: Int64 = 0
    for i in 0..<n { s &+= p[i] }
    return s
}
SWIFT
flags=(-O -swift-version 6 -strict-concurrency=complete -warnings-as-errors)
swiftc "${flags[@]}" -emit-object эталон.swift -o reference.o
cp "$here/участок.swift" main.swift
swiftc "${flags[@]}" -I "$modules" -I "$modules/Modules" -whole-module-optimization -emit-object main.swift ../Граф.swift -o measured.o
for file in reference measured; do
    xcrun llvm-objdump --disassemble-symbols=_fum_plain "$file.o" |
        awk '/^[ ]*[0-9a-f]+:/ {print $2}' > "$file.words"
    grep -Eq '^[0-9a-f]{8}$' "$file.words"
done
cmp reference.words measured.words
objects=()
for target in FUMStructuringOperatorMemory МодельГлифа; do
    if [[ -f $modules/$target.o ]]; then
        objects+=("$modules/$target.o")
    else
        map="$modules/$target.build/output-file-map.json"
        paths=$(jq -er '.[] | .object // empty' "$map")
        while IFS= read -r path; do
            [[ ${path%/*} == "$modules/$target.build" && $path == *.o ]] || exit 1
            objects+=("$path")
        done <<< "$paths"
    fi
done
swiftc measured.o "${objects[@]}" -o run
./run 11 22 33 > result
grep -Fx '66 66 66 [1,81,[80,17,[1,101,7],1,22]]' result
grep -E '^switch_ns=[0-9]+ steady_ns=[0-9]+ fixed_ns=[0-9]+ blocks=1000000$' result
./run 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 > vector
grep -Fx '136 136 136 [1,81,[80,17,[1,101,7],1,2]]' vector
