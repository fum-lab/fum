#!/bin/bash
set -euo pipefail
graph="$(dirname "$0")/доли-событий.fuma"
source "$(dirname "$0")/сверить-шаг.sh.inc"
# Индекс хранит чётность начала, ширину и высоту.
for p in 0 1; do
  for w in {0..6}; do
    for h in {0..6}; do
      a=0; b=0; q=0
      for ((i=0;i<=w;i++)); do
        for ((j=0;j<=h;j++)); do
          if (((p+i+j)%2)); then continue; fi
          b=$((b+1))
          if ((i<w && j<h)); then a=$((a+1)); fi
          # Сколько единичных квадратов области примыкает к точке?
          q=$((q+((i>0)+(i<w))*((j>0)+(j<h))))
        done
      done
      entry="[$p,0,$w,$h]"
      actual=$(step "$entry" "$1" "$2")
      [[ $actual == "[$a,$b,$q]" ]] || { echo "$entry $actual" >&2; exit 1; }
      k=$((100*p+10*w+h))
      IFS=, read -r 'owned[k]' 'closed[k]' 'share[k]' <<< "${actual:1:${#actual}-2}"
    done
  done
done
cuts=0; duplicate=0; shifted=0
for p in 0 1; do
  for w in {1..6}; do
    for h in {1..6}; do
      k=$((100*p+10*w+h))
      for axis in 10 1; do
        for ((d=1;d<(axis==10?w:h);d++)); do
          l=$((k-((axis==10?w:h)-d)*axis))
          r=$((100*((p+d)%2)+10*w+h-d*axis))
          ((owned[l]+owned[r]==owned[k] && share[l]+share[r]==share[k])) || exit 1
          if ((closed[l]+closed[r]>closed[k])); then duplicate=$((duplicate+1)); fi
          if ((owned[l]+owned[r%100]!=owned[k])); then shifted=$((shifted+1)); fi
          cuts=$((cuts+1))
        done
      done
    done
  done
done
echo "$cuts $duplicate $shifted"
((cuts==360 && duplicate==360 && shifted==54))
