#!/bin/bash
set -euo pipefail
probe=$1
here=$(cd "$(dirname "$0")" && pwd -P)
order="$here/../источники-состояния/порядок-двух-вкладов/переход.json"
navigation="$here/../источники-состояния/навигация.json"
scratch=${3:-}
if [[ -n $scratch ]]; then
    mkdir -- "$scratch"
    for graph in "$here/../текстовый-буфер/границы-правки.json" "$here/продолжить-журнал.json" "$here/активация.json" "$order" "$navigation"; do
        bash "$here/../../../Приложения/FUMA/Операторы/Лингвистика/Транслитерация-строки/скомпилировать.sh" \
            "$(dirname "$probe")" "$scratch/${graph##*/}" "$graph"
    done
fi
step() {
    local input expected actual
    input=$(cat)
    expected=$("$probe" исполнить --определение "$1" --вход текст <<< "$input" |
        jq -ceS '."результат"."значение"|fromjson') || return 1
    if [[ -n $scratch ]]; then
        actual=$(jq -Rsc '[.]' <<< "$input" | "$scratch/${1##*/}/граф" |
            jq -ceS 'select(length==1)|.[0]|fromjson') || return 1
        [[ $expected == "$actual" ]] || { echo "Расхождение Swift для $1: $expected / $actual" >&2; return 1; }
    fi
    printf '%s\n' "$expected"
}
# Два края основания и конец вставки в новой версии.
while read -r data expected; do
    actual=$(step "$here/../текстовый-буфер/границы-правки.json" <<< "$data")
    [[ "$actual" == "$expected" ]] || { echo "Правка: $data → $actual" >&2; exit 1; }
done <<'CASES'
[[],[]] [0,0,0]
[[],[1,2]] [0,0,2]
[[1,2],[]] [0,2,0]
[[1,1],[1,1,1]] [2,2,3]
[[1,2,3],[1,3]] [1,2,1]
[[1,2,3],[1,2,3]] [3,3,3]
[[208,176],[208,177]] [1,2,2]
[[1,2,3],[1,7,8,3]] [1,2,3]
[[1,2,3],[0,2,7]] [0,3,3]
CASES

# Состояния открытой цепи, свободного хвоста и ожидающей записи.
for example in '0 true true 0' '0 true false 19' '0 false false -1' '0 false true -2' \
    '-1 false false -1' '-1 true true -2' '7 false false 7' '7 true false -2' '7 true true -2' '-2 false false -2'; do
    read -r state input result expected <<< "$example"
    actual=$(step "$here/продолжить-журнал.json" <<EOF
{"состояние":$state,"ввод":$input,"результат":$result,"адрес":19}
EOF
    )
    [[ $actual == "$expected" ]] || { echo "Журнал: $example → $actual" >&2; exit 1; }
done

packet() {
    jq -cn --arg link "$1" --argjson source "$2" '
        {"связь":$link,"выход":($source|with_entries(.value=(.value|if type=="object" then .+{"адрес":17} else . end))),"адрес":17,"автор":"А","читатель":"Б",
         "среда":{"запись":{"А":{($link):17}},"чтение":{"Б":{($link):17}},"опубликовано":{($link):17}}}'
}
send() {
    packet "$1" "$2" | step "$here/активация.json"
}
sample=$(packet x '{"x":{"значение":137},"y":{"значение":283}}')
for change in '."выход".x."адрес"=18' 'del(."среда")' '."автор"="В"' '."читатель"="В"' '."адрес"=18' '."связь"="y"' \
    'del(."среда"."запись")' 'del(."среда"."чтение")' 'del(."среда"."опубликовано")' \
    '."среда"."запись"."А".x=16' '."среда"."чтение"."Б".x=16' '."среда"."опубликовано".x=16' \
    'del(."адрес",."среда")' 'del(."выход")|del(."среда"."чтение")'; do
    jq -c "$change" <<< "$sample" | step "$here/активация.json" |
        jq -e '.=={"активен":false}' >/dev/null || { echo "Ошибка допуска $change" >&2; exit 1; }
