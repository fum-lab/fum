#!/bin/bash
set -euo pipefail
umask 077

[[ $# == 3 && $1 == /* && $2 == /* && -x $1 && -x $2 && -d $3 ]]
probe=$1
runner=$2
responses=$(cd "$3" && pwd -P)
package=$(cd "$(dirname "$0")" && pwd -P)
root=$(git -C "$package" rev-parse --show-toplevel)
scratch=$(cd "$(mktemp -d)" && pwd -P)
printf 'Материалы серии: %s\n' "$scratch" >&2

serial=0
for task in границы строгой-границы; do
    flags=()
    strict=false
    if [[ $task == строгой-границы ]]; then flags=(--строго); strict=true; fi
    for model in gpt-6.2-sol gpt-6.2-astra; do
        serial=$((serial + 1))
        name="$task-$model"
        work="$scratch/$name"
        mkdir "$work"
        bash "$package/сверить-синтез-границы.sh" "$probe" ${flags[@]+"${flags[@]}"} \
            --каталог "$work/проверка" "$responses/$name.json" >&2
        graph="$work/проверка/1.json"
        jq -ce '."шаги"[0]."аргументы"."граф"."результат"=["истина"]' "$graph" > "$work/неверное.json"
        first=false
        if ((serial % 2)); then first=true; fi
        jq -cnS --argjson strict "$strict" --argjson first "$first" \
            --rawfile plan "$root/fuma/packages/история-версий/переход.json" \
            --rawfile wrong "$work/неверное.json" --rawfile proposed "$graph" '
            def case($end; $limit; $answer):
              {"вход":({"конец":$end,"граница":$limit}|tojson),"ожидание":($answer|tojson)};
            {"план":($plan|@base64), "исходники":([$wrong,$proposed]|map(@base64)),
             "разрешённоеИмя":"синтез-границы","архивПервым":$first,
             "пробы":[case([2,0];[1,4294967295];false),
                      case([2,7];[2,7];($strict|not)),
                      case([2,6];[2,7];true)]}
        ' > "$work/запрос.json"
        "$runner" "$work" --сравнить-библиотеку < "$work/запрос.json" > "$work/замер.json"
        jq -ce --arg task "$task" --arg model "$model" '.[] | . + {"задача":$task,"модель":$model}' "$work/замер.json"
    done
done
