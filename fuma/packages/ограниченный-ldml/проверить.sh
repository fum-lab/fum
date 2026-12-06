#!/bin/bash
set -euo pipefail
export GIT_OPTIONAL_LOCKS=0 GIT_NO_LAZY_FETCH=1 GIT_NO_REPLACE_OBJECTS=1

if [[ $# != 2 || $1 != /* || $2 != /* ]]; then
    echo 'Нужны абсолютные пути к ПроверкаТранслитерации и новому каталогу проверки' >&2
    exit 2
fi
runner=$1
scratch=$2
here=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
root=$(cd -- "$here/../../.." && pwd -P)
sources="$here/источники.json"
pin=$(jq -er .git "$sources")
release=$(jq -er '."версия"' "$sources")
archive='Приложения/FUMA/Симуляторы/ARM64/начальные-данные'
mkdir -- "$scratch"
node "$here/граф.mjs" | cmp - "$here/определение.json"
git -C "$root" show "$pin:$archive/manifest.json" > "$scratch/манифест.json"
git -C "$root" show "$pin:$archive/cldr/LICENSE" > "$scratch/LICENSE"
jq -er --arg release "$release" '.[] | select(.id==4 and .release==$release) | .sha256' \
    "$scratch/манифест.json" | awk -v file="$scratch/LICENSE" '{print $0 "  " file}' | shasum -c
for source in main/root.xml main/ru.xml supplemental/plurals.xml; do
    mkdir -p -- "$scratch/$(dirname -- "$source")"
    target="$scratch/$source"
    git -C "$root" show "$pin:$archive/cldr/common/$source" > "$target"
    jq -er --arg file "cldr/common/$source" --arg release "$release" '
      .[] | select(.file==$file and .release==$release and .license==4) | [.sha256,.bytes] | @tsv
    ' "$scratch/манифест.json" | while IFS=$'\t' read -r sha size; do
        printf '%s  %s\n' "$sha" "$target" | shasum -c
        test "$(wc -c < "$target" | tr -d ' ')" = "$size"
    done
done
# Транспорт выбирает сырые строки по координатам закреплённых файлов.
# Ведущий отступ удаляется, XML внутри строки передаётся целиком.
jq -cr '."поля"[]' "$sources" | while IFS= read -r record; do
    file=$(jq -er '."файл"' <<< "$record")
    line=$(jq -er '."строка"' <<< "$record")
    text=$(sed -n "${line}{s/^[[:blank:]]*//;p;}" "$scratch/$file")
    test -n "$text"
    jq -cn --argjson record "$record" --arg text "$text" '{"вид":$record."вид","строка":$text}'
done | jq -s '.' > "$scratch/поля.json"
jq -s '.[0] + (.[1]|map(del(."ожидание"))) | map(tojson)' "$scratch/поля.json" "$here/пробы.json" > "$scratch/входы.json"
"$runner" FUMA "$here/определение.json" "$scratch/входы.json" 1 |
    jq -e '[."результаты"[] | ."наблюдение"."результат"."значение" | fromjson]' > "$scratch/ответы.json"
jq -en --slurpfile sources "$sources" --slurpfile probes "$here/пробы.json" --slurpfile results "$scratch/ответы.json" '
    ([$sources[0]."поля"[] | {"значение":."ожидание"}] + [$probes[0][]."ожидание"]) as $expected |
    if $results[0] == $expected then $expected | length else
        error({"ожидалось":$expected,"получено":$results[0]}|tojson)
    end
'

node "$here/подпись.mjs" | cmp - "$here/подпись.json"
jq -n --slurpfile sources "$sources" --slurpfile results "$scratch/ответы.json" '
    $sources[0]."поля" | to_entries | map(.key as $index |
      {key:(.value."файл" + ":" + .value."вид"),value:$results[0][$index]."значение"}) |
    from_entries
' > "$scratch/значения.json"
jq --slurpfile fields "$scratch/значения.json" '
    map(del(."ожидание") + {"поля":$fields[0]} | tojson) + [
      ({"целое":1,"десятая":null,"поля":($fields[0] |
        .["supplemental/plurals.xml:правило-one"] = "v = 0 @integer 1")} | tojson)
    ]
' "$here/числа.json" > "$scratch/числа-вход.json"
"$runner" FUMA "$here/подпись.json" "$scratch/числа-вход.json" 1 |
    jq -e '[."результаты"[] | ."наблюдение"."результат"."значение" | fromjson]' > "$scratch/подписи.json"
jq -en --slurpfile cases "$here/числа.json" --slurpfile actual "$scratch/подписи.json" '
    $actual[0] as $outputs |
    [$outputs[] | if has("отказ") then . else [."категория",."число",."подпись"] end] as $got |
    ([$cases[0][]."ожидание"] + [{"отказ":"профиль-LDML"}]) as $expected |
    if $got == $expected and
       $outputs[0]."индекс" == {"система":"latn","шаблон":"#,##0.###","группировка":"1",
         "псевдоним":"latn","десятичный":",","разделитель":" ",
         "единицы":{"one":"{0} час","few":"{0} часа","many":"{0} часов","other":"{0} часа"}}
    then $expected | length
    else error({"ожидалось":$expected,"получено":$got}|tojson) end
'