done
[[ $(send x '{}') == '{"активен":false}' ]]
for value in 0 false 137 283; do
    send x "{\"x\":{\"значение\":$value},\"лишнее\":42}" |
        jq -e --argjson v "$value" '.=={"активен":true,"вход":$v}' >/dev/null
done
# Внешний цикл передаёт достигнутое значение как цель следующего запуска.
rounds() {
    local goal=$1 ready=$2 first next last i
    for i in 1 2; do
        first=$(step "$order" <<< "{\"цель\":$goal,\"готовность\":\"$ready\",\"значение\":1,\"шаг\":\"начало\"}") || return 1
        next=$(send шаг "{\"шаг\":{\"значение\":$first}}" | jq -ce '."вход"|select(."значение"==2)') || return 1
        last=$(step "$order" <<< "$next") || return 1
        jq -cn --argjson a "$first" --argjson b "$last" '[$a."шаг"+$b."шаг" ,$b."значение"]' || return 1
        if [[ $i == 1 ]]; then
            goal=$(send итог "{\"итог\":{\"значение\":$last}}" | jq -ce '."вход"."значение"') || return 1
        fi
    done
}
for goal in 3 4; do
    for ready in АБ БА; do
        trace=$(rounds "$goal" "$ready")
        replay=$(rounds "$goal" "$ready")
        [[ $trace == "$replay" ]]
        jq -se --argjson goal "$goal" '
            (if $goal==3 then ["БА",3] else ["АБ",4] end) as $round |
            .==[$round,$round]' <<< "$trace" >/dev/null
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
    parents=$(jq -cn --arg p "$actual" '$p|split(" ")')
fi
record=$(jq -cn --arg id "$merge" --argjson p "$parents" '{"адрес":$id,"прочитано":$p}')
for branch in А Б; do
    send "$branch" "{\"А\":{\"значение\":$record},\"Б\":{\"значение\":$record}}" |
        jq -e --argjson r "$record" '."активен" and ."вход"==$r' >/dev/null
done
echo 'FUMA: выбор выхода, два порядка вкладов, два получателя слияния'

# Одна ревизия Git образует доступное только для чтения сечение памяти.
snapshot=$(jq -cn --argjson r "$record" '
    $r."адрес" as $m | $r."прочитано" as $p |
    {"читатель":"агент","область":"Git","ревизия":$m,"корни":{"слияние":$m},
     "узлы":{($m):{"значение":$r,"связи":{"А":$p[0],"Б":$p[1]}},
       ($p[0]):{"значение":$p[0],"связи":{}},($p[1]):{"значение":$p[1],"связи":{}}}}')
navigate() {
    jq -cn --argjson s "$snapshot" --arg pos "$1" --arg op "$2" --arg name "$3" --arg rev "${4:-$merge}" '
      {"снимок":$s,"позиция":$pos,"запрос":{"операция":$op,"имя":$name},
       "допуск":{"читатель":"агент","область":"Git","ревизия":$rev}}' | step "$navigation"
}
start=$(navigate '' перейти слияние | jq -er '."позиция"')
[[ $start == "$merge" ]]
navigate "$start" перейти А старая | jq -e '.=={"пробел":"другая-ревизия"}' >/dev/null
for index in 0 1; do
    branch=$(jq -nr --argjson i "$index" '["А","Б"][$i]')
    parent=$(navigate "$start" перейти "$branch" | jq -er '."позиция"')
    observation=$(navigate "$parent" читать '')
    payload=$(jq -cn --arg key "$branch" --argjson o "$observation" '{($key):$o}')
    for right in чтение запись; do
        packet "$branch" "$payload" | jq -c --arg right "$right" 'del(."среда"[$right])' |
            step "$here/активация.json" | jq -e '.=={"активен":false}' >/dev/null
    done
    send "$branch" "$payload" |
        jq -e --argjson p "$parents" --argjson i "$index" '."активен" and ."вход"==$p[$i]' >/dev/null
done
echo 'FUMA: навигация Git и активация по обоим родителям'
