#!/bin/bash
set -euo pipefail

[[ $# == 2 && $1 == /* && $2 == /* ]]
runner=$1
mkdir -m 700 -- "$2"
scratch=$(cd -- "$2" && pwd -P)
here=$(cd -- "$(dirname -- "$0")" && pwd -P)
root=$(cd -- "$here/../../../../.." && pwd -P)
fixtures="$root/fuma/packages/текстовый-буфер"
modules=$(dirname -- "$runner")
images="$scratch/образы"
journal="$scratch/журнал"
mkdir -m 700 -- "$images" "$journal"

/bin/bash "$fixtures/проверить-регрессию-курсора.sh" "$runner" "$scratch/эталон"
graph="$scratch/эталон/swift/Граф.swift"
objects=("$modules/FUMStructuringOperatorMemory.o" "$modules/МодельГлифа.o")
flags=(-j 2 -swift-version 6 -strict-concurrency=complete -warnings-as-errors)
identity=org.fum.native-module.fixture
support=libFUMNativeSupport.dylib
printf 'import FUMStructuringOperatorMemory\n' > "$scratch/Связка.swift"
xcrun swiftc "${flags[@]}" -I "$modules" -emit-library -module-name FUMNativeSupport \
    "$scratch/Связка.swift" "${objects[@]}" -Xlinker -install_name \
    -Xlinker "@loader_path/$support" -o "$images/$support"
/usr/bin/codesign --force --sign - --identifier "$identity" "$images/$support"

build_image() {
    local output=$1 symbol=$2 identifier=$3
    shift 3
    xcrun swiftc "${flags[@]}" -I "$modules" -emit-library -module-name FUMNativeModule \
        "$graph" "$here/Модуль.swift" -L "$images" -lFUMNativeSupport \
        -Xlinker -exported_symbol -Xlinker "_$symbol" \
        -Xlinker -install_name -Xlinker "@rpath/$output" "$@" -o "$images/$output"
    [[ $(xcrun lipo -archs "$images/$output") == arm64 ]]
    [[ $(xcrun nm -gjU "$images/$output") == "_$symbol" ]]
    xcrun otool -l "$images/$output" > "$scratch/загрузочные-команды-$output"
    if rg -q 'S_MOD_INIT_FUNC_POINTERS|__mod_init_func|__init_offsets' "$scratch/загрузочные-команды-$output"; then
        echo 'Обнаружен инициализатор загрузки' >&2
        exit 1
    fi
    /usr/bin/codesign --force --sign - --identifier "$identifier" "$images/$output"
}

build_image A.dylib fuma_module_evaluate_v1 "$identity" -Onone
build_image B.dylib fuma_module_evaluate_v1 "$identity" -O
build_image v2.dylib fuma_module_evaluate_v2 "$identity" -Onone -D НЕСОВМЕСТИМЫЙ
build_image неверная-длина.dylib fuma_module_evaluate_v1 "$identity" -Onone -D НЕВЕРНАЯ_ДЛИНА
cp "$images/A.dylib" "$images/другой-идентификатор.dylib"
/usr/bin/codesign --force --sign - --identifier org.fum.native-module.other \
    "$images/другой-идентификатор.dylib"
cp "$images/A.dylib" "$images/без-подписи.dylib"
/usr/bin/codesign --remove-signature "$images/без-подписи.dylib"
printf 'void fuma_fixture(void) {}\n' | xcrun clang -x c - -arch x86_64 \
    -dynamiclib -o "$images/x86_64.dylib"
/usr/bin/codesign --force --sign - --identifier "$identity" "$images/x86_64.dylib"
hash_a=$(shasum -a 256 < "$images/A.dylib")
hash_b=$(shasum -a 256 < "$images/B.dylib")
[[ "$hash_a" != "$hash_b" ]]

cp "$here/Стенд.swift" "$scratch/main.swift"
xcrun swiftc "${flags[@]}" "$scratch/main.swift" \
    "$here/../../Sources/FUMTextWindow/НативныйОбразABI1.swift" -o "$scratch/стенд"
{
    for spec in A:A.dylib B:B.dylib ABI-2:v2.dylib другой-экспорт:v2.dylib \
        неверная-длина:неверная-длина.dylib другой-идентификатор:другой-идентификатор.dylib \
        без-подписи:без-подписи.dylib чужая-архитектура:x86_64.dylib общие:"$support"; do
        digest=$(shasum -a 256 < "$images/${spec#*:}")
        abi=1
        if [[ $spec == ABI-2:* ]]; then abi=2; fi
        jq -n --arg key "${spec%%:*}" --arg sha "${digest%% *}" --arg name "${spec#*:}" \
            --argjson abi "$abi" '{($key): {"имя": $name, sha256: $sha, abi: $abi}}'
    done
} | jq -s add > "$scratch/квитанция.json"
digest=$(shasum -a 256 < "$scratch/квитанция.json")
chmod 500 "$images"
"$scratch/стенд" "$images" "$scratch/квитанция.json" "${digest%% *}" \
    "$scratch/эталон/входы.json" "$scratch/эталон/ожидание.json" "$journal"

compare="$root/fuma/packages/сверка-результата-теста/проверить.sh"
for version in A B; do
    bash "$compare" "$runner" "$scratch/эталон/ожидание.json" \
        "$journal/ответы-$version.json" 1 "$scratch/сверка-$version.json"
done
"$runner" FUMA "$fixtures/переход.json" "$journal/цепочка-входы.json" 1 |
    jq -S '[.["результаты"][] | if has("ошибка") then .["ошибка"] else
        .["наблюдение"]["результат"]["значение"] | fromjson end]' > "$journal/цепочка-интерпретатор.json"
bash "$compare" "$runner" "$journal/цепочка-интерпретатор.json" \
    "$journal/цепочка-ответы.json" 1 "$scratch/сверка-цепочки.json"
shasum -a 256 "$images/"{A,B}.dylib "$images/$support" "$graph" "$scratch/квитанция.json"
echo 'Два выпуска совпали с независимым эталоном. Цепочка совпала с интерпретатором.'
