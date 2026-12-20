#!/bin/bash
set -euo pipefail
[[ $# == 1 && $1 == /*.app ]] || exit 64
set -- "$(cd -P -- "$1" && pwd -P)"
codesign --verify --deep --strict "$1"
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
cd -P "$work"
mkdir home history
if /usr/bin/pgrep -x fum-text-window >/dev/null; then
    echo 'Редактор уже запущен. Проверка пропущена.' >&2
    exit 75
else
    [[ $? == 1 ]] || exit 74
fi
open -g -W -a "$1" --env "HOME=$PWD/home" --stdout "$PWD/result.json" --stderr "$PWD/errors" \
    --args --проверка-восстановления-набора "$1/Contents/Resources" --история "$PWD/history" --без-активации
cat errors >&2
jq -es 'length == 1 and (.[0] | ."восстановленнаяВерсия" == 3 and
    ."версияПослеEnter" == 4 and ."активаций" == 0 and ."событий" == 10 and (."последнийКадр" | type == "number" and . > 0))' result.json >/dev/null
cat result.json
