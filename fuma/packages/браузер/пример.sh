#!/bin/bash
set -euo pipefail
umask 077
probe=${1:?Нужен FUMStructuringOperatorMemoryProbe}
file=${2:?Нужен путь к новой записи}
graph="$(dirname "$0")/ответ.fuma"
case ${3-} in
    --прочитать)
        jq -er 'select(length==5 and .[0:4]==[1,1,200,0] and (.[4]|type)=="string")|.[4]' "$file"
        exit ;;
    '') ;;
    *) exit 2 ;;
esac
[[ ! -e "$file" && ! -L "$file" ]] || exit 2
# Однократный транспорт для публичного примера без cookies и следования перенаправлениям.
record=$(/usr/bin/curl --disable --proto '=https' --max-time 12 --max-filesize 65536 -sS -w '\n%{http_code}' https://example.com/ |
    jq -Rsc 'split("\n")|[[1,1],[1,1],(.[-1]|tonumber),1,0,.[0:-1]]' |
    "$probe" исполнить --определение "$graph" --вход текст |
    jq -ce '."результат"."значение"|fromjson|select(.[0]==1)|.[1]|select(.[0:4]==[1,1,200,0] and (.[4]|type)=="string")')
set -C
printf '%s\n' "$record" > "$file"
