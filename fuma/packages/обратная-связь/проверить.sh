#!/bin/bash
set -euo pipefail
probe=$1
here=$(cd "$(dirname "$0")" && pwd -P)
step() {
    "$probe" исполнить --определение "$1" --вход текст |
        jq -ceS '."результат"."значение"|fromjson'
}
send() {
    jq -cn --arg link "$1" --argjson source "$2" '{"связь":$link,"выход":$source}' |
        step "$here/активация.json"
}
[[ $(send x '{}') == '{"активен":false}' ]]
for value in 0 false 137 283; do
    send x "{\"x\":{\"значение\":$value},\"лишнее\":42}" |
        jq -e --argjson v "$value" '.=={"активен":true,"вход":$v}' >/dev/null
done
# Два порядка готовности дают одно решение для каждой цели.
order="$here/../источники-состояния/порядок-двух-вкладов/переход.json"
for goal in 3 4; do
    for ready in АБ БА; do
        first=$(step "$order" <<< "{\"цель\":$goal,\"готовность\":\"$ready\",\"значение\":1,\"шаг\":\"начало\"}")
        next=$(send шаг "{\"шаг\":{\"значение\":$first}}" | jq -ce '."вход"|select(."значение"==2)')
        last=$(step "$order" <<< "$next")
        jq -en --argjson a "$first" --argjson b "$last" --argjson goal "$goal" '
            $b."значение"==$goal and ($a."шаг"+$b."шаг")== (if $goal==3 then "БА" else "АБ" end)' >/dev/null
    done
done
# Зафиксированный граф слияния можно воспроизвести без Git.
merge=9cd77060ab6aaf45e71d8983fbf3072af59e6102
parents='["bbf72cdc825275f8e07381bbd417a47cdf099384","5d49e70b47763bfbef50ebf6dd363e8958622353"]'
if [[ ${2:-} == --git ]]; then
    root=$(cd "$here/../../.." && pwd -P)
    actual=$(git -C "$root" show -s --format=%P "$merge")
    [[ $(git -C "$root" merge-base "$merge^1" "$merge^2") == 3897c39ca0cc73e70702226128c4290839b2b5a3 ]]
    jq -en --arg p "$actual" --argjson expected "$parents" '($p|split(" "))==$expected' >/dev/null
fi
record=$(jq -cn --arg id "$merge" --argjson p "$parents" '{"адрес":$id,"прочитано":$p}')
for branch in А Б; do
    send "$branch" "{\"А\":{\"значение\":$record},\"Б\":{\"значение\":$record}}" |
        jq -e --argjson r "$record" '."активен" and ."вход"==$r' >/dev/null
done
echo 'FUMA: выбор выхода, два порядка вкладов, два получателя слияния'
