#!/bin/bash
set -euo pipefail
builder=$(cd -P "$(dirname "$0")/../script" && pwd)/собрать-приложение-редактора.sh
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
printf 'payload\n' > "$tmp/item"
/usr/bin/tar -cf "$tmp/data.tar" -C "$tmp" item
# Проверяем тот же участок сборщика, включая резервное извлечение метрик.
sed -n '/^sources="\$work\/sources"$/,/^url_resource=/p' "$builder" > "$tmp/extract"
run_case() (
    local mode=$1 work="$tmp/$1" revision=fixture url_graph=url
    local font_metrics_source=absent font_metrics_resource=item
    local -a sources_to_build=(item) resources=(item)
    git_read() {
        [[ $1 == archive && $2 == --format=tar && $3 == fixture && $4 == -- && $5 == item ]]
        printf 'x' >> "$work/calls"
        if [[ $mode == broken ]]; then printf 'not tar\n'; return; fi
        /bin/cat "$tmp/data.tar"
        if [[ $mode == producer ]]; then return 42; fi
        # Нулевые блоки за концом tar могут прийти после выхода распаковщика.
        /bin/sleep 0.05
        /bin/dd if=/dev/zero bs=65536 count=32 2>/dev/null
    }
    source "$tmp/extract"
    [[ $(cat "$work/calls") == xxx ]]
    cmp "$tmp/item" "$sources/item"
    cmp "$tmp/item" "$contents/Resources/item"
)
run_case padding
for mode in producer broken; do
    set +e
    (set -e; run_case "$mode") 2>"$tmp/$mode.err"
    code=$?
    set -e
    [[ $(cat "$tmp/$mode/calls") == x ]]
    if [[ $mode == producer ]]; then [[ $code == 42 ]]; else [[ $code != 0 ]]; fi
done
echo 'Распаковка редактора 3/3'
