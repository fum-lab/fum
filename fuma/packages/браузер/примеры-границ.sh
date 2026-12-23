#!/bin/bash
set -euo pipefail
frame="$(dirname "$0")/границы.jq"
filter=(-f "$frame")
if [[ ${1-} == --байты ]]; then filter=(.); fi
sample() {
    printf '%b' "$1" | jq -Rsec "${filter[@]}" |
        jq -ce --argjson result "$2" '{"вход":.} + (if $result==null then {"отказ":"диапазон-JSON"} else {"ожидание":$result} end)'
}
{
    sample 'HTTP/1.1 200 OK\r\nContent-Length: 2\r\n\r\nё' '["HTTP/1.1 200 OK",["ё"]]'
    for bad in 'Content-Length: 3' 'Content-Length: 1' 'Content-Length: 2\r\nContent-Length: 2' 'Content-Length: 2x' 'Transfer-Encoding: chunked' 'CONTENT-encoding: gzip' ' bad'; do
        sample "HTTP/1.1 200 OK\r\n$bad\r\n\r\nё" null
    done
    for field in 'Content-Length: 0002' 'X-Test: ok'; do
        sample "HTTP/1.0 200 OK\r\n$field\r\n\r\nё" '["HTTP/1.0 200 OK",["ё"]]'
    done
    sample 'HTTP/1.0 200 OK\r\nContent-Length: 2\n\r\n\r\nё' null
    prefix='HTTP/1.0 200 OK\r\n\r\n'
    printf -v body '%065517d' 0
    sample "$prefix$body" "[\"HTTP/1.0 200 OK\",[\"$body\"]]"
    sample "${prefix}${body}0" null
    sample 'HTTP/1.1 200 OK\r\nCoNtEnT-LeNgTh:\t002 \t\r\nX-Note: Transfer-Encoding: chunked\r\n\r\nё' '["HTTP/1.1 200 OK",["ё"]]'
    for field in 'Content-Length: 2\r\ncOnTeNt-Length:\t02' 'Content-length: +2' 'Content-Length : 2' 'X-Test: a\001b' 'Transfer-Encoding:' 'Content-Encoding:'; do
        sample "HTTP/1.1 200 OK\r\n$field\r\n\r\nё" null
    done
    sample 'HTTP/1.1 200 OK\r\nContent-Length: 13\r\n\r\nAё€🙂\r\n\n' '["HTTP/1.1 200 OK",["Aё€🙂\r","",""]]'
    sample 'HTTP/1.1 200 OK\r\nContent-Length: 7\r\n\r\nAё€🙂\r\n\n' null
    sample 'HTTP/1.1 200 OK\r\nContent-Length: 0\r\n\r\n' '["HTTP/1.1 200 OK",[]]'
    for bad in ': x' 'X-Test' 'X_1: x' 'Content-Length: 0 2' 'Content-Length: 2:' 'Content-Length:\t ' 'Content-Length: ２' 'X-Test: a\177'; do
        sample "HTTP/1.1 200 OK\r\n$bad\r\n\r\nё" null
    done
    sample 'HTTP/1.1 200 OK\r\nX-1: а:б\r\nContent-Length:\t00013 \r\n\r\n1234567890123' '["HTTP/1.1 200 OK",["1234567890123"]]'
    sample 'HTTP/1.1 200 OK\r\nContent-Length: 000\r\n\r\n' '["HTTP/1.1 200 OK",[]]'
    sample 'HTTP/1.1 200 OK\r\nX-Test: 🙂\r\nContent-Length: 6\r\n\r\na\r\n\r\nb' '["HTTP/1.1 200 OK",["a\r","\r","b"]]'
    for bad in '' 'HTTP/1.1 200 OK\r\n' 'HTTP/1.1 200 OK\r\n\r' 'HTTP/1.1 200 OK\n\nbody' 'HTTP/1.1 200 OK\n\r\nbody' 'HTTP/1.1 200 OK\r\nX: a\n\r\nbody' '\r\n\r\nbody'; do
        sample "$bad" null
    done
    sample 'HTTP/1.1 200 OK\r\nContent-Length: 1\r\n\r\n\r' '["HTTP/1.1 200 OK",["\r"]]'
    sample 'HTTP/1.1 200 OK\r\nContent-Length: 3\r\n\r\n\n\r\n' '["HTTP/1.1 200 OK",["","\r",""]]'
} | jq -se 'if length==43 and (map(select(has("отказ")))|length)==31 then . else error("Потерян пример HTTP") end'
