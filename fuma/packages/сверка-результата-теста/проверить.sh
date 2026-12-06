#!/bin/bash
set -euo pipefail

if [[ $# != 5 || ( $4 != 0 && $4 != 1 ) ]]; then
    echo 'Нужны бинарник FUMA, эталон, наблюдение, решение 0 или 1 и путь к входу сверки.' >&2
    exit 2
fi
runner=$1
expected=$2
actual=$3
decision=$4
input=$5
here=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)

if ! jq -en --slurpfile expected "$expected" --slurpfile actual "$actual" '
    if ($expected|length) == 1 and ($actual|length) == 1
    then [{"ожидание":$expected[0], "наблюдение":$actual[0]} | tojson]
    else error("нужно по одному JSON-значению")
    end' > "$input"; then
    echo 'Сверка FUMA: не удалось подготовить вход.' >&2
    exit 2
fi

if ! result=$("$runner" FUMA "$here/определение.json" "$input" 1 |
    jq -er '
        .["результаты"] | select(length == 1) | .[0] |
        .["наблюдение"]["результат"]["значение"] | fromjson | select(. == 0 or . == 1)
    '); then
    echo 'Сверка FUMA: исполнитель не вернул решение 0 или 1.' >&2
    exit 2
fi
if [[ $result != "$decision" ]]; then
    printf 'Сверка FUMA: ожидалось решение %s, получено %s. Наблюдение: %s\n' "$decision" "$result" "$actual" >&2
    if [[ $decision == 1 ]]; then
        diff -u <(jq -S . "$expected") <(jq -S . "$actual") >&2 || true
    fi
    exit 1
fi
