#!/bin/bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd -P)
source "$here/../горизонты/сверить-шаг.sh.inc"
graph="$here/удержание-кадра.fuma"
count=0
for i in 1 2 3; do
    for j in 1 2 3; do
        if ((i==j)); then continue; fi
        k=$((6-i-j))
        state='[17,8,4,[1],1,[[[1,1],1],[[1,2],2],[[1,3],3]]]'
        revision=4
        for n in "$i" "$j" "$k"; do
            state=$(step "[$state,[17,8,$revision,3,[1,$n],$n,[]]]" "$1" "$2")
            revision=$((revision+1))
            status=1
            if ((revision==7)); then status=2; fi
            [[ $state == "[17,8,$revision,[1],$status,"* ]] || exit 1
        done
        [[ $state == '[17,8,7,[1],2,[[[1,1],0],[[1,2],0],[[1,3],0]]]' ]] || exit 1
        count=$((count+1))
    done
done
echo "$count"
test "$count" = 6
