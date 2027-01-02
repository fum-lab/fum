#!/bin/bash
set -euo pipefail
[[ $# == 2 && ( $1 == --apple-vm || $1 == --apple-vm-gpu || $1 == --fumos-gpu || $1 == --fumos-live || $1 == --linux-process || $1 =~ ^[A-Fa-f0-9-]{36}$ ) && $2 == /* && -x $2 ]] || exit 64
cd "$(dirname "$0")/../../../.."
arm=Приложения/FUMA/Симуляторы/ARM64
llvm=${LLVM_BIN:-/opt/homebrew/opt/llvm/bin}
vz="$PWD/.fum-sdk/голая-машина-arm64/vz"
link=("$2" -flavor gnu)
d=$(mktemp -d)
trap 'find "$d" -depth -delete' EXIT
here="$PWD/$arm"; graph="$PWD/fuma/packages/текстовый-буфер/бустрофедон.fuma"; book="$PWD/fuma/packages/текстовый-буфер/картины.json"; font="$PWD/Приложения/FUMA/Операторы/Шрифт/Ресурсы/Canada1500-Regular.ttf"; cd "$d"
if [[ $1 == --apple-vm || $1 == --apple-vm-gpu || $1 == --fumos-gpu || $1 == --fumos-live || $1 == --linux-process ]]; then
    kernel_dir="$here"
    source "$here/граф-vz.sh.inc"
    source "$here/комплект-листов.sh.inc"
    profile=(-mstrict-align)
    compile_graph
    "$llvm/clang" --target=aarch64-none-elf -mgeneral-regs-only -mstrict-align -ffreestanding -fpie -O2 -I "$here" -Dfuma_check_graph=check_drag -c drag.c -o drag.o
    if [[ $1 != --apple-vm ]]; then
        root=$(cd "$here/../../../.." && pwd -P)
        if [[ $1 != --fumos-gpu && $1 != --fumos-live ]]; then source "$here/листы-linux.sh.inc"; fi
        if [[ $1 != --linux-process ]]; then source "$here/листы-gpu.sh.inc"; fi
        exit 0
    fi
    "${link[@]}" -m aarch64elf -r graph.o drag.o -o window.o
    mv window.o graph.o
    build window
    timeout -s KILL 8 "$vz" --проверить-arm64 "$d/window.Image" | cmp - <(printf "FUMA:VZ:PSCI:OFF\n")
    echo "PASS Apple VM" >&2
    exit 0
fi
xcrun swiftc -parse-as-library -swift-version 6 -D FUMA_MEDIA_EDITOR "$here/ПодготовкаШрифта.swift" -o font
./font "$font" font.bin metrics
render_frame() {
    echo '#define fuma_check_graph check_ranges' > graph.c
    node "$here/выпустить-граф-json-a64.mjs" "$1" "$here/бустрофедон.json" --растр-utf8 >> graph.c
    echo '#undef fuma_check_graph' >> graph.c
    cat frame-resources.inc >> graph.c
    clang -O2 -I "$here" -DPRINT_FRAME graph.c -o frame
    ./frame > "$2"
}
xxd -i metrics.atlas > frame-resources.inc
jq -er '"static const unsigned widths[] = {" + (map(tostring)|join(",")) + "};"' metrics.widths >> frame-resources.inc
jq -e 'length == 3 and all(.[]; ."текст"|type == "string" and length > 0)' "$book" >/dev/null
for index in 0 1 2; do
    jq -jr --argjson i "$index" '.[$i]."текст"' "$book" > "page$index"
    xxd -i "page$index" >> frame-resources.inc
done
echo '#include "кадр-бустрофедона.h"' >> frame-resources.inc
root=$(cd "$here/../../../.." && pwd -P)
(cd "$root" && "${FUMA_CONSTRUCTOR:-$root/.build/release/fum-konstruktor}" развернуть-исходник \
    fuma/packages/текстовый-буфер/разложить-абзацы-бустрофедона.fuma) > layout.json
render_frame "$graph" reference.pgm
render_frame "$d/layout.json" frame.pgm
cmp reference.pgm frame.pgm
kernel_dir="$here"
source "$here/граф-vz.sh.inc"
xxd -i frame.pgm >> graph.c
cat >> graph.c <<'END'
int fuma_check_graph(void) {
    if (paint() || frame_pgm_len < sizeof pixels) return 1;
    const unsigned char *expected = frame_pgm + frame_pgm_len - sizeof pixels;
    for (unsigned y=0;y<height;++y)
        for (unsigned x=0;x<stride;++x)
            if (pixels[y][x] + expected[y*stride+x] != 255) return 2;
    return 0;
}
#ifdef IOS_PROBE
int main(void) { return fuma_check_graph(); }
#endif
END
xcrun --sdk iphonesimulator clang -target arm64-apple-ios17.0-simulator -DIOS_PROBE \
    -isysroot "$(xcrun --sdk iphonesimulator --show-sdk-path)" -I "$here" -O2 -Werror graph.c -o probe
xcrun simctl spawn -s "$1" "$d/probe"
echo 'PASS iOS' >&2
# Шаг буфера в байтах может быть нечётным. До включения MMU нужны выровненные обращения.
profile=(-mstrict-align)
compile_graph
build frame
timeout -s KILL 8 "$vz" --проверить-arm64 "$d/frame.Image" | cmp - <(printf 'FUMA:VZ:PSCI:OFF\n')
echo 'PASS Apple VM' >&2
cat frame.pgm
