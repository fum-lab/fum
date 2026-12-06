#!/bin/bash
set -euo pipefail

if [[ $# != 2 || $1 != /* || $2 != /* ]]; then
    echo 'Нужны абсолютные пути к ПроверкаТранслитерации и новому каталогу проверки' >&2
    exit 2
fi
runner=$1
scratch=$2
here=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
mkdir -- "$scratch"
node "$here/граф.mjs" | cmp - "$here/определение.json"
# Два граничных размера референсного профиля сверх коротких литеральных векторов.
jq '[
    .[],
    {"вход":{"длина":64,"байты":[range(64)]},
     "ожидание":{"длина":64,"байты":[range(64)],"скаляры":[range(64)|[.,.,1]]}},
    {"вход":{"длина":65,"байты":[range(65)]},
     "ожидание":{"отказ":"предел","смещение":null}}
]' "$here/случаи.json" > "$scratch/случаи.json"
jq 'map(."вход"|tojson)' "$scratch/случаи.json" > "$scratch/входы.json"
"$runner" FUMA "$here/определение.json" "$scratch/входы.json" 1 |
    jq -e '[."результаты"[] | ."наблюдение"."результат"."значение" | fromjson]' > "$scratch/ответы.json"
jq -en --slurpfile cases "$scratch/случаи.json" --slurpfile actual "$scratch/ответы.json" '
    ($cases[0] | map(."ожидание")) as $expected |
    if $expected == $actual[0] then $expected | length
    else error({"ожидалось":$expected,"получено":$actual[0]}|tojson) end
'
