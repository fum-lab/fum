#!/bin/bash
set -euo pipefail

[[ $# == 3 && $1 == /*.app && $2 == /* && $3 == /* ]]
source_app=$1
runner=$2
mkdir -m 700 -- "$3"
scratch=$(cd -- "$3" && pwd -P)
here=$(cd -- "$(dirname -- "$0")" && pwd -P)
root=$(cd -- "$here/../../../../.." && pwd -P)
fixtures="$root/fuma/packages/текстовый-буфер"
app="$scratch/FUMA.app"
images="$app/Contents/Resources/Нативный-переход-текста"
resource="$app/Contents/Resources/fuma/packages/текстовый-буфер/переход.json"
binary="$app/Contents/MacOS/fum-text-window"
identifier=org.fum.native-module.text-transition

/usr/bin/codesign --verify --deep --strict "$source_app"
cmp "$source_app/Contents/Resources/fuma/packages/текстовый-буфер/переход.json" "$fixtures/переход.json"
/usr/bin/ditto "$source_app" "$app"
mkdir -- "$images"

bash "$fixtures/проверить-регрессию-курсора.sh" "$runner" "$scratch/эталон"
jq '.[0:2]' "$scratch/эталон/входы.json" > "$images/пробы.json"
собрать_образ() {
    local image=$1 symbol=$2
    shift 2
    xcrun swiftc -swift-version 6 -strict-concurrency=complete -warnings-as-errors \
        -I "$(dirname -- "$runner")" -emit-library -module-name FUMNativeModule "$@" \
        "$scratch/эталон/swift/Граф.swift" "$here/Модуль.swift" \
        -Xlinker -undefined -Xlinker dynamic_lookup \
        -Xlinker -install_name -Xlinker "@rpath/$(basename -- "$image")" \
        -Xlinker -exported_symbol -Xlinker "_$symbol" -o "$image"
    [[ $(xcrun lipo -archs "$image") == arm64 ]]
    [[ $(xcrun nm -gjU "$image") == "_$symbol" ]]
    xcrun otool -l "$image" > "$scratch/загрузочные-команды-$symbol-$(basename -- "$image")"
    if rg -q 'S_MOD_INIT_FUNC_POINTERS|__mod_init_func|__init_offsets|LC_RPATH' \
        "$scratch/загрузочные-команды-$symbol-$(basename -- "$image")"; then
        echo 'Недопустимая загрузочная команда в модуле' >&2
        exit 1
    fi
    xcrun otool -L "$image" |
        awk 'NR > 2 && $1 !~ /^\/(System\/Library\/|usr\/lib\/)/ {exit 1}'
    /usr/bin/codesign --force --sign - --identifier "$identifier" "$image"
}
собрать_образ "$images/A.dylib" fuma_module_evaluate_v1 -Onone
собрать_образ "$images/B.dylib" fuma_module_evaluate_v1 -O

digest() { shasum -a 256 < "$1" | cut -d' ' -f1; }
a=$(digest "$images/A.dylib")
b=$(digest "$images/B.dylib")
[[ "$a" != "$b" ]]
jq -n --arg graph "$(digest "$resource")" --arg a "$a" --arg b "$b" '
  {"схема":"fuma.нативный-переход-текста.1","графSHA256":$graph,"начальная":"A",
   "выпуски":{"A":{"файл":"A.dylib","abi":1,"sha256":$a},
              "B":{"файл":"B.dylib","abi":1,"sha256":$b}}}
' > "$images/квитанция.json"
chmod 500 "$images"
/usr/bin/codesign --force --sign - --identifier org.fum.native-app-probe "$app"
/usr/bin/codesign --verify --deep --strict "$app"
"$binary" --проверить-нативный-переход > "$scratch/наблюдение.json"
jq -e '.pid > 0 and ."версии" == ["A", "B", "A"] and ."отказЗаписиСохранилВерсию"' \
    "$scratch/наблюдение.json" >/dev/null

mkdir -m 700 "$scratch/журнал" "$scratch/журнал-несовместимого"
"$binary" --проверить-историю-нативного-перехода "$scratch/журнал" > "$scratch/история.json"
jq -e '.pid > 0 and ."выпуски" == ["A","B","A"] and ."снимки" == ["a","ab","a"]
    and (."совместимостьПроверена" | not)' "$scratch/история.json" >/dev/null

incompatible="$scratch/Несовместимый.app"
/usr/bin/ditto "$app" "$incompatible"
incompatible_images="$incompatible/Contents/Resources/Нативный-переход-текста"
chmod 700 "$incompatible_images"
собрать_образ "$incompatible_images/B.dylib" fuma_module_evaluate_v2 -Onone -D НЕСОВМЕСТИМЫЙ
jq --arg sha "$(digest "$incompatible_images/B.dylib")" '."выпуски".B.sha256 = $sha' \
    "$images/квитанция.json" > "$incompatible_images/квитанция.json"
chmod 500 "$incompatible_images"
/usr/bin/codesign --force --sign - --identifier org.fum.native-app-probe "$incompatible"
/usr/bin/codesign --verify --deep --strict "$incompatible"
"$incompatible/Contents/MacOS/fum-text-window" --проверить-историю-нативного-перехода \
    "$scratch/журнал-несовместимого" --несовместимый > "$scratch/история-несовместимого.json"
jq -e '.pid > 0 and ."выпуски" == ["A"] and ."снимки" == ["a","ab","a"]
    and ."совместимостьПроверена"' "$scratch/история-несовместимого.json" >/dev/null

damaged="$scratch/Подмена.app"
/usr/bin/ditto "$app" "$damaged"
chmod 700 "$damaged/Contents/Resources/Нативный-переход-текста"
printf ' ' >> "$damaged/Contents/Resources/Нативный-переход-текста/квитанция.json"
if "$damaged/Contents/MacOS/fum-text-window" --проверить-нативный-переход \
    > "$scratch/подмена-ответ.json" 2> "$scratch/подмена.log"; then
    echo 'Процесс принял нарушенную подпись ресурсов' >&2
    exit 1
fi
grep -Fq 'Нативный переход текста: подпись' "$scratch/подмена.log"
shasum -a 256 "$images/"{A.dylib,B.dylib,квитанция.json} \
    "$scratch/"{наблюдение,история,история-несовместимого}.json
cat "$scratch/"{наблюдение,история,история-несовместимого}.json
