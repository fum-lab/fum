#!/bin/bash
set -euo pipefail
umask 077
probe=${1:?Нужен FUMStructuringOperatorMemoryProbe}
file=${2:?Нужен путь к новой записи}
case ${3-} in
    --прочитать)
        jq -er 'select(length==5 and .[0:3]==[1,1,200] and (.[3]==0 or .[3]=="title") and (.[4]|type)=="string")|.[4]' "$file"
        exit ;;
    --заголовок|'') ;;
    *) exit 2 ;;
esac
[[ ! -e "$file" && ! -L "$file" ]] || exit 2
dir=$(dirname "$0")
execute() {
    "$probe" исполнить --определение "$dir/$1.fuma" --вход текст |
        jq -ce '."результат"."значение"|fromjson'
}
# OpenSSL передаёт байты по TLS. Ограничиваем время и объём до разбора.
reply=$(printf '%s' '["example.com","/"]' | execute запрос | jq -ej 'select(length>0)' |
    /usr/bin/perl -e 'alarm 12; exec @ARGV or die $!' /opt/homebrew/opt/openssl@3/bin/openssl s_client \
        -quiet -verify_return_error -verify_hostname example.com -servername example.com -connect example.com:443 |
    head -c 65537 | jq -Rsec -f "$dir/границы.jq" | execute границы)
status=$(printf '%s' "$reply" | jq -c '.[0]' | execute статус)
if [[ ${3-} == --заголовок ]]; then
    [[ "$status" == 200 ]] || exit 1
    record=$(printf '%s' "$reply" | jq -c '.[1]' | jq -ce -f "$dir/метки.jq" | execute заголовок |
        jq -ce 'select(length==1 and (.[0]|type)=="string") | [1,1,200,"title",.[0]]')
else
record=$(printf '%s' "$reply" | jq -c --argjson code "$status" '[[1,1],[1,1],$code,1,0,.[1]]' |
    execute ответ | jq -ce 'select(.[0]==1)|.[1]|select(.[0:4]==[1,1,200,0] and (.[4]|type)=="string")')
fi
set -C
printf '%s\n' "$record" > "$file"
