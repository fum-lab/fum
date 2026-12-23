#!/bin/bash
set -euo pipefail
umask 077
probe=${1:?Нужен FUMStructuringOperatorMemoryProbe}
file=${2:?Нужен путь к новой записи}
case ${3-} in
    --прочитать)
        jq -er 'select(length==5 and .[0:3]==[1,1,200] and (.[3]==0 or .[3]=="title") and (.[4]|type)=="string")|.[4]' "$file"
        exit ;;
    --заголовок|--из-потока|'') ;;
    *) exit 2 ;;
esac
[[ ! -e "$file" && ! -L "$file" ]] || exit 2
dir=$(dirname "$0")
execute() {
    "$probe" исполнить --определение "$dir/$1.fuma" --вход текст |
        jq -ce '."результат"."значение"|fromjson'
}
platform=$(uname -s)
if [[ $platform == Darwin ]]; then
    root=$(cd "$dir/../../.." && pwd -P)
    image=$(mktemp "${TMPDIR:-/tmp}/fum-http.XXXXXXXX")
    trap 'unlink "$image"' EXIT
    FUMA_LLD=${FUMA_LLD:-"$HOME/Library/Android/sdk/build-tools/36.0.0/lld"} \
        bash "$root/Приложения/FUMA/Симуляторы/ARM64/проверить-поток-vz.sh" --образ-http > "$image"
fi
guest_http() {
    node "$dir/канал-ответа.mjs" "${FUMA_VZ:-$root/.fum-sdk/голая-машина-arm64/vz}" "$image" "$@"
}
response_mode=--наблюдение
if [[ ${3-} == --заголовок ]]; then response_mode=--http-title; fi
frame_response() {
    if [[ $platform == Darwin ]]; then
        guest_http "$response_mode"
    else
        jq -Rsec -f "$dir/границы.jq" | execute границы
    fi
}
extract_title() {
    if [[ $platform == Darwin ]]; then
        jq -ce '.[1]|arrays'
    else
        jq -c '.[1]' | bash "$dir/заголовок.sh" "$probe"
    fi
}
# OpenSSL передаёт байты по TLS. Ограничиваем время и объём до разбора.
if [[ ${3-} == --из-потока ]]; then
    reply=$(head -c 65537 | frame_response)
else
    if [[ $platform == Darwin ]]; then
        request=$(guest_http --запрос-http example.com /)
    else
        request=$(printf '%s' '["example.com","/"]' | execute запрос)
    fi
    jq -se 'length==1 and (.[0]|type=="string" and length>0)' <<< "$request" >/dev/null
    reply=$(printf '%s' "$request" | jq -ej '.' |
        /usr/bin/perl -e 'alarm 12; exec @ARGV or die $!' /opt/homebrew/opt/openssl@3/bin/openssl s_client \
            -quiet -verify_return_error -verify_hostname example.com -servername example.com -connect example.com:443 |
        head -c 65537 | frame_response)
fi
if [[ $platform == Darwin ]]; then
    status=$(jq -er '.[0]' <<< "$reply")
else
    status=$(printf '%s' "$reply" | jq -c '.[0]' | execute статус)
fi
if [[ ${3-} == --заголовок ]]; then
    [[ "$status" == 200 ]] || exit 1
    record=$(printf '%s' "$reply" | extract_title |
        jq -ce 'select(length==1 and (.[0]|type)=="string") | [1,1,200,"title",.[0]]')
else
    if [[ $platform == Darwin ]]; then
        answer=$(jq -ce '.[2]' <<< "$reply")
    else
        answer=$(printf '%s' "$reply" | jq -c --argjson code "$status" '[[1,1],[1,1],$code,1,0,.[1]]' | execute ответ)
    fi
    record=$(jq -ce 'select(.[0]==1)|.[1]|select(.[0:4]==[1,1,200,0] and (.[4]|type)=="string")' <<< "$answer")
fi
set -C
printf '%s\n' "$record" > "$file"
