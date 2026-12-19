#!/bin/bash
set -euo pipefail
[[ $# == 2 && -x $1 && -x $2 ]] || exit 2
graph="$(dirname "$0")/внутренние-часы.fuma"
source "$(dirname "$0")/сверить-шаг.sh.inc"
count=0
for n in 1 2 3 4 5 6 8; do
    periods=(1 2 3 4 6 8)
    if ((n == 8)); then periods+=(16); fi
    for m in "${periods[@]}"; do
        for mode in 0 1; do
            # Первый одновременный возврат позиции и показания часов.
            a=$n
            b=$m
            while ((b)); do rest=$((a%b)); a=$b; b=$rest; done
            turns=$((mode ? m : m/a))
            start="[$n,$m,$mode,0,0,0]"
            other="[$n,$m,$mode,0,1,0]"
            state=$start
            for ((tick=1;tick<=n*turns;tick++)); do
                state=$(step "$state" "$1" "$2")
                if [[ $state == "$start" || $state == "$other" ]]; then break; fi
            done
            expected=$start
            if ((turns%2)); then expected=$other; fi
            [[ $tick == "$((n*turns))" && $state == "$expected" ]] || {
                echo "Расхождение $start на шаге $tick, получено $state" >&2
                exit 1
            }
            count=$((count+1))
        done
    done
    echo "$n — проверено $count"
done
[[ $count == 86 ]] || exit 1
