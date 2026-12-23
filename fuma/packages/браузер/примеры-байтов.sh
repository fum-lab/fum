#!/bin/bash
set -euo pipefail
sample() {
    printf '%b' "$1" | od -An -v -tu1 |
        jq -Rsnc --argjson expected "$2" --argjson step "$3" '
            [inputs|scan("[0-9]+")|tonumber] as $bytes |
            {"байтыСеанса":true,"вход":[0,4,[range(0;$bytes|length;$step) as $i | $bytes[$i:$i+$step]]],"ожидание":$expected}'
}
ok='1\n[["title","ё😀"],["/title",""]]\nnull\ntrue\n'
answer='[true,[[4,["ё😀"]]]]'
partial='[false,[[4,["ё😀"]]]]'
{
    for step in 1 2 3 7 128; do sample "$ok" "$answer" "$step"; done
    sample "" '[true,[]]' 1
    sample "$ok"'1\nnull\ntrue\n' '[true,[[4,["ё😀"]],[0,[]]]]' 5
    sample '+01\n [ [ "title", "\\u0451\\ud83d\\ude00" ], ["/title",""] ] \nnull\ntrue\n' "$answer" 1
    sample '1\n[["title","a\\n\\t\\/b"],["/title",""]]\nnull\ntrue\n' '[true,[[4,["a\n\t/b"]]]]' 2
    for bad in '1\nnull\ntru' '1\nnull\ntrue' '1\nnull\n true\n' '1\nnull\n\ntrue\n' \
        '1\n[["title","\\ud800"]]\nnull\ntrue\n' '1\n[["title","\\udfff"]]\nnull\ntrue\n' \
        '1\n[["title","\0300\0200"]]\nnull\ntrue\n' '1\n[["title","\0360\0237"]]\nnull\ntrue\n' \
        '1\n[["title","bad"],]\nnull\ntrue\n' '2\nnull\ninvalid\nnull\ntrue\n'; do
        sample "$ok$bad" "$partial" 3
    done
} | jq -s .
