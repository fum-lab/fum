#!/usr/bin/env bash
set -eu
umask 077
if (( $# )); then echo 'Usage: bash report.sh' >&2; exit 2; fi
cd -P "$(dirname "$0")"
log=$(mktemp ./FUM-report-XXXXXXXX)
printf 'Log: %s\n' "$log"
uname -sm > "$log"
code=0
bash check.sh >> "$log" 2>&1 || code=$?
printf 'FUM EXIT %s\n' "$code" >> "$log"
tail -n 5 "$log"
exit "$code"
