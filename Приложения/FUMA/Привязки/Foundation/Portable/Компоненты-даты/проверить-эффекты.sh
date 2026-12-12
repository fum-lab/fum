#!/bin/bash
set -euo pipefail
fum=${1:?Нужен исполняемый файл FUMA}
shift
exec bash "$(dirname "$0")/../проверить-эффекты-множеств.sh" "$fum" DateComponents "$@"
