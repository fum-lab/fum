#!/bin/bash
set -euo pipefail

[[ $# == 2 && $1 == /*.app && $2 == /* && ! -e $2 ]] || exit 2
editor="$1/Contents/MacOS/fum-text-window"
[[ -x $editor ]] || exit 2
mkdir -p "$2/history"
history_dir="$2/history"
feed="$2/запрос.jsonl"

"$editor" --наблюдать-запрос-fumos-unix --история "$history_dir" > "$feed" 2> "$2/наблюдение.stderr" &
observer=$!
trap 'if [[ -n ${observer:-} ]]; then kill "$observer" 2>/dev/null || true; fi' EXIT

wait_for_feed() {
    local expression=$1 file=${2:-$feed}
    for ((attempt = 0; attempt < 50; ++attempt)); do
        if jq -se "$expression" "$file" >/dev/null 2>&1; then return; fi
        sleep 0.1
    done
    jq -se "$expression" "$file"
}

wait_for_feed 'length == 1 and .[0] == {"версия":0,"текст":""}'
"$editor" --проверить-окно-fumos-unix --история "$history_dir" |
    cmp <(printf 'FUMA:UNIX:INPUT:WINDOW:OK\n') -
wait_for_feed 'last["версия"] == 21 and last["текст"] == "A\na\n"'
jq -se 'map(.["версия"]) == [0,1,2,4,5,6,7,8,9,12,13,17,18,20,21]
    and map(.["текст"]) == ["","A","A\n","A\na","A\na4","A\na44","A\na4","A\na",
        "A\naé","A\na","A\naё","A\nazё","A\naё","A\na","A\na\n"]' "$feed" >/dev/null

wait_for_termination() {
    local outcome=0
    for ((attempt = 0; attempt < 50; ++attempt)); do
        kill -0 "$observer" 2>/dev/null || break
        sleep 0.1
    done
    if kill -0 "$observer" 2>/dev/null; then return 1; fi
    wait "$observer" || outcome=$?
    observer=
    [[ $outcome == 2 ]]
}

mv "$history_dir" "$2/архив"
wait_for_termination

"$editor" --наблюдать-запрос-fumos-unix --история "$2/архив" > "$2/текущий.jsonl" 2> "$2/повтор.stderr" &
observer=$!
wait_for_feed 'length == 1 and .[0] == {"версия":21,"текст":"A\na\n"}' "$2/текущий.jsonl"
mv "$2/архив" "$history_dir"
wait_for_termination
printf 'FUMA:UNIX:REQUEST:FEED:OK\n'
