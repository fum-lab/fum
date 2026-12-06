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
printf '%s\n' 'Потеря stdout и конкуренция: та же квитанция, архив побайтно неизменен.'
