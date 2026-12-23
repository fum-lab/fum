#!/bin/bash
set -euo pipefail
frame="$(dirname "$0")/границы.jq"
sample() {
    printf '%b' "$1" | jq -Rsec -f "$frame" |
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
} | jq -se 'if length==20 and (map(select(has("отказ")))|length)==15 then . else error("Потерян пример HTTP") end'
