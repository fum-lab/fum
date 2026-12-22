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
xcrun swiftc -parse-as-library -swift-version 6 -D FUMA_MEDIA_EDITOR "$here/ПодготовкаШрифта.swift" -o font
./font "$font" font.bin metrics
echo '#define fuma_check_graph check_ranges' > graph.c
mode=--растр-utf8
if [[ $1 == --apple-vm || $1 == --apple-vm-gpu || $1 == --fumos-gpu || $1 == --fumos-live || $1 == --linux-process ]]; then mode=--растр-окна; fi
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
if [[ $1 == --apple-vm || $1 == --apple-vm-gpu || $1 == --fumos-gpu || $1 == --fumos-live || $1 == --linux-process ]]; then
    kernel_dir="$here"
    source "$here/граф-vz.sh.inc"
    cat >> graph.c <<'END'
#include "растр-окна.h"
#include "композиция-окна.h"
#include "проверка-окна.h"
int fuma_check_graph(void) {
    return paint() || check_scroll() || check_window(801,570,400,570) || check_window(400,801,400,400) ||
           check_window(401,401,200,401);
}
END
    profile=(-mstrict-align)
    compile_graph
    if [[ $1 != --apple-vm ]]; then
        root=$(cd "$here/../../../.." && pwd -P)
        bash "$here/выпустить-жест-листа.sh" > drag.c
        "$llvm/clang" --target=aarch64-none-elf -mgeneral-regs-only -mstrict-align -ffreestanding -fpie -O2 -I "$here" -Dfuma_check_graph=check_drag -c drag.c -o drag.o
        for i in 0 1 2; do
            name=$(jq -er --argjson i "$i" '.[$i]."картина"|select(test("^[А-Яа-яЁё]+$"))' "$book")
            ffmpeg -v error -i "$HOME/Library/Application Support/FUMA/$name.png" -frames:v 1 -vf 'scale=480:480:force_original_aspect_ratio=decrease' -pix_fmt rgb24 "$i.ppm"
        done
        if [[ $1 != --fumos-gpu && $1 != --fumos-live ]]; then source "$here/листы-linux.sh.inc"; fi
        if [[ $1 != --linux-process ]]; then source "$here/листы-gpu.sh.inc"; fi
        exit 0
    fi
    build window
    timeout -s KILL 8 "$vz" --проверить-arm64 "$d/window.Image" | cmp - <(printf "FUMA:VZ:PSCI:OFF\n")
    echo "PASS Apple VM" >&2
    exit 0
fi
clang -O2 -I "$here" -DPRINT_FRAME graph.c -o frame; ./frame > frame.pgm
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
