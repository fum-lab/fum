#!/bin/bash
set -euo pipefail
g=$(cd "$(dirname "$0")" && pwd -P)
root=$(cd "$g/../../.." && pwd -P)
[[ $# == 3 && -x $2 && ! -e $3 ]] || exit 2
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
bash "$root/Приложения/FUMA/Операторы/Лингвистика/Транслитерация-строки/скомпилировать.sh" "$1" "$work" "$g/детали.fuma"
jq -cn '[[220,240,64,200,60,220,220,50,[range(256)]]|tojson]' |
  "$work/граф" | jq -e '.[0]|fromjson' | jq -e -f "$g/снимок.jq" > "$work/model.json"
hash=$(shasum -a 256 "$work/model.json" | cut -d' ' -f1)
"$2" экспорт-ttf "$root/Приложения/FUMA/Операторы/Шрифт" "sha256:$hash" \
    sha256:278e16846812fa40def39fcc121f256bb13bba8aa86005bd048139097d177c1c "$3" < "$work/model.json"
