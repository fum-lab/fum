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
ordered="$here/проверить-порядок.fuma"
for graph in "$recovery" "$observer" "$planner" "$refiner" "$ordered"; do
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
# Доводим прежний порядок 11 до покрытия всех восьми строк.
check "$refiner" "[$saved,[0,1,0],9]" "[$next,1,2,1]"
third='[[3,9],[2,9],[1,9],[0,-1]]'
check "$refiner" "[$result,[0,0,1],9]" "[$third,3,2,1]"
full='[[3,9],[2,9],[1,9],[0,9]]'
check "$refiner" "[$result,[0,1,1],9]" "[$full,0,2,1]"
packet=$result
total=0
truth=()
flags=(0 1 2 3 4 5 6 7); answers=()
for ((i=0;i<8;i++)); do
  bits="[$((i>>2)),$(((i>>1)&1)),$((i&1))]"
  case "$i" in
    0) answer=${verified[0]} ;;
    4) answer=${verified[1]} ;;
    6) answer=${verified[2]} ;;
    7) answer=${verified[3]} ;;
    *) answer=9 ;;
  esac
  check "$refiner" "[$packet,$bits,-1]" "[$full,$answer,3,0]"
  if ((answer==9)); then cost=2; else cost=3; fi
  check "$ordered" "$bits" "[$answer,$cost]"
  answers[i]=$((answer!=9))
  truth[i]=$answer
  total=$((total+cost))
done
[[ $total == 20 ]]
verify_plans 255
selected=$result
[[ $result == "[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,0,0,0]" ]]
check "$ordered" '[7,0,1]' '[9,2]'
check "$ordered" '[0,1]' '[9,2]'
echo 'Все восемь состояний: 24 и 20 логических чтений'
# Генератор получает маску поиска и решения в порядке 000…111.
mask=$selected
table=$(IFS=,; echo "[${truth[*]}]")
builder="$here/построить-наблюдение.fuma"
bash "$compiler" "$(dirname "$probe")" "$scratch/build" "$builder"
generate() {
  local data="[$1,$2]" target=$3
  printf '%s' "$data" | "$probe" исполнить --определение "$builder" --вход текст > "$scratch/ответ.json"
  printf '["%s"]' "$data" | "$scratch/build/граф" > "$scratch/перевод.json"
  swift "$scratch/сверить.swift" "$scratch/ответ.json" "$scratch/перевод.json" > "$target"
}
cat > "$scratch/сверить.swift" <<'SWIFT'
import Foundation
struct Ответ: Decodable {
    struct Выход: Decodable { let значение: String }
    let результат: Выход
}
func read(_ i: Int) throws -> Data { try Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[i])) }
let original = try JSONDecoder().decode(Ответ.self, from: read(1)).результат.значение
let compiled = try JSONDecoder().decode([String].self, from: read(2))
precondition(compiled == [original])
print(original)
SWIFT
mkdir "$scratch/исходники"
generated="$scratch/исходники/исполнитель.fuma"
generate "$mask" "$table" "$generated"
bash "$compiler" "$(dirname "$probe")" "$scratch/исполнитель.fuma" "$generated"
for ((i=0;i<8;i++)); do
  cost=3; if ((truth[i]==9)); then cost=2; fi
  check "$generated" "[$((i>>2)),$(((i>>1)&1)),$((i&1))]" "[${truth[i]},$cost]"
done
check "$generated" '[7,0,1]' '[9,2]'
check "$generated" '[0,1]' '[9,2]'
echo 'Синтез FUMA и Swift: восемь состояний и два ранних отказа'
alternate="$scratch/исходники/другой.fuma"
generate '[0,0,0,0,0,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0]' "$table" "$alternate"
bash "$compiler" "$(dirname "$probe")" "$scratch/другой.fuma" "$alternate"
for ((i=0;i<8;i++)); do
  check "$alternate" "[$((i>>2)),$(((i>>1)&1)),$((i&1))]" "[${truth[i]},3]"
done
for bad in '[1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0]' '[0,0,0,0,0,0,0,0,0,0,0,1,0,0,0,1,0,0,0,0,0,0,0,0,0,0,0]' '[]'; do
  generate "$bad" "$table" "$scratch/отказ"
  [[ $(cat "$scratch/отказ") == '[]' ]]
done
generate "$mask" '[1]' "$scratch/отказ"
[[ $(cat "$scratch/отказ") == '[]' ]]
echo 'Другой порядок: восемь состояний, четыре отказа генератора'
