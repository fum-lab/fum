#!/bin/bash
set -euo pipefail

if [[ $# != 3 && $# != 4 ]] || [[ $1 != /* || $2 != /* || $3 != /* || ${4:---журнал} != --журнал ]]; then
    echo 'Нужны абсолютные пути к интерпретатору, UCD.zip или FUMJRN01 и новому каталогу проверки. Для журнала добавьте --журнал.' >&2
    exit 2
fi
runner=$1
archive=$2
output=$3
here=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
if [[ $# == 4 ]]; then
    manifest="$here/../../../Приложения/FUMA/Симуляторы/ARM64/начальные-данные/manifest.json"
    perl "$here/извлечь-ucd-из-журнала.pl" "$manifest" "$archive" "$output"
else
    bash "$here/проверить.sh" "$archive" "$output"
fi
for name in свойства нормализация свёртка; do
    node "$here/графы-таблиц.mjs" "$name" | cmp - "$here/$name.json"
done
node "$here/выпустить-таблицы.mjs" "$runner" "$output" | jq -acS . > "$output/таблицы.json"
perl "$here/эталон-таблиц.pl" "$output" | jq -acS . > "$output/эталон-таблиц.json"
cmp "$output/таблицы.json" "$output/эталон-таблиц.json"
cmp "$output/таблицы.json" "$here/таблицы.json"

jq -e '
    def in_table($table; $point; $value):
      any(.ranges[$table][]; .[0] <= $point and $point <= .[1] and .[2] == $value);
    in_table("GCB";776;"Extend") and in_table("InCB";2381;"Linker") and
    in_table("ExtPict";128721;1) and in_table("CCC";769;230) and
    in_table("FCE";836;1) and
    (.decomposition | any(. == [197,null,[65,778]]) and any(. == [64257,"compat",[102,105]])) and
    (.composition | any(. == [65,778,197]) and all(.[2] != 836)) and
    (.decomposition | all(.[0] < 44032 or .[0] > 55203))
' "$output/таблицы.json" >/dev/null
jq -c '{ranges:(.ranges|map_values(length)),decomposition:(.decomposition|length),composition:(.composition|length)}' "$output/таблицы.json"
shasum -a 256 "$output/таблицы.json"
