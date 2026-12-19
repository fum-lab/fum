#!/bin/bash
set -euo pipefail
graph="$(dirname "$0")/события-между.fuma"
source "$(dirname "$0")/сверить-шаг.sh.inc"
# Для обоих правил строим множества достижимых смещений по тактам.
limit=12
stride=$((2*limit+3))
center=$((limit+1))
block=$(((limit+1)*stride))
reach=()
for mode in 0 1; do
    base=$((mode*block+center))
    reach[base]=1
    for ((t=0;t<limit;t++)); do
        for ((x=-t;x<=t;x++)); do
            k=$((base+t*stride+x))
            if [[ ${reach[k]:-0} == 1 ]]; then
                reach[k+stride-1]=1
                reach[k+stride+1]=1
                if ((mode==0)); then reach[k+stride]=1; fi
            fi
        done
    done
done
count=0
for ((t=0;t<=limit;t++)); do
    for ((x=-t-1;x<=t+1;x++)); do
        expected=
        for mode in 0 1; do
            base=$((mode*block+center))
            all=0
            inner=0
            for ((i=0;i<=t;i++)); do
                for ((j=-i;j<=i;j++)); do
                    left=$((t-i))
                    dx=$((x-j))
                    if ((dx < -left || dx > left)); then continue; fi
                    if [[ ${reach[base+i*stride+j]:-0} == 1 && ${reach[base+left*stride+dx]:-0} == 1 ]]; then
                        all=$((all+1))
                        if ((-left < dx && dx < left)); then inner=$((inner+1)); fi
                    fi
                done
            done
            expected="${expected:+$expected,}$all,$inner"
        done
        actual=$(step "[$t,$x]" "$1" "$2")
        [[ $actual == "[$expected]" ]] || { echo "$t $x $actual [$expected]" >&2; exit 1; }
        count=$((count+1))
    done
done
echo "$count"
test "$count" = 195
