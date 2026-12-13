#!/bin/bash
set -euo pipefail
dir=$1
[[ $dir == /* && -x "$dir/развить-журнал.json/граф" ]]
out=$(mktemp -d "$dir/замер.XXXXXXXX")
for mode in деревья ссылки; do
    input="$dir/$mode.json"
    jq -ce '[range(2048) as $i | tojson]' "$input" > "$out/$mode.in"
    /usr/bin/time -p sh -c 'echo $$ > "$1"; exec "$2"' sh "$out/$mode.pid" "$dir/развить-журнал.json/граф" \
        < "$out/$mode.in" > "$out/$mode.out" 2> "$out/$mode.time" &
    task=$!
    while [[ ! -s "$out/$mode.pid" ]] && kill -0 "$task" 2>/dev/null; do sleep 0.01; done
    child=$(cat "$out/$mode.pid")
    while ps -p "$child" -o vsz=,rss= >> "$out/$mode.samples"; do sleep 0.02; done
    wait "$task"
    jq -e --slurpfile v "$input" 'length==2048 and all(.[];fromjson==$v[0]."кандидат")' "$out/$mode.out" >/dev/null
    printf '%s %s bytes ' "$mode" "$(wc -c < "$out/$mode.in")"
    awk '$1>v{v=$1} $2>r{r=$2} END{if(!r) exit 1; print "VSZ_KiB",v,"RSS_KiB",r,"samples",NR}' "$out/$mode.samples"
    cat "$out/$mode.time"
done
