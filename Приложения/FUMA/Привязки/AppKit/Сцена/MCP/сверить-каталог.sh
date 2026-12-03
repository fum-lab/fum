#!/bin/bash
# Контроль всего доступного каталога без исполнения перечисленных операций.
set -euo pipefail
fum=${1:?Укажите путь к fum}
[[ $# -le 2 && -x "$fum" ]] || exit 2
n=$(echo '{"id":"size","операция":"каталог-функций","аргументы":{}}' |
  "$fum" --поток-нативных-вызовов |
  jq -es 'if length==1 and .[0].id=="size" then (.[0]."результат"|fromjson|."всего"|select(.>0)) else error("размер") end')
sum=$(jq -cn --argjson n "$n" 'range(0;$n;32) |
    {id:tostring,"операция":"каталог-функций","аргументы":{"начало":tostring,"эффекты":"да","отказы":"да"}}' |
  "$fum" --поток-нативных-вызовов |
  jq -cnS --argjson n "$n" '
    foreach ((inputs | {row:.}), {end:true}) as $item
      ({offset:0};
       if $item.end then
         if .offset==$n then del(.rows) else error("неполный каталог") end
       else
         ($item.row."результат"|fromjson) as $p |
         ([.offset+32,$n]|min) as $next |
         if .offset >= $n or $item.row.id != (.offset|tostring) or $p."всего" != $n
            or ($p."функции"|length) != ($next-.offset)
            or $p."далее" != (if $next==$n then null else $next end)
            or any($p."функции"[]; (."операция"|type)!="string" or (."эффекты"|type)!="object" or (."отказы"|type)!="object")
         then error("нарушена последовательность страниц")
         else {offset:$next,rows:$p."функции"} end
       end;
       .rows[]?)' | shasum -a 256 | cut -d' ' -f1)
printf '%s %s\n' "$n" "$sum"
[[ $# == 1 || $sum == "$2" ]]
