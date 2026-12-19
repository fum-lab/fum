#!/bin/bash
set -euo pipefail
[[ $# == 2 && -x $1 && -x $2 ]] || exit 2
graph="$(dirname "$0")/задержка-возврата.fuma"
source "$(dirname "$0")/сверить-шаг.sh.inc"
count=0
# Независимый перебор доставок для кольца из четырёх ячеек.
for lo in 0 1 2 3; do
  for ((hi=lo;hi<=3;hi++)); do
    for warm in 0 1; do
      for loss in 0 1; do
        seen=()
        for original in 0 1; do
          for ((t=4*warm;t<20;t++)); do
            turns=$((t/4))
            bit=$((original ^ (turns%2)))
            for ((delay=lo;delay<=hi;delay++)); do
              # Прежние доставки завершены, кроме возможной единственной потери.
              for ((lost=0;lost<=loss*turns;lost++)); do
                clock=0
                for ((i=1;i<=turns;i++)); do
                  if ((i != lost && 4*i+delay <= t)); then clock=$((1-clock)); fi
                done
                key=$((4*(t%4)+2*bit+clock))
                seen[key]=$(( ${seen[key]:-0} | (1 << original) ))
              done
            done
          done
        done
        for ((key=0;key<16;key++)); do
          case ${seen[key]} in
            1) expected=0 ;;
            2) expected=1 ;;
            3) expected=-1 ;;
            *) exit 1 ;;
          esac
          input="[$((key/4)),$((key/2%2)),$((key%2)),$lo,$hi,$warm,$loss]"
          actual=$(step "$input" "$1" "$2")
          [[ $actual == "$expected" ]] || { echo "$input $actual != $expected" >&2; exit 1; }
          count=$((count+1))
        done
      done
    done
  done
  echo "Минимальная задержка $lo, всего проверено $count"
done
[[ $count == 640 ]] || exit 1
