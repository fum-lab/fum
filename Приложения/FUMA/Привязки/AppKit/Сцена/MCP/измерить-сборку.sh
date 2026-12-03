#!/bin/bash
# На тёплой сборке учитываем только входы текущих целей SwiftPM.
# Старые .o могут оставаться в том же каталоге после переноса исходника.
set -euo pipefail
dirs=("${1:?Путь к Objects-normal/arm64}")
shift
while [[ ${1:-} == --также ]]; do
  dirs+=("${2:?Нужен каталог следующей цели}")
  shift 2
done
[[ $# -gt 0 ]] || exit 2
snapshot() {
  local dir name maps
  for dir in "${dirs[@]}"; do
    [[ "$dir" = /* ]] || return 2
    maps=("$dir"/*-OutputFileMap.json)
    [[ ${#maps[@]} == 1 && -s ${maps[0]} ]] || return 2
    name=${maps[0]##*/}
    name=${name%-OutputFileMap.json}
    jq -erj 'to_entries[] | select(.key != "") |
      (.value.object, .value["swift-dependencies"], (.key | select(contains("/FUMBindings/")))) |
      if type=="string" and startswith("/") and (contains("\n")|not)
      then ., "\u0000" else error("Неверная карта выходов") end' "${maps[0]}" |
      xargs -0 stat -f "%i %Fm %z $name %N" || return 2
  done
}
before=$(snapshot)
start=$SECONDS
"$@"
elapsed=$((SECONDS-start))
after=$(snapshot)
printf '%s\n%s\n%s\n' "$before" '---' "$after" | awk -v seconds="$elapsed" '
  $0=="---" {second=1; next}
  {
    stamp=$1 " " $2 " " $3
    group=$4 " " ($0 ~ /[.]swiftdeps$/ ? "swiftdeps" : ($0 ~ /[.]swift$/ ? "plugin" : "o"))
    sub(/^[^ ]+ [^ ]+ [^ ]+ /,"")
    if (!second) {
      if ($0 in old) exit 2
      old[$0]=stamp
      next
    }
    total[group]++
    if (!($0 in old)) added[group]++
    else if (old[$0]!=stamp) changed[group]++
    delete old[$0]
  }
  END {
    for (k in total) print k, "всего", total[k], "изменено", changed[k]+0, "добавлено", added[k]+0
    for (name in old) removed++
    print "Удалено во всех группах", removed+0
    print "Внешняя длительность в секундах", seconds
    if (!length(total)) exit 2
  }' | LC_ALL=C sort
