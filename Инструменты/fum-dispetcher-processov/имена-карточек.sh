#!/bin/bash
# Из корня FUM. Переводит штатный преобразователь LinguisticKit.
set -euo pipefail
translate=${1:?путь к преобразователю}
table=корень/диспетчер/карточки.md
names() {
  jq -ce 'map(if test("[А-Яа-яЁё]") and (test("[^А-Яа-яЁёA-Za-z0-9 -]")|not)
    then gsub("[ -]+";" ") | sub("^ ";"") | sub(" $";"")
    else error("Нужно русское название, допускаются обозначения платформ и цифры") end)' |
    "$translate" |
    jq -ce 'map(ascii_downcase | gsub(" ";"-") |
      if length<=100 and test("^[a-z0-9]+(-[a-z0-9]+)*$") then .
      else error("Недопустимое имя карточки") end) |
      if length==(unique|length) then . else error("Совпали имена карточек") end'
}
case "${2:-}" in
  имя)
    shift 2
    test "$#" -gt 0
    jq -cn --args '$ARGS.positional' -- "$@" | names |
      jq -er --argjson count "$#" 'if length==$count then .[] else error("Число переводов") end'
    ;;
  сверить)
    test "$#" -le 3
    rows=$(jq -Rsc 'split("<!-- карточки -->") |
      if length!=3 then error("Нет границ таблицы") else .[1] end |
      split("\n") | map(select(length>0)) | .[2:] |
      map(split(" | ") | if length!=3 then error("Строка таблицы") else
        {pid:.[0][2:], title:.[1], cell:.[2][0:-2]} end)' "$table")
    keys=$(jq -c 'map(.title)' <<<"$rows" | names)
    rows=$(jq -ce --argjson keys "$keys" '
      if length!=($keys|length) then error("Число переводов") else . end |
      [to_entries[] | $keys[.key] as $name | .value |
        . + {name:$name, path:(if .cell==$name then ""
          elif (.cell|startswith("["+$name+"](../../")) and (.cell|endswith("/"+$name+".json)"))
          then (.cell|split("](../../")[1][0:-1])
          else error("Имя или ссылка расходится с переводом для "+.pid) end)}] |
      if length==(map(.pid)|unique|length) and all(.[]; . as $r |
        all($keys[]; .!=$r.pid or .==$r.name)) then .
      else error("Неоднозначный номер или имя") end' <<<"$rows")
    jq -r '.[] | select(.path!="") | [.pid,.path] | @tsv' <<<"$rows" |
    while IFS=$'\t' read -r pid file; do
      [[ "$file" != /* && "/$file/" != */../* && -f "$file" ]]
      jq -e --arg pid "$pid" '."блок"."номерПроцесса"==$pid' "$file" >/dev/null
    done
    jq -es --argjson rows "$rows" --arg name "${3:-}" '
      if length!=1 then error("Ожидается одно состояние диспетчера") else .[0] end |
      [."процессы"[]|select(."блок"."вид"=="задача")] as $tasks |
      if ($tasks|map(."блок"."номерПроцесса")|sort)!=($rows|map(.pid)|sort)
        then error("Состав задач расходится с таблицей")
      elif $name=="" then {"задач":($tasks|length),"поколение":."поколение"}
      else ([$rows[]|select(.name==$name)|.pid][0] // error("Нет такой карточки")) as $pid |
        $tasks[] | select(."блок"."номерПроцесса"==$pid)
      end'
    ;;
  *) echo 'Ожидается имя НАЗВАНИЕ или сверить [ИМЯ]' >&2; exit 2 ;;
esac
