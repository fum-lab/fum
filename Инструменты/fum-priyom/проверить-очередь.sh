#!/bin/bash
set -euo pipefail
script=Инструменты/fum-priyom/проверить.sh
# Подменяем только сетевой адаптер в дочернем Bash.
gh() {
  printf '%s\n' "$fixture"
  return "$network"
}
export -f gh
export fixture network
expect() {
  local code=0 result
  result=$(bash "$script" --gate) || code=$?
  [[ $code == "$1" && $result == "$2" ]] || {
    echo "expected=$1 actual=$code output=$result" >&2
    exit 1
  }
}
network=0
fixture='[[]]'
expect 0 'FUM P0 0'
fixture='[[{"number":7,"title":"[FUM-RELEASE] A","updated_at":"T"}],[{"number":8,"title":"[FUM-RELEASE] B","updated_at":"T","pull_request":{}}]]'
expect 4 $'P0 ISSUE 7 T\nP0 PR 8 T\nFUM P0 2'
network=1
expect 2 ''
network=0
fixture='[]'
expect 2 ''
fixture='broken'
expect 2 ''
# Без ожидания минуты подаём вторую страницу после первой сверки.
sleep() {
  test "$1" = 60 || return 1
  fixture='[[{"number":9,"title":"[FUM-RELEASE] A","updated_at":"V"}]]'
}
export -f sleep
fixture='[[]]'
code=0
result=$(bash "$script" --wait 2) || code=$?
test "$code" = 4
test "$result" = $'FUM P0 0\nP0 ISSUE 9 V\nFUM P0 1'
echo 'FUM GATE PASS'
