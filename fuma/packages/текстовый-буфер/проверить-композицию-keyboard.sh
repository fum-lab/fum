#!/bin/bash
set -euo pipefail

[[ $# == 1 && -x $1 ]]
probe=$1
package=$(cd "$(dirname "$0")" && pwd -P)
dictionary=$package/../правила-unicode/компоненты-keyboard.json

check() {
    local input actual expected
    input=$(jq -c --argjson base "$1" --argjson held "$2" --arg direction "$3" --argjson sample "$4" '
        {"основа":$base, "удерживается":$held, "направление":$direction,
         "знаки":(."строки" | map(select(.[0] as $sign | $sample | index($sign))
            | {key:(.[1]|join(",")), value:.[0]}) | from_entries)}
    ' "$dictionary")
    actual=$(printf '%s' "$input" | "$probe" исполнить \
        --определение "$package/композиция-keyboard.json" --вход текст |
        jq -ceS '."результат"."значение"|fromjson')
    expected=$(jq -cS . <<< "$5")
    if [[ $actual != "$expected" ]]; then
        printf 'Вход: %s\nОжидалось: %s\nПолучено: %s\n' "$input" "$expected" "$actual" >&2
        return 1
    fi
}

check '["a"]' '["e"]' '←' '["æ"]' '{"вид":"лигатура","знак":"æ","альтернатива":null}'
check '["a"]' '["a"]' '←' '["ꜳ"]' '{"вид":"лигатура","знак":"ꜳ","альтернатива":null}'
check '["b"]' '["f"]' '←' '["ɓ"]' '{"вид":"гибрид","знак":"ɓ","альтернатива":null}'
check '["a"]' '["e"]' '↖' '["æ","̈"]' '{"вид":"диакритика","знак":"̈","альтернатива":null}'
check '["b"]' '["e"]' '↙' '["̤"]' '{"вид":"диакритика","знак":"̤","альтернатива":null}'
check '["a"]' '["e"]' '→' '["æ"]' '{"вид":"нет","знак":null,"альтернатива":null}'
check '["a"]' '["z"]' '←' '[]' '{"вид":"нет","знак":null,"альтернатива":null}'
check '["s"]' '["t"]' '←' '["ﬆ","ʂ"]' '{"вид":"гибрид","знак":"ʂ","альтернатива":"ﬆ"}'
check '[]' '["a"]' '↑' '["A"]' '{"вид":"вариант","знак":"A","альтернатива":null}'
check '[]' '["fullStop"]' '↑' '[":"]' '{"вид":"вариант","знак":":","альтернатива":null}'
check '[]' '["n"]' '↗' '["ⁿ"]' '{"вид":"вариант","знак":"ⁿ","альтернатива":null}'
check '[]' '["n"]' '↘' '["ₙ"]' '{"вид":"вариант","знак":"ₙ","альтернатива":null}'
check '[]' '["lessThanSign"]' '→' '[">"]' '{"вид":"вариант","знак":">","альтернатива":null}'
printf 'Совпали 13 исходов композиции Keyboard\n'
