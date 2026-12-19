#!/bin/bash
set -euo pipefail
swift build --product fum-priyom >&2
bin="$(swift build --show-bin-path)/fum-priyom"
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
