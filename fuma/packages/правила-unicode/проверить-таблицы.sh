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
if [[ $# == 4 ]]; then
    graphemes="$output/входы-графем"
    normalization="$output/входы-нормализации"
    mkdir -p "$graphemes/auxiliary" "$graphemes/emoji" "$normalization"
    ln "$output/auxiliary/GraphemeBreakProperty.txt" "$graphemes/auxiliary/"
    ln "$output/emoji/emoji-data.txt" "$graphemes/emoji/"
    ln "$output/DerivedCoreProperties.txt" "$graphemes/"
    ln "$output/UnicodeData.txt" "$output/DerivedNormalizationProps.txt" "$normalization/"
    node "$here/выпустить-таблицы.mjs" "$runner" "$graphemes" графемы > "$output/таблицы-графем.json"
    node "$here/выпустить-таблицы.mjs" "$runner" "$normalization" нормализация > "$output/таблицы-нормализации.json"
    jq -e '(.ranges | keys) == ["ExtPict","GCB","InCB"] and .decomposition == [] and .composition == []' \
      "$output/таблицы-графем.json" >/dev/null
    jq -e '(.ranges | keys) == ["CCC","FCE"]' "$output/таблицы-нормализации.json" >/dev/null
    jq -acsS '.[0] * .[1]' "$output/таблицы-графем.json" "$output/таблицы-нормализации.json" \
      > "$output/таблицы.json"
else
    node "$here/выпустить-таблицы.mjs" "$runner" "$output" | jq -acS . > "$output/таблицы.json"
fi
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
