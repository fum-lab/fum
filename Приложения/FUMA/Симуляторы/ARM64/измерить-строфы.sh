#!/bin/bash
# Независимые метрики для контрольных примеров графа поворота.
set -euo pipefail
cd "$(dirname "$0")/../../../.."
font=Приложения/FUMA/Операторы/Шрифт/Ресурсы/Canada1500-Regular.ttf
catalog=fuma/packages/текстовый-буфер/картины.json
jq -er 'if map(."картина") == ["Холст","Маяк","Лиса"] and
    all(.[]; (."текст"|split("\n")|length) == 4)
    then (.[]."текст"), (.[0,2]."текст" | split("\n")[-1] | capture("^(?<prefix>.+) (?<last>[^ ]+)$") | .prefix,.last) else error("Проверьте состав строф") end' "$catalog" |
hb-shape --font-size=20480 --no-glyph-names -O json "$font" |
jq -es '
    if length != 16 or any(.[]; length == 0 or any(.[]; .g == 0))
    then error("Неполная строфа или отсутствующий глиф") else . end |
    map(map(.ax) | add / 1024 | floor) as $widths |
    if [$widths[3],$widths[11]] != [282,221] then error("Изменились ширины длинных строк") else . end |
    # Начало, направление, запас до поля, конец в границах, переполнение.
    [[0,1,340,198,false],[198,-1,340,149,false],[149,1,340,235,false],[235,-1,340,58,false],
     [0,1,340,261,false],[261,-1,340,170,false],[170,1,340,224,false],[224,-1,340,135,false],
     [0,1,340,228,false],[228,-1,340,125,false],[125,1,340,199,false],[199,-1,340,119,false],
     [242,-1,340,116,false],[18,1,340,51,false],
     [212,-1,340,218,false],[90,1,340,93,false]]
    | to_entries | map(.key as $i | .value as [$x,$dir,$room,$end,$over] |
      {"вход":{"левоеПоле":0,"правоеПоле":340,"новыйАбзац":($i<12 or $i%2==0),
         "пустаяСтрока":($i<12 and $i%4==0),"предыдущаяСправаНалево":(if $i<12 then $i%4==2 else $i%2==1 end),
         "конецСлова":$x,"ширинаСтроки":$widths[$i]},
       "ожидание":{"начало":(if $dir==1 then 0 else 340 end),"направление":$dir,"доступнаяШирина":$room,
         "конецСлова":$end,"переполнение":$over}})'
