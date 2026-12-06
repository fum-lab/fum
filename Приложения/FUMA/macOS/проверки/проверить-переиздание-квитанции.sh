#!/bin/bash
set -euo pipefail

[[ $# == 2 && $1 == /* && $2 == /* && -x $1 ]] || {
    echo 'Нужны абсолютные пути к fum и новому приватному каталогу проверки.' >&2
    exit 2
}
fum=$1
scratch=$2
here=$(cd "$(dirname "$0")" && pwd -P)
definition="$here/../Операторы/сообщения-журнала-Codex.json"
mkdir -m 700 -- "$scratch"
scratch=$(cd "$scratch" && pwd -P)
printf '%s\n' '{"type":"unknown"}' > "$scratch/вход.jsonl"
mkdir -m 700 "$scratch/потеря" "$scratch/конкуренция"
execute() {
    "$fum" --выполнить-оператор --определение "$definition" --вход "$scratch/вход.jsonl" \
        --тип-входа текст --журнал "$1" --идентификатор-запроса "$2"
}

request=$(uuidgen | tr '[:upper:]' '[:lower:]')
# Читающий конец закрывается до ответа. Оператор подтверждает запись раньше stdout.
code=0
execute "$scratch/потеря" "$request" 2>"$scratch/потеря.stderr" | : || code=$?
[[ $code == 141 || $code == 2 ]]
cp "$scratch/потеря/сегмент.fumobs" "$scratch/до"
execute "$scratch/потеря" "$request" > "$scratch/квитанция.json"
mv "$scratch/вход.jsonl" "$scratch/сохранённый-вход"
"$fum" --состояние-запроса "$request" --журнал "$scratch/потеря" |
    jq -e '."состояние" == "запись-видима"' >/dev/null
"$fum" --переиздать-квитанцию "$request" --журнал "$scratch/потеря" > "$scratch/переиздание.json"
mv "$scratch/сохранённый-вход" "$scratch/вход.jsonl"
cmp "$scratch/квитанция.json" "$scratch/переиздание.json"
cmp "$scratch/до" "$scratch/потеря/сегмент.fumobs"
jq -e --arg request "$request" '."квитанция"."описание"."идентификатор" == $request' \
    "$scratch/квитанция.json" >/dev/null

request=$(uuidgen | tr '[:upper:]' '[:lower:]')
for delivery in 1 2; do
    (code=0
    execute "$scratch/конкуренция" "$request" > "$scratch/$delivery.json" 2> "$scratch/$delivery.stderr" || code=$?
    printf '%s\n' "$code" > "$scratch/$delivery.status") &
    if [[ $delivery == 1 ]]; then first=$!; else second=$!; fi
done
wait "$first" "$second"
[[ $(cat "$scratch/1.status") == 0 || $(cat "$scratch/2.status") == 0 ]]
cp "$scratch/конкуренция/сегмент.fumobs" "$scratch/после-конкуренции"
for delivery in 1 2; do
    case "$(cat "$scratch/$delivery.status")" in
        0) ;;
        2)
            grep -F 'занят' "$scratch/$delivery.stderr" >/dev/null
            execute "$scratch/конкуренция" "$request" > "$scratch/$delivery.json"
            ;;
        *) exit 1 ;;
    esac
done
cmp "$scratch/1.json" "$scratch/2.json"
cmp "$scratch/после-конкуренции" "$scratch/конкуренция/сегмент.fumobs"
conflict() {
    local chosen_definition=$1 type=$2 code=0
    shift 2
    "$fum" --выполнить-оператор --определение "$chosen_definition" --вход "$scratch/вход.jsonl" \
        --тип-входа "$type" --журнал "$scratch/конкуренция" --идентификатор-запроса "$request" "$@" \
        > "$scratch/конфликт-ответ" 2> "$scratch/конфликт-отказ" || code=$?
    [[ $code == 2 && ! -s "$scratch/конфликт-ответ" ]]
    grep -F 'конфликтИдентификатора' "$scratch/конфликт-отказ" >/dev/null
}
{ cat "$definition"; printf '\n'; } > "$scratch/другое-определение.json"
conflict "$scratch/другое-определение.json" текст
conflict "$definition" байты
printf '%s\n' '{"источник":"","преобразование":"","ресурсы":{"граф":"","таблицы":""}}' > "$scratch/другой-профиль.json"
conflict "$definition" текст --переход-графем "$scratch/другой-профиль.json"
cmp "$scratch/после-конкуренции" "$scratch/конкуренция/сегмент.fumobs"

fresh=$(uuidgen | tr '[:upper:]' '[:lower:]')
execute "$scratch/конкуренция" "$fresh" > "$scratch/тот-же-вход.json"
jq -e --arg request "$fresh" '."квитанция"."описание"."идентификатор" == $request' "$scratch/тот-же-вход.json" >/dev/null
[[ $(wc -c < "$scratch/конкуренция/сегмент.fumobs") -gt $(wc -c < "$scratch/после-конкуренции") ]]

mkdir -m 700 "$scratch/прежний"
"$fum" --выполнить-оператор --определение "$definition" --вход "$scratch/вход.jsonl" \
    --тип-входа текст --журнал "$scratch/прежний" > "$scratch/прежний.json"
legacy=$(jq -er '."квитанция"."описание"."идентификатор"' "$scratch/прежний.json")
cp "$scratch/прежний/сегмент.fumobs" "$scratch/прежний-снимок"
"$fum" --состояние-запроса "$legacy" --журнал "$scratch/прежний" |
    jq -e '."состояние" == "прежняя-запись"' >/dev/null
code=0
"$fum" --переиздать-квитанцию "$legacy" --журнал "$scratch/прежний" \
    > "$scratch/прежний-ответ" 2> "$scratch/прежний-отказ" || code=$?
[[ $code == 2 && ! -s "$scratch/прежний-ответ" ]]
grep -F 'конфликтИдентификатора' "$scratch/прежний-отказ" >/dev/null
cmp "$scratch/прежний-снимок" "$scratch/прежний/сегмент.fumobs"
printf '%s\n' 'Потеря stdout, конкуренция и прежняя запись: при повторной доставке архив побайтно неизменен.'
