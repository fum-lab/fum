#!/bin/bash
set -euo pipefail
probe=${1:?Нужен исполнитель FUMA}
dir=$(dirname "$0")
# Соседние блоки имеют одну общую метку для проверки закрытия title.
case ${2-} in
    '') command=исполнить-блоки; series=false ;;
    --серия) command=исполнить-серию; series=true ;;
    --сеанс) command=исполнить-сеанс; series='"session"' ;;
    *) exit 2 ;;
esac
jq --unbuffered -c --argjson series "$series" -f "$dir/метки.jq" |
    "$probe" "$command" "$dir/заголовок.fuma" 0 4 |
    jq --unbuffered -ce '.[1]|arrays'
