#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
layout=../../fuma/packages/раскладка-клавиатуры
# Ищем подряд идущие HID или подписи буквенных клавиш в том же порядке.
rows=$(jq -ce --slurpfile latin "$layout/латиница.json" --slurpfile dvorak "$layout/дворак.json" '
    ."шаги"[0]."аргументы"."граф"."переменные"[]
    | select(."имя"=="клавиши") | ."значение"[1:] | group_by(.[3])
    | [ .[] | select(length>=7) |
        (map(.[1:]) | flatten | join(",")),
        (map(.[1] | select(type=="number" and .>=4 and .<=29))
        | select(length>=7) as $ids
        | ($ids | join(",")),
          (($latin[0],$dvorak[0]) as $map
           | [$ids[] | $map."вниз"."0"[tostring]."текст"] | join("") | ascii_downcase | gsub("[^a-z]";"")))
      ] | unique | map(select(length>=7)) | select(length>=10)
' "$layout/keyboard-macos.fuma")
[[ -n $rows ]]
check_adapter() {
    local match
    match=$(jq -Rs --argjson rows "$rows" '
        (ascii_downcase | gsub("[^a-z0-9_-]+";",") | ","+.+",") as $numbers
        | ($numbers | gsub(",";"")) as $letters
        | [$rows[] as $r | select(if $r|contains(",") then $numbers|contains(","+$r+",")
                                   else $letters|contains($r) end) | $r] | length
    ' "$1") || return 2
    if [[ $match != 0 ]]; then echo "Копия раскладки FUMOS в $1" >&2; return 1; fi
}
for file in macOS/script/окно-linux.tcl iOS/Лист.swift Android/Листы/{Sheets.java,кадр.c} "$@"; do
    check_adapter "$file"
done
for sample in 'int[] row = {4,22,7,9,10,11,13,14,15,51,52};' 'let row = "asdfghjkl"' 'set row {a o e u i d h t n s}' \
    '{{57,0,8,7,4,-1},{4,7,8,4,4,0},{22,11,8,4,4,0},{7,15,8,4,4,0},{9,19,8,4,4,0},{10,23,8,4,4,0},{11,27,8,4,4,0},{13,31,8,4,4,0},{14,35,8,4,4,0},{15,39,8,4,4,0},{51,43,8,4,4,0},{52,47,8,4,4,0},{40,51,8,7,4,1}}'; do
    rc=0
    check_adapter /dev/stdin <<< "$sample" 2>/dev/null || rc=$?
    [[ $rc == 1 ]] || { echo "Не обнаружена подмена раскладки ($rc)" >&2; exit 1; }
done
echo 'PASS единая раскладка'
