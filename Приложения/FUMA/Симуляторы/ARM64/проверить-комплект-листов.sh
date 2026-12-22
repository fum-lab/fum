#!/bin/bash
# Запуск с путём к каталогу common завершённой сборки.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd -P)
source "$here/состав-листов.sh.inc"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir "$tmp/копия" "$tmp/приём"
export FUMA_SHEETS=$(cd "$tmp/копия" && pwd -P)
for leaf in "${sheet_files[@]}" комплект.sha256; do
    cp "$1/$leaf" "$FUMA_SHEETS/"
done
приём() {
    bash -euo pipefail -c 'here=$1; cd "$2"; source "$here/комплект-листов.sh.inc"' _ "$here" "$tmp/приём"
}
отказ() {
    if приём 2>"$tmp/ошибка"; then echo "Принят испорченный комплект" >&2; exit 1; fi
    grep -Fq "$1" "$tmp/ошибка" || { cat "$tmp/ошибка" >&2; exit 1; }
}
приём
if [[ -n ${FUMA_CANVAS_DIR:-} ]]; then
    (
        mkdir "$tmp/фото"
        for i in 0 1 2; do
            src=$(sheet_image_path "$here/../../../../fuma/packages/текстовый-буфер/картины.json" "$i")
            cp "$src" "$tmp/фото/"
        done
        export FUMA_CANVAS_DIR="$tmp/фото"
        приём
        printf x >> "$tmp/фото/${src##*/}"
        отказ 'Картины FUMOS отличаются'
    )
fi
printf '\n' >> "$FUMA_SHEETS/inputs.sha256"
отказ 'Состав листов FUMOS изменён'
(cd "$FUMA_SHEETS" && sheet_manifest > комплект.sha256)
отказ 'Исходники FUMOS отличаются'
rm "$FUMA_SHEETS/inputs.sha256"
отказ 'Неполный комплект листов FUMOS'
echo 'PASS FUMOS'
