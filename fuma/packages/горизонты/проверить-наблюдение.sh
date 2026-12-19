#!/bin/bash
set -euo pipefail
probe=${1:?}
here=$(cd "$(dirname "$0")" && pwd -P)
scratch=$(mktemp -d)
trap 'rm -rf -- "$scratch"' EXIT
compiler="$here/../../../Приложения/FUMA/Операторы/Лингвистика/Транслитерация-строки/скомпилировать.sh"
recovery="$here/../обратная-связь/восстановить-публикацию.fuma"
observer="$here/сверить-показания.fuma"
planner="$here/выбрать-наблюдения.fuma"
refiner="$here/уточнить-наблюдение.fuma"
for graph in "$recovery" "$observer" "$planner" "$refiner"; do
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
# Признаки в строке: данные, корень, квитанция, требуемое решение.
# Независимый эталон ищет конфликт в каждом из четырёх листьев дерева.
verify_plans() {
  local mask=$1 i a b c first second leaf bits expected input valid
  local rows=() results=() seen=()
  for ((i=0;i<${#flags[@]};i++)); do
    if ((mask & (1<<i))); then
      bits=${flags[i]}
      rows+=("[$((bits>>2)),$(((bits>>1)&1)),$((bits&1)),${answers[i]}]")
    fi
  done
  for ((a=0;a<3;a++)); do
    for ((b=0;b<3;b++)); do
      for ((c=0;c<3;c++)); do
        valid=1; seen=()
        for ((i=0;i<${#flags[@]};i++)); do
          ((mask & (1<<i))) || continue
          bits=${flags[i]}
          first=$(((bits>>(2-a))&1))
          second=$((first ? c : b))
          leaf=$((2*first+((bits>>(2-second))&1)))
          if [[ -n ${seen[leaf]:-} && ${seen[leaf]} != "${answers[i]}" ]]; then valid=0; fi
          seen[leaf]=${answers[i]}
        done
        results+=("$valid")
      done
    done
  done
  local IFS=,
  input="[${rows[*]}]"
  expected="[${results[*]}]"
  check "$planner" "$input" "$expected"
}
for ((mask=1;mask<32;mask++)); do verify_plans "$mask"; done
# Совпадающие решения допускают одинаковые наблюдения.
verified=("${answers[@]}")
flags=(0 0 7); answers=(3 3 0); verify_plans 7
answers=(3 9 0); verify_plans 7
check "$planner" '[]' '[]'
echo "FUMA + Swift: 33 таблицы по 27 планов и пустой вход"
# Ветви имеют вид [основной ответ, ответ при противоположном третьем бите].
# -1 означает, что ветвь ещё не уточняли.
base="[[${verified[0]},-1],[${verified[1]},-1],[${verified[2]},-1],[${verified[3]},-1]]"
fixed='[[3,-1],[2,9],[1,-1],[0,-1]]'
check "$refiner" "[[$base,0,0,0],[1,0,1],${verified[4]}]" "[$fixed,2,2,1]"
printf '%s\n' "$result" > "$scratch/принято.json"
# Отдельные процессы читают опубликованный результат без повторного обучения.
saved=$(cat "$scratch/принято.json")
for sample in '0,0,0 3 2' '1,0,0 2 3' '1,0,1 9 3' '1,1,0 1 2' '1,1,1 0 2'; do
  read -r bits answer cost <<< "$sample"
  check "$refiner" "[$saved,[$bits],-1]" "[$fixed,$answer,$cost,0]"
done
check "$refiner" "[$saved,[1,0,1],2]" '[]'
check "$refiner" "[$saved,[1,0,0],9]" '[]'
check "$refiner" "[$saved,[1,0,1],9]" "[$fixed,9,3,0]"
next='[[3,-1],[2,9],[1,9],[0,-1]]'
check "$refiner" "[$saved,[0,1,0],9]" "[$next,1,2,1]"
check "$refiner" "[$result,[1,0,1],-1]" "[$next,9,3,0]"
echo 'FUMA + Swift: уточнение, повтор, отказ регрессии, второй цикл'
check "$refiner" "[$saved,[0,0],-1]" "[$fixed,3,2,0]"
check "$refiner" "[$saved,[7,1,1],-1]" "[$fixed,0,2,0]"
check "$refiner" "[$saved,[0,1,0],2]" '[]'
echo 'Проверены пропуск третьего признака и запрет расширения записи'
