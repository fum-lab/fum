#!/bin/bash
set -euo pipefail
swift build --product fum-priyom >&2
bin="$(swift build --show-bin-path)/fum-priyom"
if [[ $# == 0 ]]; then
  gh api --hostname github.com --paginate --slurp 'repos/fum-lab/fum/issues?state=open&per_page=100&sort=created&direction=asc' | "$bin"
else
  [[ ($# == 1 || $# == 3) && $1 =~ ^[1-9][0-9]*$ ]] || exit 2
  gh pr view "$1" --repo github.com/fum-lab/fum --json number,state,baseRefName,baseRefOid,headRefOid,isDraft,mergeStateStatus,reviewDecision,statusCheckRollup | "$bin" "$@"
fi
