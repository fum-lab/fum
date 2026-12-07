#!/bin/bash
set -euo pipefail

[[ $# == 1 && -x $1 ]]
probe=$1
package=$(cd "$(dirname "$0")" && pwd -P)
empty='{"основа":null,"преобразование":false}'
base='{"основа":4,"преобразование":false}'
active='{"основа":4,"преобразование":true}'
state=$empty
last=null

step() {
    local event expected actual
    event=$(jq -cn --argjson state "$state" --argjson key "$1" --arg phase "$2"         --argjson modifiers "$3" --argjson typed "$4" --argjson last "$last" '
        {"состояние":$state,"событие":{"клавиша":$key,"фаза":$phase,"модификаторы":$modifiers},"введённая-основа":$typed,"последнее-направление":$last}
    ')
    expected=$(jq -cSn --arg route "$5" --argjson direction "$6" --argjson state "$7" '
        {"маршрут":$route,"направление":$direction,"состояние":$state}
    ')
    actual=$(printf '%s' "$event" |
        "$probe" исполнить --определение "$package/маршрут-command-keyboard.json" --вход текст |
        jq -ceS '."результат"."значение"|fromjson')
    [[ $actual == "$expected" ]] || {
        printf 'Вход: %s
Ожидалось: %s
Получено: %s
' "$event" "$expected" "$actual" >&2
        return 1
    }
    state=$7
}

# Command перед основой проходит редактору. J остаётся запросом LEAP.
step 227 вниз 8 null редактор null "$empty"
step 13 вниз 8 null редактор null "$empty"
step 13 вверх 8 null редактор null "$empty"
step 227 вверх 0 null редактор null "$empty"
# Если основа уже печатается, последующий Command начинает преобразование.
step 4 вниз 0 4 редактор null "$base"
step 231 вниз 8 null Keyboard null "$active"
step 13 вниз 8 null Keyboard '"←"' "$active"
step 13 вверх 8 null Keyboard null "$active"
step 227 вниз 8 null Keyboard null "$active"
step 231 вверх 8 null Keyboard null "$active"
step 6 вниз 8 null Keyboard '"↓"' "$active"
step 227 вверх 0 null Keyboard null "$empty"
step 4 вниз 0 4 редактор null "$base"
step 227 вниз 8 null Keyboard null "$active"
step 0 потеря-фокуса 0 null редактор null "$empty"
step 4 вниз 0 4 редактор null "$base"
step 4 вверх 0 null редактор null "$empty"
step 231 вниз 8 null редактор null "$empty"
# После отпускания основы удерживаемый Command снова передаёт J редактору.
step 231 вверх 0 null редактор null "$empty"
step 4 вниз 0 4 редактор null "$base"
step 231 вниз 8 null Keyboard null "$active"
step 4 вверх 8 null Keyboard null "$empty"
step 13 вниз 8 null редактор null "$empty"
step 231 вверх 0 null редактор null "$empty"
# Второй физический указатель того же направления повторно вводит результат.
step 4 вниз 0 4 редактор null "$base"
step 227 вниз 8 null Keyboard null "$active"
step 8 вниз 8 null Keyboard '"↑"' "$active"
last='"↑"'
step 12 вниз 8 null Keyboard '"повтор"' "$active"
step 13 вниз 8 null Keyboard '"←"' "$active"
step 227 вверх 0 null Keyboard null "$empty"
printf 'Совпали 30 переходов Command и Keyboard
'
