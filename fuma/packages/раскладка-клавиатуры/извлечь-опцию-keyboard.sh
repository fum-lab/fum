#!/bin/bash
set -euo pipefail

[[ $# == 1 && -r $1 ]]
# Физические позиции матрицы Keyboard в порядке строк QWERTY.
jq -e '
  [12,13,14,15,17,16,32,34,31,35,0,1,2,3,5,4,38,40,37,41,6,7,8,9,11,45,46,43,47,44,49] as $mac
  | [20,26,8,21,23,28,24,12,18,19,4,22,7,9,10,11,13,14,15,51,29,27,6,25,5,17,16,54,55,56,44] as $hid
  | ."текстовые_клавиши" as $keys
  | if ($keys|length) != ($mac|length) then error("Неполная матрица Keyboard") else
      [range($mac|length) as $i
        | ($keys[$mac[$i]|tostring]."опция") as $text
        | if ($text|type) != "string" or ($text|length) != 1
          then error("Неверный знак Option")
          else {key:($hid[$i]|tostring),value:{"операция":"вставить","текст":$text}} end]
      | from_entries
    end
' "$1"
