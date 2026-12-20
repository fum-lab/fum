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
ditto history before
reader=(/usr/bin/env -i HOME="$PWD/home" PATH=/usr/bin:/bin:/usr/sbin:/sbin
    DEVELOPER_DIR="$PWD/no-xcode" "$1/Contents/MacOS/fum-text-window"
    --состояние-истории "$PWD/history" --сверить-текст-stdin)
printf 'ppp\n' | "${reader[@]}" > restored.json
jq -es 'length == 2 and .[0]."версияПослеEnter" == .[1]."версия" and
    (.[1] | ."графем" == 4 and ."начало" == 4 and ."конец" == 4 and
     ."естьОтмена" == true and ."неполныйХвост" == false)' result.json restored.json >/dev/null
diff -qr before history
for sample in 'ppq\n' 'ppp' 'ppp\nx'; do
    code=0
    printf '%b' "$sample" | "${reader[@]}" > rejected.json 2> rejected.err || code=$?
    [[ $code == 2 && ! -s rejected.json ]] || exit 1
    grep -Fq несовпадениеТекста rejected.err
    diff -qr before history
done
cat result.json
