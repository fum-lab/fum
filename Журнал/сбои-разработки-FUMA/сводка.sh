#!/bin/bash
set -euo pipefail
dir=$(cd "$(dirname "$0")" && pwd -P)
root=$(cd "$dir/../.." && pwd -P)
probe=${FUMA_GRAPH_PROBE:-"$root/Прототипы/память-структурирующих-операторов/.build/debug/FUMStructuringOperatorMemoryProbe"}
# Только обрамление JSONL для существующего входа графа.
{
    printf '[\n'
    sep=
    while IFS= read -r line || [[ -n $line ]]; do
        printf '%s%s\n' "$sep" "$line"
        sep=,
    done < "${1:-$dir/события.jsonl}"
    printf ']\n'
} | "$probe" исполнить --определение "$root/fuma/packages/обратная-связь/сбои-разработки.json" --вход текст
