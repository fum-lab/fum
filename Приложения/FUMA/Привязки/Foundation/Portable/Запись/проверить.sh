#!/bin/bash
# Третий аргумент задаёт новый каталог стенда. Существующие ресурсы не принимаются.
set -euo pipefail
runtime=${1:?Нужен путь к fum}
compiled=${2:?Нужен путь к переводу}
work=${3:?Нужен новый каталог в области сборки}
shift 3
dir=$(cd "$(dirname "$0")" && pwd -P)
umask 077
mkdir "$work"
file=$(cd "$work" && pwd -P)/Проба.txt
( set -C; printf 'FUMA\n' > "$file" )
export TZ=UTC
case $(uname -s) in
  Darwin) info(){ stat -f '%d:%i:%l %m' "$file"; } ;;
  Linux)  info(){ stat -c '%d:%i:%h %Y' "$file"; } ;;
  *) exit 2 ;;
esac
initial=$(info)
identity=${initial% *}
owned(){
  [[ -f $file && ! -L $file && $identity == *:1 ]] || return 1
  local now
  now=$(info) || return 1
  [[ ${now% *} == "$identity" ]]
}
verify(){
  owned && [[ $(info) == "$identity $1" ]] && printf 'FUMA\n' | cmp "$file" -
}
# Date в JSON отсчитывает секунды от 2001-01-01 UTC. stat отсчитывает их от 1970 года.
baseline(){
  owned && touch -c -m -t 200101020000.00 "$file" && verify 978393600
}
baseline
restore(){
  local rc=$?
  trap - EXIT
  if ! baseline; then
    echo "Не удалось восстановить метку или проверить файл стенда" >&2
    exit 3
  fi
  echo "Foundation/Запись restored" >&2
  exit "$rc"
}
trap restore EXIT
trap 'exit 129' HUP
trap 'exit 130' INT
trap 'exit 143' TERM

run(){
  local mode=$1 path=$file
  shift
  if [[ $mode == missing ]]; then path="$file/missing"; fi
  jq -c --arg path "$path" --arg mode "$mode" '
    if .id=="4" or .id=="10" then .["аргументы"]["1"]=($path|tojson)
    elif .id=="8" and $mode=="restore" then .["аргументы"]["2"]="86400"
    else . end' "$dir/проверка.jsonl" |
    "$@" |
    jq -cseS --arg mode "$mode" --slurpfile expected "$dir/ожидание.jsonl" '
      def expected:
        if $mode=="restore" then
          if .id=="6" then .["результат"]="0"
          elif .id=="13" then .["результат"]="86400" else . end
        elif $mode=="missing" then
          if .id=="5" or .id=="9" or .id=="12" then {id,"ошибка":"ошибка-api"}
          elif .id=="6" or .id=="13" then {id,"ошибка":"неизвестная-ссылка"}
          else . end
        else . end;
      def checked:
        if $mode=="missing" and (.id=="5" or .id=="9" or .id=="12") then
          if (.["сбой"]["домен"] | type=="string" and length>0) and (.["сбой"]["код"] | type=="number")
          then del(.["сбой"]) else error("Нет причины отказа API") end
        else . end;
      map(del(."процесс")) |
      if length==13 and map(checked)==($expected|map(expected)) then .
      else error("Расхождение при проверке записи " + $mode) end'
}

exercise(){
  local mode
  verify 978393600
  for mode in change restore missing; do
    run "$mode" "$@"
    if [[ $mode == change ]]; then verify 978307200; else verify 978393600; fi
  done
}
a=$(set -e; exercise "$@" "$runtime" --поток-нативных-вызовов)
b=$(set -e; exercise "$@" "$compiled")
[[ $a == "$b" ]] || { echo "Ответы исполнителей различаются" >&2; exit 1; }
trap - EXIT HUP INT TERM
echo "Foundation/Запись change restore missing OK"
