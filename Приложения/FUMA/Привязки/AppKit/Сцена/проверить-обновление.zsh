#!/bin/zsh
set -eu
set -o pipefail
fum=${1:?Укажите абсолютный путь к fum}
[[ "$fum" = /* && -x "$fum" && "$(sw_vers -productVersion)" = 27.3 ]] || exit 2
cd "${0:A:h}"
[[ -r обновление.jsonl ]] || { print -u2 'Нет потока обновления'; exit 1; }
# Держим один процесс. Следующую команду посылаем только после ответа.
coproc exec "$fum" --поток-нативных-вызовов
pid=$!
trap 'kill "$pid" 2>/dev/null || true; wait "$pid" 2>/dev/null || true' EXIT
integer n=0
rgba=''
while IFS= read -r request; do
  (( ++n ))
  print -rp -- "$request"
  IFS= read -r -t 15 -p reply
  value=$(jq -er --argjson pid "$pid" --arg id "view$n" '
    if ."процесс"==$pid and .id==$id and has("результат") and (has("ошибка")|not)
    then ."результат" else error("Ответ не соответствует команде") end' <<<"$reply")
  case "$n" in
    4) [[ $value == true ]] ;;
    9|10|11|12|17|18|19|20)
      byte=$(jq -er 'if type=="number" and .>=0 and .<=1 then .*255|round else error("Компонента") end' <<<"$value")
      rgba+=$(printf '%02X' "$byte")
      if (( n == 12 )); then
        [[ $rgba == FFFFFFFF ]]
        print "PID $pid, исходный фон #$rgba"
        rgba=''
      elif (( n == 20 )); then
        [[ $rgba == B8F0DBFF ]]
        print "PID $pid, новый фон #$rgba"
      fi ;;
    21) [[ $(jq -r . <<<"$value") == 'После изменения' ]] ;;
    22) [[ $value == null ]] ;;
  esac
done < обновление.jsonl
[[ $n == 22 ]]
print 'Текст и обе контрольные точки цвета совпали. Вызов перерисовки принят.'
