#!/bin/bash
# Независимый критерий — первый оборот с одинаковыми состояниями.
set -euo pipefail
[[ $# == 2 && -x $1 && -x $2 ]] || exit 2
graph="$(dirname "$0")/возврат-бита.fuma"
step() {
    local actual compiled
    actual=$(printf %s "$1" | "$2" исполнить --определение "$graph" --вход текст |
        sed -n 's/.*"значение":"\([^"]*\)".*/\1/p')
    compiled=$(printf %s "$1" | "$3" "$graph" граф)
    [[ -n $actual && $actual == "$compiled" ]] || exit 1
    printf %s "$actual"
}
while read -r rule loss unknown; do
    for length in 1 3 5; do
        tail=
        for ((i=1;i<length;i++)); do tail="$tail,-1"; done
        left="[[0$tail],$rule]"
        right="[[1$tail],$rule]"
        first=()
        second=()
        for ((tick=1;tick<=length*3;tick++)); do
            left=$(step "$left" "$1" "$2")
            right=$(step "$right" "$1" "$2")
            if (( tick > length )); then
                first+=("$left")
                second+=("$right")
            fi
            if (( loss && tick >= loss*length )); then
                [[ $left == "$right" ]] || { echo "Ошибка $rule $length $tick" >&2; exit 1; }
            else
                [[ $left != "$right" ]] || { echo "Ошибка $rule $length $tick" >&2; exit 1; }
            fi
        done
        overlap=0
        for a in "${first[@]}"; do
            for b in "${second[@]}"; do
                if [[ $a == "$b" ]]; then overlap=1; fi
            done
        done
        [[ $overlap == "$unknown" ]] || { echo "Ошибка $rule $length $tick" >&2; exit 1; }
    done
    echo "$rule $loss $unknown"
done <<'CASES'
[-1,-1] 1 1
[-1,0] 2 1
[-1,1] 0 0
[0,-1] 0 0
[0,0] 1 1
[0,1] 0 0
[1,-1] 2 1
[1,0] 0 1
[1,1] 1 1
CASES
