#!/bin/bash
set -euo pipefail
[[ $# == 1 && $1 == /* && -d $1 ]] || exit 64
cd "$(dirname "$0")/../../../.."
arm=Приложения/FUMA/Симуляторы/ARM64
d=$(cd "$1" && pwd -P)
root=$(pwd -P)
if [[ $d == "$root" || $d == "$root/"* || -n $(find "$d" -mindepth 1 -maxdepth 1 -print -quit) ]]; then
    echo "Для сборки нужен пустой каталог вне дерева FUM" >&2
    exit 64
fi
here="$PWD/$arm"; graph="$PWD/fuma/packages/текстовый-буфер/бустрофедон.fuma"; book="$PWD/fuma/packages/текстовый-буфер/картины.json"; font="$PWD/Приложения/FUMA/Операторы/Шрифт/Ресурсы/Canada1500-Regular.ttf"; cd "$d"
xcrun swiftc -parse-as-library -swift-version 6 -D FUMA_MEDIA_EDITOR "$here/ПодготовкаШрифта.swift" -o font
./font "$font" font.bin metrics
echo '#define fuma_check_graph check_ranges' > graph.c
mode=--растр-окна
node "$here/выпустить-граф-json-a64.mjs" "$graph" "$here/бустрофедон.json" "$mode" >> graph.c
echo '#undef fuma_check_graph' >> graph.c
xxd -i metrics.atlas >> graph.c
jq -er '"static const unsigned widths[] = {" + (map(tostring)|join(",")) + "};"' metrics.widths >> graph.c
jq -e 'length == 3 and all(.[]; ."текст"|type == "string" and length > 0)' "$book" >/dev/null
for index in 0 1 2; do
    jq -jr --argjson i "$index" '.[$i]."текст"' "$book" > "page$index"
    xxd -i "page$index" >> graph.c
done
echo '#include "кадр-бустрофедона.h"' >> graph.c
cat >> graph.c <<'END'
#include "растр-окна.h"
#include "композиция-окна.h"
#include "проверка-окна.h"
int fuma_check_graph(void) {
    return paint() || check_scroll() || check_pointer() || check_window(801,570,400,570) || check_window(400,801,400,400) ||
           check_window(401,401,200,401);
}
END
bash "$here/выпустить-жест-листа.sh" > drag.c
for i in 0 1 2; do
    name=$(jq -er --argjson i "$i" '.[$i]."картина"|select(test("^[А-Яа-яЁё]+$"))' "$book")
    ffmpeg -v error -i "${FUMA_CANVAS_DIR:-$HOME/Library/Application Support/FUMA}/$name.png" -frames:v 1 \
        -vf "scale='min(iw,2048)':'min(ih,2048)':force_original_aspect_ratio=decrease:flags=lanczos" \
        -pix_fmt rgb24 "$i.ppm"
done
shasum -a 256 graph.c drag.c 0.ppm 1.ppm 2.ppm > комплект.sha256
