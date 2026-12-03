#!/bin/bash
# Без ожидания минуты и без установки приложения.
set -euo pipefail
cd "$(dirname "$0")/../../../../macOS"
source script/собрать.sh
check() {
  local elapsed=$1 previous=$2 expected=$3 text
  text=$(fum_report fum debug "$previous" "$elapsed" 0 2>&1)
  [[ $text == *"$elapsed с"* ]]
  if [[ $expected == warn ]]; then
    [[ $text == *"Проверьте"* ]]
  else
    [[ $text != *"Проверьте"* ]]
  fi
}
check 59 да quiet
check 60 да quiet
check 61 да warn
check 61 нет quiet
# Аргументы и код ошибки Swift сохраняются, диагностика уходит в stderr.
swift() {
  [[ $# == 10 && $1 == build && $2 == --package-path && $3 == "$PWD" &&
     $4 == --scratch-path && $5 == '/нет сборки' && $6 == -c && $7 == debug &&
     $8 == --product && $9 == fum-mcp && ${10} == 'один аргумент' ]] || return 92
  echo ответ
  return 17
}
rc=0
out=$(fum_build '/нет сборки' debug fum-mcp 'один аргумент') || rc=$?
[[ $rc == 17 && $out == ответ ]]
# При наличии настоящей сборки проверяем и ветку предупреждения.
# Синтетические часы включают все объекты, длительность не является замером.
if [[ $# == 1 ]]; then
  [[ -x $1/debug/fum-mcp ]] || exit 2
  date() { echo 0; }
  swift() { SECONDS=$((SECONDS+61)); return 19; }
  rc=0
  text=$(fum_build "$1" debug fum-mcp 2>&1) || rc=$?
  [[ $rc == 19 && $text == *Проверьте* && $text == *FUMSDK_A_C* && $text == *ИсполнениеОператора* ]]
  echo 'Искусственное замедление обнаружено, цели названы, код 19 сохранён.'
fi
echo 'Порог, первая сборка, аргументы, stdout и код отказа проверены.'
