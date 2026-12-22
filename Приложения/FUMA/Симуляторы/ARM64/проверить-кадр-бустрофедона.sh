#!/bin/bash
set -euo pipefail
[[ $# == 2 && $1 =~ ^[A-Fa-f0-9-]{36}$ && $2 == /* && -x $2 ]] || exit 64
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
node "$here/выпустить-граф-json-a64.mjs" "$graph" "$here/бустрофедон.json" >> graph.c
echo '#undef fuma_check_graph' >> graph.c
xxd -i metrics.atlas >> graph.c
jq -er '"static const unsigned widths[] = {" + (map(tostring)|join(",")) + "};"' metrics.widths >> graph.c
jq -er 'if length != 3 then error("Ожидаются три строфы") else . end | to_entries[] | "static const unsigned char page" + (.key|tostring) + "[] = {" +
  (.value."текст"|explode|map(if .==10 then 255 elif .>=32 and .<=126 then .-32 elif .>=1024 and .<=1119 then .-929 else error("Нет символа в атласе") end)|map(tostring)|join(",")) + "};"' "$book" >> graph.c
echo '#include "кадр-бустрофедона.h"' >> graph.c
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
