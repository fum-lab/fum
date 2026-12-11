#!/bin/bash
set -euo pipefail

if [[ $# != 3 || $1 != /* || $2 != /* || $3 != /* || ! -x $1 || ! -x $2 || -e $3 ]]; then
    echo "Использование: $0 /исполняемый/стенд /исполняемый/редактор /новый/каталог" >&2
    exit 64
fi
checker=$1
editor=$2
output=$3
wrapper=$(cd "$(dirname "$0")" && pwd -P)/проверить-выборку-в-Aqua.sh
mkdir "$output"
shasum -a 256 "$checker" "$editor" > "$output/входы.sha256"
common=(--очередь-appkit --с-предъявлением --рост-истории=24)

for mode in исходная штатная; do
    shasum -a 256 -c "$output/входы.sha256" >/dev/null
    archive="$output/$mode.архив"
    mkdir "$archive"
    options=()
    if [[ $mode == штатная ]]; then
        options=(--штатная-очередь)
    fi
    # Bash 3.2 с nounset допускает раскрытие пустого массива через +.
    bash "$wrapper" "$checker" "$editor" "$archive" ${options[@]+"${options[@]}"} "${common[@]}" \
        2>&1 | tee "$output/$mode.log"
    shasum -a 256 -c "$output/входы.sha256" >/dev/null
done
