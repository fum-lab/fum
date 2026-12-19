#!/bin/bash
set -euo pipefail
hz=fuma/packages/горизонты
modules=Прототипы/память-структурирующих-операторов/.build/debug
probe="$PWD/$modules/FUMStructuringOperatorMemoryProbe"
source "$hz/сверить-шаг.sh.inc"
out=$(mktemp -d)
trap 'rm -rf -- "$out"' EXIT
for name in поворот-истории метка-пути; do
  bash Приложения/FUMA/Операторы/Лингвистика/Транслитерация-строки/скомпилировать.sh "$PWD/$modules" "$out/$name" "$hz/$name.fuma" "$PWD/Приложения/FUMA/Привязки/libtorrent/СверкаГрафа.swift"
done
measure() {
  local graph value name
  value=$1
  for name in поворот-истории метка-пути; do
    graph="$hz/$name.fuma"
    value=$(step "$value" "$probe" "$out/$name/граф") || return 1
  done
  printf %s "$value"
}

# Вычисляем каждую пару один раз, включая сдвиг второго отсчёта.
for a in 0 1 2 3; do
  for b in 0 1 2 3 4; do
    m[5*a+b]=$(measure "[$a,$b]")
  done
done
count=0
for a in 0 1 2 3; do
  for b in 0 1 2 3; do
    for c in 0 1 2 3; do
      ab=${m[5*a+b]}
      ac=${m[5*a+c]}
      bc=${m[5*b+c]}
      key="$ab/$ac/$bc"
      extra=-
      if [[ $ab == '[2,2,[]]' ]]; then
        extra=${m[5*a+b+1]}
      elif [[ $ac == '[2,2,[]]' ]]; then
        extra=${m[5*a+c+1]}
      fi
      if [[ $extra != - ]]; then count=$((count+1)); fi
      relative="$(((b+4-a)%4)),$(((c+4-a)%4))"
      printf '%s %s %s\n' "$key" "$extra" "$relative" >> "$out/table"
    done
  done
done
# Число различных ответов на один ключ до и после повтора.
LC_ALL=C sort -u "$out/table" > "$out/unique"
[[ $(wc -l < "$out/table") -eq 64 && $count == 48 ]] || exit 1
[[ $(wc -l < "$out/unique") -eq 16 ]] || exit 2
[[ $(cut -d' ' -f3 "$out/unique" | sort -u | wc -l) -eq 16 ]] || exit 3
[[ $(cut -d' ' -f1,2 "$out/unique" | sort -u | wc -l) -eq 16 ]] || exit 4
cut -d' ' -f1,3 "$out/unique" | sort -u | cut -d' ' -f1 | uniq -c > "$out/groups"
[[ $(wc -l < "$out/groups") -eq 10 ]] || exit 5
[[ $(grep -c '^ *2 ' "$out/groups") -eq 6 ]] || exit 6
echo "64 тройки, 10 исходных показаний, 16 различимых относительных состояний, $count повторов"
