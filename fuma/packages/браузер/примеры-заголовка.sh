#!/bin/bash
set -euo pipefail
dir=$(dirname "$0")
titles="$dir/заголовок.json"
jq -e 'length==20' "$titles" >/dev/null
jq -c '.[]' "$titles" | while IFS= read -r row; do
    jq -c '."вход"' <<< "$row" | jq -c --argjson series false -f "$dir/метки.jq" |
        jq -sc --argjson row "$row" '
            if length>1 or (length==0 and $row."вход"!=[]) then error("Ожидался один блок") end |
            {"вход":[0,(.[0] // [])],"ожидание":[$row."режим",$row."ожидание"]}'
done | jq -s 'if length==20 then . else error("Потерян пример заголовка") end'
