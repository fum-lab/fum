#!/bin/bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd -P)
arm="$here/../../../Приложения/FUMA/Симуляторы/ARM64"
[[ $# == 1 && $1 == /* && -f $1/graph.c ]]
# Берём именно ту функцию, которую генератор выпустил для гостя.
sed -n '/^static .* Value edit_bounds(Value input) {$/,/^}$/p' "$1/graph.c" > "$1/edge.inc"
[[ $(grep -c ' Value edit_bounds(' "$1/edge.inc") == 1 ]]
clang -std=c11 -O2 -Wall -Wextra -Werror -I "$arm" -I "$1" "$here/сверка-границ.c" -o "$1/edges"
"$1/edges" check
for n in 64 1024 2048; do
    for mode in C FUMA; do "$1/edges" "$mode" "$n"; done
done
