#!/bin/bash
set -euo pipefail
dir=$(cd "$(dirname "$0")" && pwd)
[[ $# == 3 ]]
exec bash "$dir/../Values/проверить-даты.sh" "$@" "$dir/сравнения.jq"
