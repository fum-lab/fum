#!/bin/bash
set -euo pipefail
probe=${1:?Нужен исполнитель FUMA}
dir=$(dirname "$0")
# Соседние блоки имеют одну общую метку для проверки закрытия title.
jq -c -f "$dir/метки.jq" | (
    state=0
    result='[]'
    while IFS= read -r block; do
        # Дочитываем поток, чтобы не скрыть ошибку адаптера.
        [[ $state != 4 ]] || continue
        reply=$(printf '[%s,%s]' "$state" "$block" |
            "$probe" исполнить --определение "$dir/заголовок.fuma" --вход текст |
            jq -ce '."результат"."значение"|fromjson')
        state=$(printf '%s' "$reply" | jq -er '.[0]|select(.==0 or .==1 or .==2 or .==3 or .==4)')
        if [[ $state == 4 ]]; then
            result=$(printf '%s' "$reply" | jq -ce '.[1]|arrays')
        fi
    done
    printf '%s\n' "$result"
)
