#!/bin/bash
set -euo pipefail
script=Инструменты/fum-priyom/проверить.sh
# Подменяем только сетевой адаптер в дочернем Bash.
gh() {
  if [[ "${*: -1}" == repos/fum-lab/fum/issues/*/comments* ]]; then
    case "${*: -1}" in
      repos/fum-lab/fum/issues/7/comments?*) printf "%s\n" "$comments"; return "$comment_error" ;;
      *) echo "[[]]"; return 0 ;;
    esac
  fi
  printf '%s\n' "$fixture"
  return "$network"
}
export -f gh
export fixture network
export comments="[[]]" comment_error=0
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
tmp=$(mktemp -d)
trap 'rm -f "$tmp/report-fields"; rmdir "$tmp"' EXIT
sed -n "/^- Результат /,/^- Следующий шаг /p" FUM-REPORT.md > "$tmp/report-fields"
test -s "$tmp/report-fields"
sed -n "/^- Результат /,/^- Следующий шаг /p" .github/ISSUE_TEMPLATE/fum-release.md | cmp - "$tmp/report-fields"
# Читаем заголовок из поставляемого шаблона, чтобы обнаружить расхождение с приёмщиком.
title=$(sed -n 's/^title: "\(.*\)"$/\1/p' .github/ISSUE_TEMPLATE/fum-release.md)
fixture=$(printf '[[{"number":7,"title":"%s","updated_at":"T"}]]' "$title")
expect 4 $'P0 ISSUE 7 T\nFUM P0 1'
fixture='[[{"number":7,"title":"[FUM-RELEASE] A","updated_at":"T"}],[{"number":8,"title":"[FUM-RELEASE] B","updated_at":"T","pull_request":{}}]]'
expect 4 $'P0 ISSUE 7 T\nP0 PR 8 T\nFUM P0 2'
comments='[[{"id":7807815327,"updated_at":"2026-12-17T13:41:03Z","body":"PRIVATE"}],[{"id":7807815327,"updated_at":"2026-12-18T13:41:03Z"}]]'
expect 4 $'P0 ISSUE 7 T\nP0 PR 8 T\nFUM P0 2\nCOMMENT 7 7807815327 2026-12-18T13:41:03Z'
comment_error=1
expect 2 ""
comment_error=0
comments="[]"
expect 2 ""
comments="[[]]"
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
