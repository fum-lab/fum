#!/bin/bash
set -euo pipefail
probe=${1:?Нужен исполнитель FUMA}
dir=$(dirname "$0")
# Соседние блоки имеют одну общую метку для проверки закрытия title.
jq -c -f "$dir/метки.jq" |
    "$probe" исполнить-блоки "$dir/заголовок.fuma" 0 4 |
    jq -ce '.[1]|arrays'
