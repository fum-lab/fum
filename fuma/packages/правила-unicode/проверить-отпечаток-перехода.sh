#!/bin/bash
set -euo pipefail

[[ $# == 2 && $1 == /* && -x $1 && $2 == /* && ! -e $2 && ! -L $2 ]] || exit 2
runner=$1
output=$2
own=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
repo=$(cd -- "$own/../../.." && pwd -P)
compile="$repo/Приложения/FUMA/Операторы/Лингвистика/Транслитерация-строки/скомпилировать.sh"
baseline="$own/обновить-графемную-семантику.json"
source="$own/счёт-графем-до-перехода.json"
sha=$(shasum -a 256 < "$source" | cut -d' ' -f1)
mkdir -- "$output"

jq -n --slurpfile source "$source" --arg sha "$sha" '
    [$sha, "g"*64, "а"*64, "a"*63, ("0"*63+"G"), ("a"*32+"-"+"a"*31),
     "f"*65, ("0123456789abcdef"*4)]
    | map({"программа":$source[0], "цель":"fuma-unicode-17.0.0-блочный", "sha256Источника":.} | tojson)
' > "$output/входы.json"
jq -f "$own/кандидат-отпечатка-перехода.jq" "$baseline" > "$output/кандидат.json"

observe() {
    "$runner" FUMA "$1" "$output/входы.json" 1 |
        jq -eS '[.["результаты"][] | .["наблюдение"]["результат"]["значение"] | fromjson]'
}
observe "$baseline" > "$output/прежде.json"
observe "$output/кандидат.json" > "$output/наблюдения.json"
jq -e '.[0] | has("программа")' "$output/прежде.json" >/dev/null
jq -e '.[1:3] | all(.[]; has("программа"))' "$output/прежде.json" >/dev/null

# Независимая проверка формы. Она не исполняет граф и не использует его интервалы кодов.
jq -r '.[] | fromjson | ."sha256Источника"' "$output/входы.json" |
    perl -ne 'chomp; print /\A[0-9a-f]{64}\z/ ? "программа\n" : "отпечаток\n"' > "$output/эталон"
jq -r '.[] | if has("программа") then "программа" else ."отказ" end' \
    "$output/наблюдения.json" > "$output/решения"
cmp "$output/эталон" "$output/решения"

# Успешный переход сохраняет программу, меняется только версия правила в происхождении.
for index in 0 7; do
    jq -eS --argjson index "$index" '.[$index]' "$output/прежде.json" |
        jq -S '.["программа"]["происхождение"]["преобразование"] = "обновить-графемную-семантику@2"' \
        > "$output/ожидание-$index.json"
    jq -eS --argjson index "$index" '.[$index]' "$output/наблюдения.json" |
        cmp "$output/ожидание-$index.json" -
done
bash "$compile" "$(dirname "$runner")" "$output/swift" "$output/кандидат.json"
"$output/swift/граф" < "$output/входы.json" | jq -eS 'map(fromjson)' > "$output/Swift.json"
cmp "$output/наблюдения.json" "$output/Swift.json"
printf 'FUMA и Swift совпали с независимым эталоном в восьми случаях.\n'
