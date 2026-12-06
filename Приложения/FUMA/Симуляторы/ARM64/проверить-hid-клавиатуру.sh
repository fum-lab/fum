#!/bin/bash
set -euo pipefail

[[ $# == 2 && $1 == /* && -x $1 && $2 == /* ]]
probe=$1
output=$2
source_dir=$(cd "$(dirname "$0")" && pwd -P)
packages="$source_dir/../../../../fuma/packages"
mkdir -p "$output"
definition="$output/hid-клавиатура.json"
jq -cn -f "$source_dir/граф-hid-клавиатуры.jq" > "$definition"
guest_graph="$output/hid-граф.json"
guest_fixtures="$output/hid-эталоны.S"
jq -cj '."шаги"[0]."аргументы"."граф"' "$definition" > "$guest_graph"
guest_graph_size=$(wc -c < "$guest_graph")
: > "$guest_fixtures"
fixture_count=0

execute() {
    printf '%s' "$2" | "$probe" исполнить --определение "$1" --вход текст |
        jq -ce '."результат"."значение" | fromjson'
}

empty='[0,0,0,0,0,0,0,0]'
chord='[8,0,44,13,0,0,0,0]'
rolled='[8,0,1,1,1,1,1,1]'
report_input() {
    jq -cn --argjson before "$1" --argjson after "$2" '{"прежний":$before,"текущий":$after}'
}
report() {
    execute "$definition" "$(report_input "$1" "$2")"
}

record_guest() {
    local input=$1 status=$2 expected=$3
    local input_file="$output/hid-вход-$fixture_count" answer_file="$output/hid-ответ-$fixture_count"
    printf '%s' "$input" > "$input_file"
    printf '%s' "$expected" > "$answer_file"
    {
        printf '    .quad .LhidFixtureGraph\n'
        printf '    .word %d, %d, %d, %d\n' "$guest_graph_size" "$(wc -c < "$input_file")" "$status" "$(wc -c < "$answer_file")"
        printf '    .incbin "%s"\n    .incbin "%s"\n    .balign 8\n' "$input_file" "$answer_file"
    } >> "$guest_fixtures"
    fixture_count=$((fixture_count + 1))
}

check() {
    local name=$1 before=$2 after=$3 accepted=$4 expected=$5 stored=$3 actual input answer
    if [[ $accepted == false ]]; then stored=$before; fi
    input=$(report_input "$before" "$after")
    actual=$(execute "$definition" "$input")
    answer=$(jq -cnS --argjson accepted "$accepted" --argjson expected "$expected" --argjson stored "$stored" \
        '{"принят":$accepted,"события":$expected,"отчёт":$stored}')
    [[ "$actual" == "$answer" ]] ||
        { printf 'HID: %s — %s\n' "$name" "$actual" >&2; return 1; }
    record_guest "$input" 0 "$answer"
}

chord_events='[{"клавиша":44,"фаза":"вниз","модификаторы":0},{"клавиша":227,"фаза":"вниз","модификаторы":8},{"клавиша":13,"фаза":"вниз","модификаторы":8}]'
check chord "$empty" "$chord" true "$chord_events"
check hold "$chord" "$chord" true '[]'
check reorder "$chord" '[8,0,13,44,0,0,0,0]' true '[]'
check release "$chord" "$empty" true \
    '[{"клавиша":44,"фаза":"вверх","модификаторы":8},{"клавиша":13,"фаза":"вверх","модификаторы":8},{"клавиша":227,"фаза":"вверх","модификаторы":0}]'
check left-to-right "$chord" '[128,0,44,13,0,0,0,0]' true \
    '[{"клавиша":227,"фаза":"вверх","модификаторы":8},{"клавиша":231,"фаза":"вниз","модификаторы":8}]'
check shift-space "$empty" '[2,0,44,0,0,0,0,0]' true \
    '[{"клавиша":225,"фаза":"вниз","модификаторы":1},{"клавиша":44,"фаза":"вниз","модификаторы":1}]'
check rollover "$chord" "$rolled" false '[]'
check duplicate "$empty" '[0,0,40,40,0,0,0,0]' false '[]'
if report "$empty" '[0,0,40]' > "$output/hid-недопустимый.stdout" 2> "$output/hid-недопустимый.stderr"; then
    printf 'HID: принят усечённый отчёт\n' >&2
    exit 1
fi
test ! -s "$output/hid-недопустимый.stdout"
jq -e '."код" == "диапазон-JSON"' "$output/hid-недопустимый.stderr" >/dev/null
record_guest "$(report_input "$empty" '[0,0,40]')" 1 'диапазон-JSON'

# Пропускаем события одного отчёта через тот же граф аккорда, что и редактор.
events=$(report "$empty" "$chord" | jq -ce '."события"[]')
state='{"буфер":[],"команда":0,"маска":0,"буква":0}'
inserted=''
while IFS= read -r event; do
    input=$(jq -cn --argjson state "$state" --argjson event "$event" \
        --slurpfile layout "$packages/раскладка-клавиатуры/латиница.json" \
        '{"состояние":$state,"событие":$event,"раскладка":$layout[0]}')
    result=$(execute "$packages/текстовый-буфер/аккорд-переноса-строки.json" "$input")
    state=$(jq -ce '."состояние"' <<< "$result")
    jq -e '."дальше" == []' <<< "$result" >/dev/null
    inserted+=$(jq -cj '."вставка", "!"' <<< "$result")
done <<< "$events"
[[ $inserted == $'!!\n!' ]]

# Повторяем один журнал отчётов дважды с одного снимка листа.
replay() {
    local previous=$empty current events event input result
    local state='{"листы":["Первый лист"],"лист":0,"текст":true}'
    for current in '[0,0,40,0,0,0,0,0]' '[0,0,40,0,0,0,0,0]' "$empty" '[0,0,41,0,0,0,0,0]' "$empty" '[0,0,40,0,0,0,0,0]'; do
        result=$(report "$previous" "$current")
        previous=$(jq -ce '."отчёт"' <<< "$result")
        events=$(jq -c '."события"[]' <<< "$result")
        while IFS= read -r event; do
            [[ -n "$event" ]] || continue
            input=$(jq -ce --argjson event "$event" '. + {"событие":$event}' <<< "$state")
            state=$(execute "$packages/текстовый-буфер/листы-и-холст.json" "$input")
        done <<< "$events"
        jq -cS . <<< "$state"
    done
}
replay > "$output/hid-первый-повтор.jsonl"
replay > "$output/hid-второй-повтор.jsonl"
cmp "$output/hid-первый-повтор.jsonl" "$output/hid-второй-повтор.jsonl"
jq -es 'length == 6 and .[0] == .[1] and .[3] == {"листы":["Первый лист",""],"лист":1,"текст":false}
    and .[5] == {"листы":["Первый лист","",""],"лист":2,"текст":true}' \
    "$output/hid-первый-повтор.jsonl" >/dev/null
printf '.LhidFixtureGraph:\n    .incbin "%s"\n' "$guest_graph" >> "$guest_fixtures"
printf '%s\n' "$fixture_count" > "$output/hid-эталоны.count"
printf 'FUMA HID: отчёты, перенос строки и повтор листов проверены\n'
