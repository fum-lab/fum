#!/bin/bash
# Оба исполнителя читают метаданные собственного входного файла и заведомо отсутствующего потомка.
set -euo pipefail
runtime=${1:?Нужен путь к fum}
compiled=${2:?Нужен путь к переводу}
shift 2
dir=$(cd "$(dirname "$0")" && pwd -P)
file="$dir/проверка.jsonl"
test -f "$file" && test ! -L "$file" || exit 1
size=$(wc -c < "$file")

run(){
  local mode=$1 path=$file
  shift
  if [[ $mode == missing ]]; then path="$file/missing"; fi
  jq -c --arg path "$path" '
    if .id=="402" then
      .["аргументы"]["1"]=($path|tojson) | .["аргументы"]["2"]="@notDirectory"
    elif .id=="408" or .id=="409" then del(.["аргументы"]["сохранить"])
    else . end' "$file" |
    "$@" |
    jq -cseS --slurpfile expected "$dir/ожидание.jsonl" --arg mode "$mode" --arg size "$size" --arg name "${file##*/}" '
      def answer:
        if .id=="405" or .id=="412" then {id,"результат":"false"}
        elif .id=="406" then {id,"результат":"true"}
        elif .id=="408" then {id,"результат":($size|tonumber|tostring)}
        elif .id=="409" then {id,"результат":($name|tojson)}
        else . end;
      def absent:
        if .id=="403" or .id=="404" or .id=="411" then {id,"ошибка":"ошибка-api"}
        elif ((.id|tonumber)>=405 and (.id|tonumber)<=409) or .id=="412" then {id,"ошибка":"неизвестная-ссылка"}
        else . end;
      def checkError:
        if .id=="403" or .id=="404" or .id=="411" then
          if (.["сбой"]["домен"] | type=="string" and length>0) and (.["сбой"]["код"] | type=="number")
          then del(.["сбой"]) else error("Нет причины отказа API") end
        else . end;
      map(del(.["процесс"])) |
      if length!=412 then error("Неполный поток")
      elif $mode=="file" and .==($expected|map(answer)) then .
      elif $mode=="missing" and map(checkError)==($expected|map(absent)) then .
      else error("Расхождение при проверке файла " + $mode) end'
}

for mode in file missing; do
  a=$(run "$mode" "$@" "$runtime" --поток-нативных-вызовов)
  b=$(run "$mode" "$@" "$compiled")
  [[ $a == "$b" ]] || { echo "Различаются ответы исполнителей $mode" >&2; exit 1; }
  echo "Foundation/Portable $mode OK"
done
