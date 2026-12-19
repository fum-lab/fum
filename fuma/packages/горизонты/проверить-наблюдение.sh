#!/bin/bash
set -euo pipefail
probe=${1:?}
here=$(cd "$(dirname "$0")" && pwd -P)
scratch=$(mktemp -d)
trap 'rm -rf -- "$scratch"' EXIT
compiler="$here/../../../Приложения/FUMA/Операторы/Лингвистика/Транслитерация-строки/скомпилировать.sh"
recovery="$here/../обратная-связь/восстановить-публикацию.fuma"
observer="$here/сверить-показания.fuma"
for graph in "$recovery" "$observer"; do
  bash "$compiler" "$(dirname "$probe")" "$scratch/${graph##*/}" "$graph"
done
check() {
  local graph=$1 input=$2 expected=$3 actual swift
  actual=$(printf '%s' "$input" | "$probe" исполнить --определение "$graph" --вход текст |
    sed -n 's/.*"значение":"\([^"]*\)".*/\1/p')
  swift=$(printf '["%s"]' "$input" | "$scratch/${graph##*/}/граф")
  [[ $actual == "$expected" && $swift == "[\"$expected\"]" ]] ||
    { echo "$graph $input: $actual / $swift != $expected" >&2; exit 1; }
  result=$actual
}
# Номера состояний гостя и ожидаемые решения в порядке публикации, затем отказ.
states=(4 0 1 3 2)
decisions=(3 2 1 0 9)
answers=()
for ((i=0;i<5;i++)); do
  check "$recovery" "${states[i]}" "${decisions[i]}"
  answers[i]=$result
done
# Флаги присутствия данных, корня и квитанции занимают биты 2, 1, 0.
flags=(0 4 6 7 5)
n=0
for ((a=0;a<8;a++)); do
  for ((b=0;b<8;b++)); do
    left=(); right=()
    for ((i=0;i<5;i++)); do
      left[i]=$((flags[i]&a)); right[i]=$((flags[i]&b))
    done
    IFS=,
    input="[[${left[*]}],[${right[*]}],[${answers[*]}]]"
    unset IFS
    check "$observer" "$input" "[$((a==7)),$((b==7)),$(((a|b)==7))]"
    n=$((n+1))
  done
done
[[ $n == 64 ]]
echo "FUMA + Swift: 5 решений, $n пар наблюдений"
