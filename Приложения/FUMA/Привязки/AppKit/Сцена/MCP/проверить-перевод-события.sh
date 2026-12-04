#!/bin/bash
set -euo pipefail

scene=${BASH_SOURCE[0]%/*}
app="$PWD/.fum-sdk/app-modules-27/debug"
build="$PWD/.fum-sdk/arm64-apple-macos27.3/проверка-перевода-события"
program="$scene/перевод-события.jsonl"

[[ "$(sw_vers -productVersion)" = 27.3 ]] || exit 2
/bin/bash "$scene/собрать-перевод-потока.sh" "$app/fum" "$app/fum-mcp" "$build/событие" --события <"$program"
/bin/bash "$scene/собрать-перевод-потока.sh" "$app/fum" "$app/fum-mcp" "$build/части/событие" --файлы --события <"$program"

run() {
    /usr/bin/perl -e 'alarm 90; exec @ARGV or die $!' "$@" <<<"$input"
}

answers() {
    run "$@" | jq -cesS 'if (map(.["процесс"])|unique|length)==1 then map(del(.["процесс"])) else error("Разные процессы") end'
}

compare() {
    local native translated split
    native=$(answers "$app/fum" --поток-нативных-вызовов --события)
    translated=$(answers "$build/событие")
    split=$(answers "$build/части/событие")
    if [[ $native != "$translated" || $native != "$split" ]]; then
        echo 'Ответы рантайма и перевода события разошлись' >&2
        return 1
    fi
    printf '%s\n' "$native"
}

for dimensions in 81,24 169,32; do
    value=${dimensions%,*}
    height=${dimensions#*,}
    input=$(jq -ce --arg value "$value" --arg height "$height" '
        if (.["событие"]["поля"] // {}) | has("высота") then .["событие"]["поля"]={"значение":$value,"высота":$height} else . end
    ' "$program")
    actual=$(compare)
    jq -e --argjson value "$value" --argjson height "$height" '
        if map(.id)==["window","circle","root","size","resize","local","scope","observe","next-root","next-result"] and
            (.[2]."результат"|fromjson)==($value|sqrt) and
            (.[3]."результат"|fromjson)==[($value|sqrt),$height] and
            (.[5]."результат"|fromjson)=="@рамкаСобытия" and
            .[6]."ошибка"=="неизвестная-ссылка" and
            (.[7]."результат"|fromjson)==[[10,20],[($value|sqrt),$height]] and
            (.[8]."результат"|fromjson)==16 and (.[9]."результат"|fromjson)==4
        then {"рамка":(.[7]."результат"|fromjson),"ответов":length} else error("Ожидалась рамка из ответов события") end
    ' <<<"$actual"
done

input=$(jq -ce 'if ((.["событие"]["поля"] // {}) | has("высота")) then .["событие"]["поля"]["высота"]="\"отказ\"" else . end' "$program")
actual=$(compare)
jq -e '
    if map(.id)==["window","circle","root","size","scope","observe","next-root","next-result"] and
        .[3]."ошибка"=="неверные-аргументы" and .[4]."ошибка"=="неизвестная-ссылка" and
        (.[5]."результат"|fromjson)==[[10,20],[40,40]] and
        (.[6]."результат"|fromjson)==16 and (.[7]."результат"|fromjson)==4
    then {"остановлено":.[3].id,"ответов":length} else error("Отказ не остановил событие") end
' <<<"$actual"

input=$(jq -ce 'if ((.["событие"]["поля"] // {}) | has("высота")) then .["событие"]["вызовы"][1]["аргументы"]["1"]="$результат:2" else . end' "$program")
reject_before_event() {
    local actual status
    if actual=$(run "$@"); then
        echo 'Принят некорректный блок события' >&2
        return 1
    else
        status=$?
    fi
    [[ $status = 2 ]]
    jq -es 'map(.id)==["window","circle"]' <<<"$actual" >/dev/null
}
reject_before_event "$app/fum" --поток-нативных-вызовов --события
reject_before_event "$build/событие"
reject_before_event "$build/части/событие"
if result=$(run "$app/fum" --перевести-вызовы-в-swift --события); then
    echo 'Транслятор принял ссылку на будущий результат' >&2
    exit 1
else
    [[ $? = 2 && -z $result ]]
fi
jq -n '{"отказ":"ссылка-на-будущий-результат","шагов-события":0}'

input=$(jq -ce 'if (.["событие"]["поля"] // {}) | has("высота")
    then .["событие"]["вызовы"][1]["операция"]="Swift.Double.squareRoot(Double)" else . end' "$program")
reject_before_event "$build/событие"
reject_before_event "$build/части/событие"
jq -n '{"отказ":"замена-сигнатуры","шагов-события":0}'
