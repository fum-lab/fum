#!/bin/bash
set -euo pipefail
probe=${1:?Нужен исполнитель FUMA}
runner=$(dirname "$0")/заголовок.sh
pages=$(jq -cn '[range(0;20) | ["<title>page &amp; "+tostring+"</title>"]]')
rows=$(printf '%s' "$pages" | jq -c '.[]')
expected=$(jq -cn 'range(0;20) | ["page & "+tostring]')
single() {
    while IFS= read -r row; do
        printf '%s' "$row" | bash "$runner" "$probe" || return 1
    done <<< "$rows"
}
batch() {
    printf '%s' "$pages" | bash "$runner" "$probe" --серия
}
TIMEFORMAT='%3R'
for run in 1 2 3; do
    for mode in single batch; do
        printf '%s %s ' "$run" "$mode" >&2
        actual=$(time "$mode")
        [[ "$actual" == "$expected" ]] || exit 1
    done
done
