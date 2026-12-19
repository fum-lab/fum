#!/bin/bash
set -euo pipefail
export GIT_NO_REPLACE_OBJECTS=1 GIT_NO_LAZY_FETCH=1
snapshot=786fe6f3a6270edea61ed79ded33ba01f593ca46
package=fuma/packages/горизонты
out=$(mktemp -d)
trap 'rm -rf -- "$out"' EXIT
hz="$out/история"
mkdir "$hz"
names=(поворот-истории метка-пути наблюдение-фазы решение-о-повторе)
files=(поворот-истории.tsv)
for name in "${names[@]}"; do files+=("$name.fuma"); done

verify() {
  local file oid
  for file in "${files[@]}"; do
    oid=$(git -C "$PWD" rev-parse --verify "$snapshot:$package/$file") || return 2
    [[ -f $hz/$file && ! -L $hz/$file ]] || return 2
    actual_oid=$(git -C "$PWD" hash-object --no-filters "$hz/$file") || return 2
    [[ $oid == "$actual_oid" ]] || return 1
  done
}
for file in "${files[@]}"; do
  git -C "$PWD" show "$snapshot:$package/$file" > "$hz/$file"
done
verify
for file in "${files[@]}"; do
  printf '\n' >> "$hz/$file"
  if verify; then exit 1; else [[ $? == 1 ]] || exit 1; fi
  git -C "$PWD" show "$snapshot:$package/$file" > "$hz/$file"
  verify
done
root=$PWD
project=Прототипы/память-структурирующих-операторов
compiler=Приложения/FUMA/Операторы/Лингвистика/Транслитерация-строки/скомпилировать.sh
driver=Приложения/FUMA/Привязки/libtorrent/СверкаГрафа.swift
if [[ $# == 1 && $1 == --историческая-сборка ]]; then
  root="$out/снимок"
  mkdir "$root"
  git -C "$PWD" archive "$snapshot" -- "$project" Приложения/FUMA/Packages/МодельГлифа \
    "$compiler" "$driver" "$package/сверить-шаг.sh.inc" | tar -xf - -C "$root"
  swift build --package-path "$root/$project" --product FUMStructuringOperatorMemoryProbe -j 2 >&2
elif [[ $# != 0 ]]; then
  exit 2
fi
modules="$root/$project/.build/debug"
probe="$modules/FUMStructuringOperatorMemoryProbe"
source "$root/$package/сверить-шаг.sh.inc"
for name in "${names[@]}"; do
  bash "$root/$compiler" "$modules" "$out/$name" "$hz/$name.fuma" "$root/$driver"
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
graph="$hz/наблюдение-фазы.fuma"
decide() {
  local graph="$hz/решение-о-повторе.fuma"
  step "[$base,$1,$2]" "$probe" "$out/решение-о-повторе/граф"
}

inputs=()
while IFS=$'\t' read -r input expected; do
  inputs+=("$input")
  [[ ${#inputs[@]} == 5 ]] && break
done < "$hz/поворот-истории.tsv"
[[ ${#inputs[@]} == 5 ]]
count=0
for row in 0 1 2 3; do
  base=$((row+1))
  first=$(measure "${inputs[row]}")
  answer=$(step "[$first,[]]" "$probe" "$out/наблюдение-фазы/граф")
  command_result=$(decide '[]' "$answer")
  if [[ $command_result == "[1,$base,1]" ]]; then
    second=$(measure "${inputs[row+1]}")
    answer=$(step "[$first,$second]" "$probe" "$out/наблюдение-фазы/граф")
    command_result=$(decide "[$base,1]" "$answer")
    count=$((count+1))
  fi
  [[ $command_result == "[0,$row]" ]] || exit 1
  printf '%s\t%s\t%s\n' "$snapshot" "$base" "$command_result"
done
[[ $count == 2 ]]
