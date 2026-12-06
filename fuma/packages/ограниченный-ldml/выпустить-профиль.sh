#!/bin/bash
set -euo pipefail

if [[ $# != 2 || $1 != /* || ! -x $1 || $2 != /* ]]; then
    printf '%s\n' 'Нужны абсолютные пути к ПроверкаТранслитерации и новому каталогу выпуска.' >&2
    exit 2
fi
runner=$1
output=$2
here=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
check="$output/проверка"
mkdir -- "$output"
bash "$here/проверить.sh" "$runner" "$check"

# Положительный индекс берётся из фактической подписи по свежим полям.
# Маркеры наследования остаются во входе, а граф подставляет значения root.
jq -en --slurpfile fields "$check/значения.json" --slurpfile labels "$check/подписи.json" '
    $fields[0] as $input | $labels[0][0]."индекс" as $index |
    all(["система","группировка","шаблон"][];
        $input["main/ru.xml:" + .] == "↑↑↑" and
        $index[.] == $input["main/root.xml:" + .]) and
    $index."псевдоним" == $input["main/root.xml:псевдоним"] and
    $index."система" == $index."псевдоним"
' >/dev/null

jq -e '
    . as $fields |
    [
      ($fields | .["main/root.xml:группировка"] = "2"),
      ($fields | .["main/root.xml:псевдоним"] = "arab")
    ] | map({"целое":21,"десятая":null,"поля":.} | tojson)
' "$check/значения.json" > "$check/подмены-индекса.json"
"$runner" FUMA "$here/подпись.json" "$check/подмены-индекса.json" 1 |
    jq -e '[
        ."результаты"[] | ."наблюдение"."результат"."значение" | fromjson
    ] == [{"отказ":"профиль-LDML"},{"отказ":"профиль-LDML"}]' >/dev/null

# Из потока событий убирается обязательное поле. Решение принимает граф пути.
jq -e '
    [."поля"[] | select(."файл" == "main/ru.xml" and ."вид" == "система") |
        del(."ожидание", ."открытие") + {"события":[]} | tojson] |
    if length == 1 then . else error("Потерян эталон обязательного поля") end
' "$here/источники.json" > "$check/нет-поля-вход.json"
"$runner" FUMA "$here/разрешить.json" "$check/нет-поля-вход.json" 1 |
    jq -e '[
        ."результаты"[] | ."наблюдение"."результат"."значение" | fromjson
    ] == [{"отказ":"нет-поля","файл":"main/ru.xml","вид":"система",
           "ожидается":["<ldml>","<numbers>"],"фактически":[]}]' >/dev/null

for graph in лексика выбор разрешить определение подпись; do
    file="$here/$graph.json"
    digest=$(shasum -a 256 < "$file")
    jq -c --arg digest "${digest%% *}" '
      {"имя":."идентификатор","версия":."версия","sha256":$digest}
    ' "$file"
done > "$check/графы.jsonl"

jq -cSe -n --slurpfile sources "$here/источники.json" \
    --slurpfile manifest "$check/манифест.json" --slurpfile graphs "$check/графы.jsonl" \
    --slurpfile labels "$check/подписи.json" '
    $sources[0] as $source |
    { "схема":"fum.числовой-профиль-cldr.1", "версия":1,
      "локаль":"ru", "единица":"duration-hour", "длинаЕдиницы":"long",
      "происхождение":{
        "выпускCLDR":$source."версия",
        "начальныйЖурнал":$source.git,
        "ресурсы":[$manifest[0][] | select(.id >= 5 and .id <= 7) |
          {id,file,bytes,sha256,source}],
        "графы":$graphs
      },
      "индекс":$labels[0][0]."индекс" }
' > "$check/профиль.json"
mv -- "$check/профиль.json" "$output/профиль.json"
printf '%s\n' "$output/профиль.json"
