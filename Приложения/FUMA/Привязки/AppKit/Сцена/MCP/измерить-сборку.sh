#!/bin/bash
# Наблюдение за тёплой сборкой macOS. Снимки существуют только во время сравнения.
set -euo pipefail
objects=${1:?Путь к Objects-normal/arm64 модуля ИсполнениеОператора}
shift
[[ $# -gt 0 && "$objects" = /* ]] || exit 2
snapshot() (
  cd "$objects"
  list=ИсполнениеОператора.SwiftFileList
  [[ -s "$list" ]] || exit 2
  # Идентификатор файла, время изменения с долей секунды, размер и имя.
  stat -f '%i %Fm %z %N' ./*.o ./*.swiftdeps
  awk '/\/FUMBindings\// { print }' "$list" | tr '\n' '\0' |
    xargs -0 stat -f '%i %Fm %z %N'
)
before=$(snapshot)
start=$SECONDS
"$@"
elapsed=$((SECONDS-start))
after=$(snapshot)
printf '%s\n%s\n%s\n' "$before" '---' "$after" | awk -v seconds="$elapsed" '
  $0=="---" {second=1; next}
  {
    stamp=$1 " " $2 " " $3
    sub(/^[^ ]+ [^ ]+ [^ ]+ /,"")
    if (!second) {old[$0]=stamp; next}
    kind=($0 ~ /[.]swiftdeps$/ ? "swiftdeps" : ($0 ~ /[.]swift$/ ? "plugin" : "o"))
    total[kind]++
    if (!($0 in old)) added[kind]++
    else if (old[$0]!=stamp) changed[kind]++
    delete old[$0]
  }
  END {
    print "Внешняя длительность в секундах", seconds
    for (k in total) print k, "всего", total[k], "изменено", changed[k]+0, "добавлено", added[k]+0
    for (name in old) removed++
    print "Удалено во всех группах", removed+0
    if (!total["plugin"] || !total["swiftdeps"] || !total["o"]) exit 2
  }'
