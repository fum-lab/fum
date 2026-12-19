#!/bin/bash
set -euo pipefail
hz=$(cd "$(dirname "$0")" && pwd -P)
modules=$1
out=$2
graph="$hz/часы-и-эхо.fuma"
source "$hz/сверить-шаг.sh.inc"
count=0
for ((t=1;t<=6;t++)); do
  for ((x=0;x<t;x++)); do
    for ((h=1;h<=t+1;h++)); do
      for delay in 0 1; do
        # Середина обмена в событиях 1 и 2. Ответ запаздывает на 0 или 1 шаг траектории.
        for k in 1 2; do
          position=$((k*x))
          tick=$((k*t))
          received[k]=$((100+k*h))
          while ((position>0)); do
            tick=$((tick-1))
            position=$((position-1))
          done
          sent[k]=$((10+tick))
          next=$((k+delay))
          replied[k]=$((100+next*h))
          tick=$((next*t))
          position=$((next*x))
          while ((position>0)); do
            tick=$((tick+1))
            position=$((position-1))
          done
          returned[k]=$((10+tick))
        done
        input="[${sent[1]},${sent[2]},${received[1]},${received[2]},${replied[1]},${replied[2]},${returned[1]},${returned[2]}]"
        answer=$(step "$input" "$modules/FUMStructuringOperatorMemoryProbe" "$out/часы/граф")
        expected="[$((t-x)),$h,$h,$((t+x)),$((h*h+x*x-t*t))]"
        [[ $answer == "$expected" ]] || { echo "$input $answer $expected" >&2; exit 1; }
        count=$((count+1))
      done
    done
  done
done
echo "$count"
test "$count" = 224
