#!/bin/bash
set -euo pipefail
swift build --product fum-priyom >&2
bin="$(swift build --show-bin-path)/fum-priyom"
check_stop_binding() {
  local ref rc
  [[ -n "$1" && -d "$2" && -f "$3" ]] || return 2
  ref=$(git -C "$2" symbolic-ref -q HEAD) || {
    rc=$?
    [[ $rc == 1 ]] || return 2
    ref=DETACHED
  }
  "$bin" --stop-binding "$1" "$(cd -P "$2" && pwd)" "$ref" < "$3"
}
if [[ ${1:-} == --stop-binding ]]; then
  [[ $# == 4 ]] || exit 2
  check_stop_binding "$2" "$3" "$4"
  exit 0
fi
if [[ ${1:-} == --gate && -n ${FUM_STOP_PROFILE:-} ]]; then
  check_stop_binding "${CODEX_THREAD_ID:-}" "$PWD" "$FUM_STOP_PROFILE" >&2 ||
    echo 'FUM STOP: проверьте привязку вручную. Сверка P0 продолжается.' >&2
fi
if [[ $# == 0 || ($# == 1 && $1 == --gate) || ${1:-} == --wait ]]; then
  remaining=1
  if [[ ${1:-} == --wait ]]; then
    [[ $# == 2 && $2 =~ ^([1-9]|[1-5][0-9]|60)$ ]] || exit 2
    remaining=$2
  fi
  while :; do
    # Не выдаём частичную страницу при сетевом отказе.
    result=$(gh api --hostname github.com --paginate --slurp 'repos/fum-lab/fum/issues?state=open&per_page=100&sort=created&direction=asc' | "$bin") || exit 2
    # До завершения всех запросов не публикуем частичную сверку.
    while read -r priority kind number stamp; do
      [[ $priority == P0 ]] || continue
      [[ $number =~ ^[1-9][0-9]*$ ]] || exit 2
      rows=$(gh api --hostname github.com --paginate --slurp "repos/fum-lab/fum/issues/$number/comments?per_page=100" < /dev/null | "$bin" --comments "$number") || exit 2
      if [[ -n $rows ]]; then result+=$'\n'"$rows"; fi
    done <<< "$result"
    printf '%s\n' "$result"
    if [[ ${1:-} != "" && $result != 'FUM P0 0' ]]; then exit 4; fi
    remaining=$((remaining - 1))
    if [[ $remaining == 0 ]]; then break; fi
    sleep 60
  done
else
  [[ ($# == 1 || $# == 3) && $1 =~ ^[1-9][0-9]*$ ]] || exit 2
  gh pr view "$1" --repo github.com/fum-lab/fum --json number,state,baseRefName,baseRefOid,headRefOid,isDraft,mergeStateStatus,reviewDecision,statusCheckRollup | "$bin" "$@"
fi
