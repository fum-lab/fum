#!/bin/bash
set -euo pipefail
probe=$1
graph="$(dirname "$0")/переход.json"
step() {
    "$probe" исполнить --определение "$graph" --вход текст |
        jq -ce '."результат"."значение"|fromjson'
}
for goal in 3 4; do
    for order in АБ БА; do
        initial=$(jq -cn --argjson goal "$goal" --arg order "$order" '{"цель":$goal,"готовность":$order,"значение":1,"шаг":"начало"}')
        first=$(step <<< "$initial")
        last=$(step <<< "$first")
        [[ $(jq -r '."значение"' <<< "$first") == 2 ]]
        actual=$(jq -r '."шаг"' <<< "$first")$(jq -r '."шаг"' <<< "$last")
        [[ $goal == 3 && $actual == БА || $goal == 4 && $actual == АБ ]]
        [[ $(jq -r '."значение"' <<< "$last") == "$goal" ]]
        for field in значение шаг; do
            altered=$(jq -c --arg field "$field" 'if $field=="значение" then ."значение"=7 else ."шаг"="?" end' <<< "$first")
            step <<< "$altered" | jq -e '."шаг"=="сверка"' >/dev/null
        done
        echo "$goal $order → $actual"
    done
done
