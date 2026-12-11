#!/bin/bash
set -euo pipefail
umask 077

[[ $# -ge 2 && $1 == /* && -x $1 ]]
probe=$1
shift
strict=false
if [[ $1 == --строго ]]; then strict=true; shift; fi
if [[ ${1:-} == --каталог ]]; then
    [[ $# -ge 3 && $2 == /* && ! -e $2 ]]
    mkdir "$2"
    scratch=$2
    shift 2
else
    scratch=$(cd "$(mktemp -d)" && pwd -P)
fi
[[ $# -ge 1 ]]
printf 'Наблюдения: %s\n' "$scratch" >&2

# Эти пары отсутствуют в запросе модели. jq сравнивает пары лексикографически.
jq -cn --argjson strict "$strict" '
    [[0,0],[0,9],[0,4294967294],[1,0],[2147483648,1],[4294967295,0],[4294967295,4294967295]] as $v |
    $v[] as $end | $v[] as $limit |
    {"вход":{"конец":$end,"граница":$limit},
     "ожидание":(if $strict then $end < $limit else $end <= $limit end)}
' > "$scratch/пробы.jsonl"

candidate=0
for response in "$@"; do
    candidate=$((candidate + 1))
    [[ $(wc -c < "$response") -le 16384 ]]
    graph="$scratch/$candidate.json"
    jq -ce '
      def address:
        type=="array" and length==4 and .[0]=="путь" and .[1]==["переменная","вход"]
        and (.[2]=="конец" or .[2]=="граница") and (.[3]==0 or .[3]==1);
      def expression:
        type=="array" and
        (if .==["истина"] or .==["ложь"] then true
         elif .[0]=="если" and length==4 then .[1:4]|all(.[];expression)
         elif (.[0]=="меньше" or .[0]=="равно") and length==3 then .[1:3]|all(.[];address)
         else false end);
      ."выражение"|fromjson |
      if (expression and ([..|arrays]|length)<=80) then . else error("выражение вне профиля") end |
      {"схема":"fum.определение-оператора.2","идентификатор":"синтез-границы",
       "версия":1,"правила":[],"определения":[],
       "шаги":[{"идентификатор":"граница","оператор":"вычислить-JSON","аргументы":{"граф":{
         "схема":"fuma.граф-JSON.2","числа":"целые64-без-дробей","переменные":[],"результат":.
       }}}]}
    ' "$response" > "$graph"
    count=0
    while IFS= read -r row; do
        expected=$(jq -c '."ожидание"' <<< "$row")
        actual=$(jq -ce '."вход"' <<< "$row" |
            "$probe" исполнить --определение "$graph" --вход текст |
            jq -c '."результат"."значение"|fromjson')
        if [[ $actual != "$expected" ]]; then
            printf '%s: расхождение на пробе %s, получено %s\n' "$response" "$row" "$actual" >&2
            exit 1
        fi
        count=$((count + 1))
    done < "$scratch/пробы.jsonl"
    [[ $count == 49 ]]
    printf '%s: %s проверок\n' "$(basename "$response")" "$count"
done
