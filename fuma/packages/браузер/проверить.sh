#!/bin/bash
set -euo pipefail
probe=${1:?Нужен FUMStructuringOperatorMemoryProbe}
graph="$(dirname "$0")/ответ.fuma"
run() {
    printf '%s' "$1" | "$probe" исполнить --определение "$graph" --вход текст |
        jq -ce '."результат"."значение"|fromjson'
}
check() {
    local actual
    actual=$(run "$1")
    [[ "$actual" == "$2" ]] || { echo "$actual != $2" >&2; exit 1; }
}
check '[[3,8],[3,7],200,1,0,["old"]]' '[0,[]]'
check '[[3,8],[2,8],200,1,0,["other"]]' '[0,[]]'
check '[[3,8],[3,8],200,0,99,["off"]]' '[1,[]]'
check '[[3,8],[3,8],200,1,1,["a","б"]]' '[1,[3,8,200,1,"б"]]'
check '[[3,8],[3,8],200,1,2,["a","б"]]' '[1,[]]'
check '[[3,8],[3,8],302,1,0,["hidden"]]' '[2,[]]'
check '[[3,8],[3,8],404,1,0,["hidden"]]' '[3,[]]'
check '[[3,8],[3,8],304,1,0,[]]' '[3,[]]'
echo 'Сеть FUMA 8/8'

graph="$(dirname "$0")/запрос.fuma"
check '["example.com","/"]' '"GET / HTTP/1.0\r\nHost: example.com\r\nAccept-Encoding: identity\r\nConnection: close\r\n\r\n"'
check '["example.com","/\r\nExtra: x"]' '""'
check '["localhost","/"]' '""'
graph="$(dirname "$0")/статус.fuma"
check '"HTTP/1.0 200 OK"' 200
check '"HTTP/1.1 302 Found"' 302
check '"HTTP/1.1 404 "' 404
for bad in 'HTTP/1.1 2' 'HTTP/1.2 200 OK' 'HTTP/1.1 2000 OK' 'HTTP/1.1 099 x' 'HTTP/1.1 600 x' 'HTTP/1.1 2a0 x' 'NOTP/1.1 200 OK'; do
    if run "\"$bad\"" >/dev/null 2>&1; then echo "Принят $bad" >&2; exit 1; fi
done
echo 'HTTP FUMA 13/13'

frame="$(dirname "$0")/границы.jq"
decode() {
    printf '%b' "$1" | jq -Rsec -f "$frame"
}
[[ $(decode 'HTTP/1.1 200 OK\r\nContent-Length: 2\r\n\r\nё') == '["HTTP/1.1 200 OK",["ё"]]' ]] || exit 1
for bad in 'Content-Length: 3' 'Content-Length: 1' 'Content-Length: 2\r\nContent-Length: 2' 'Content-Length: 2x' 'Transfer-Encoding: chunked' 'CONTENT-encoding: gzip' ' bad'; do
    if decode "HTTP/1.1 200 OK\r\n$bad\r\n\r\nё" >/dev/null 2>&1; then exit 1; fi
done
if decode 'HTTP/1.1 200 OK\r\n' >/dev/null 2>&1; then exit 1; fi
echo 'Границы HTTP 9/9'
