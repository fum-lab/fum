#!/bin/bash
set -euo pipefail

if [[ $# != 3 || $1 != /* || $2 != /* || $3 != /* ]]; then
    echo 'Нужны абсолютные пути к исполнителю FUMA, UCD.zip и новому каталогу проверки' >&2
    exit 2
fi
here=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
node "$here/поток-графем.mjs" | cmp - "$here/поток-графем.json"
node "$here/графемы.mjs" | cmp - "$here/графемы.json"
bash "$here/проверить.sh" "$2" "$3"
node "$here/проверить-эталоны-потока-графем.mjs" --векторы "$3/векторы-потока.json"
node "$here/проверить-поток-графем.mjs" "$1" "$3" "$3/векторы-потока.json" "$3/графемы.jsonl"
node "$here/проверить-эталоны-потока-графем.mjs" --наблюдения "$3/наблюдения-потока.json"
