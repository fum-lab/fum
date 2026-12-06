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

node "$here/выбор.mjs" | cmp - "$here/выбор.json"
node "$here/лексика.mjs" | cmp - "$here/лексика.json"
node "$here/разрешить.mjs" | cmp - "$here/разрешить.json"

scan() {
    local directory=$1
    local output=$2
    shift 2
    node "$here/поток.mjs" "$runner" "$directory" "$scratch" "$@" > "$output"
}
resolve() {
    local events=$1
    local requests=$2
    local output=$3
    jq --slurpfile events "$events" '
        map(. as $field | del(."ожидание",."открытие") +
          {"события":[$events[0][] | select(."файл" == $field."файл" and ."вид" == $field."вид")]} |
          tojson)
    ' "$requests" > "$scratch/запросы-путей.json"
    "$runner" FUMA "$here/разрешить.json" "$scratch/запросы-путей.json" 1 |
        jq -e '[."результаты"[] | ."наблюдение"."результат"."значение" | fromjson]' > "$output"
}
jq '."поля"' "$sources" > "$scratch/пути.json"
scan "$scratch" "$scratch/события.json" main/root.xml main/ru.xml supplemental/plurals.xml
resolve "$scratch/события.json" "$scratch/пути.json" "$scratch/структура.json"
jq -e --slurpfile paths "$scratch/пути.json" '
    length == ($paths[0]|length) and
    (to_entries|all(.value as $item |
      $item."вид" == $paths[0][.key]."вид" and
      $item."адрес"."файл" == $paths[0][.key]."файл" and
      ($item."адрес"."путь"|split("\n")[1:]) == $paths[0][.key]."родители"))
' "$scratch/структура.json" >/dev/null
jq 'map(del(."адрес"))' "$scratch/структура.json" > "$scratch/поля.json"

# В копиях полных документов соединяем соседние метки и переносим
# атрибуты на новые строки, в том числе по обе стороны от «=».
mkdir -p "$scratch/вариант/main" "$scratch/вариант/supplemental"
for file in main/root.xml main/ru.xml supplemental/plurals.xml; do
    perl -0777 -pe 's/>[ \t\r\n]+</></g;
      s{<(symbols|decimalFormats|unitLength|unit|pluralRules|pluralRule|unitPattern|alias) ([^<>]*)>}
       {my ($tag, $attrs) = ($1, $2);
        $attrs =~ s/(numberSystem|type|locales|count|source|path)=(?=")/$1 \t=\r\n /g;
        "<$tag\r\n $attrs>"}ge' "$scratch/$file" > "$scratch/вариант/$file"
done
scan "$scratch/вариант" "$scratch/вариант-события.json" main/root.xml main/ru.xml supplemental/plurals.xml
resolve "$scratch/вариант-события.json" "$scratch/пути.json" "$scratch/вариант-структура.json"
jq -e --slurpfile original "$scratch/структура.json" '
    map(del(."адрес")) == ($original[0]|map(del(."адрес"))) and
    (map(."адрес"."смещение") != ($original[0]|map(."адрес"."смещение")))
' "$scratch/вариант-структура.json" >/dev/null

# Одноимённое поле с невредимым телом перемещено под другого непосредственного родителя.
printf '%s' '<ldml><numbers><symbols
 numberSystem="latn"><defaultNumberingSystem>↑↑↑</defaultNumberingSystem></symbols></numbers></ldml>' > "$scratch/вариант/main/ru.xml"
jq 'map(select(."файл" == "main/ru.xml" and ."вид" == "система"))' "$scratch/пути.json" > "$scratch/один-путь.json"
scan "$scratch/вариант" "$scratch/смещённое-событие.json" main/ru.xml
resolve "$scratch/смещённое-событие.json" "$scratch/один-путь.json" "$scratch/смещённое-поле.json"
jq -e '. == [{"отказ":"неверный-родитель","файл":"main/ru.xml","вид":"система",
    "ожидается":["<ldml>","<numbers>"],
    "фактически":[{"смещение":45,"путь":"\n<ldml>\n<numbers>\n<symbols numberSystem=\"latn\">"}]}]' \
    "$scratch/смещённое-поле.json" >/dev/null

jq -c '.[]' "$here/вложение.json" | while IFS= read -r probe; do
    jq -jr '(" " * (."байтов-префикса" // 0)) + .xml' <<< "$probe" > "$scratch/вариант/main/ru.xml"
    status=0
    scan "$scratch/вариант" "$scratch/отказ.stdout" main/ru.xml 2> "$scratch/отказ.stderr" || status=$?
    [[ $status == 1 && ! -s "$scratch/отказ.stdout" ]]
    jq -cS 'del(.xml,."байтов-префикса") + {"файл":"main/ru.xml"}' <<< "$probe" > "$scratch/ожидаемый-отказ.json"
    jq -cS . "$scratch/отказ.stderr" | cmp - "$scratch/ожидаемый-отказ.json"
done
printf 'Проверены структурные пути, разметка без границ строк и байтовые адреса отказов.\n'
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
