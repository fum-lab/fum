#!/bin/bash
set -euo pipefail

if [[ $# != 3 || $1 != /* || $2 != /* || $3 != /* ]]; then
    echo 'Нужны абсолютные пути к интерпретатору, UCD.zip и новому каталогу проверки' >&2
    exit 2
fi
here=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
for name in раскрытия формы-нормализации тождества; do
    node "$here/графы-нормализации.mjs" "$name" | cmp - "$here/$name.json"
done
bash "$here/проверить.sh" "$2" "$3"
node "$here/проверить-нормализацию.mjs" "$1" "$3"
