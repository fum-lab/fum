#!/bin/bash
set -euo pipefail

if [[ $# != 3 || $1 != /* || $2 != /* || $3 != /* ]]; then
    echo 'Нужны абсолютные пути к интерпретатору, UCD.zip и новому каталогу проверки' >&2
    exit 2
fi
here=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
node "$here/графемы.mjs" | cmp - "$here/графемы.json"
bash "$here/проверить.sh" "$2" "$3"
node "$here/проверить-графемы.mjs" "$1" "$3"
