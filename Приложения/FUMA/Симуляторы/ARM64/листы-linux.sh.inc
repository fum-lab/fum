# Процесс Linux ARM64 на свежем ядре Apple VM. Тот же graph.o, что в гостевой проверке.
root=$(cd "$here/../../../.." && pwd -P)
sdk="$root/.fum-sdk"
source "$here/выпуск-linux.sh"
check_release
image="$sdk/linux-$release-kvm/Image"
check_image "$image"
(cd "$sdk/linux-build" && shasum -a 256 -c комплект.sha256)
bash "$here/выпустить-жест-листа.sh" > drag.c
"$llvm/clang" --target=aarch64-none-elf -mgeneral-regs-only -mstrict-align -ffreestanding -fpie -O2 -I "$here" -Dfuma_check_graph=check_drag -c drag.c -o drag.o
cp "$here/листы-linux.c" main.c
cp "$here/жест-листа.h" "$here/положение-листа.h" "$here/снимок-положения.h" .
for i in 0 1 2; do
    name=$(jq -er --argjson i "$i" '.[$i]."картина"|select(test("^[А-Яа-яЁё]+$"))' "$book")
    ffmpeg -v error -i "$HOME/Library/Application Support/FUMA/$name.png" -frames:v 1 -vf 'scale=480:480:force_original_aspect_ratio=decrease' -pix_fmt rgb24 "$i.ppm"
done
cat > input <<'END'
800 570 0 0
400 801 -90 0
640 480 -90 0
800 570 -90 0
END
if [[ $1 == --apple-vm-gpu ]]; then
    printf "640 480 0 0\n640 480 -90 0\n640 480 -90 0\n640 480 -90 0\n" > input
fi
cat > phases <<'END'
96 120 -20 0 0
96 120 -39 0 1
96 120 -1 0 1
96 120 -100 0 1
96 120 -90 0 4
96 120 90 0 0
END
cat > program <<'END'
#!/bin/bash
set -euo pipefail
export PATH=/usr/bin:/bin
test "$(uname -r)" = "$(cat /release)-fuma"
test -c /dev/null || mknod /dev/null c 1 3
gcc -O2 -Wall -Wextra -Werror main.c graph.o drag.o -o /tmp/fuma
/tmp/fuma --phases < /phases > /tmp/stream.ppm
printf '96 120 0 0\n96 120 0 0\n96 120 -60 0\n96 120 0 0\n96 120 0 0\n96 120 60 0\n' | /tmp/fuma > /tmp/steps.ppm
cmp /tmp/stream.ppm /tmp/steps.ppm
# 160×241, первые 120 строк текста. Свайп вверх, смена листа, возврат, оба предела.
printf '160 241 0 0 0\n160 241 0 -4 0\n160 241 0 -13 1\n160 241 -90 0 0\n160 241 90 0 0\n160 241 0 -60000 0\n160 241 0 -40 1\n160 241 0 60000 0\n' | /tmp/fuma --phases > /tmp/scroll
# Две части одного жеста по разные стороны перезапуска процесса.
printf '160 241 0 -17 0\n160 241 -90 0 0\n160 241 0 -23 0\n160 241 -90 0 0\n160 241 0 -31 0\n160 241 -20 1 0\n' > /tmp/first
printf '160 241 -40 0 1\n160 241 -90 0 0\n160 241 -90 0 0\n' > /tmp/second
cat /tmp/first /tmp/second | /tmp/fuma --phases > /tmp/full
/tmp/fuma --phases --save /tmp/view.raw < /tmp/first > /tmp/split
/tmp/fuma --phases --restore /tmp/view.raw < /tmp/second >> /tmp/split
cmp /tmp/full /tmp/split
if /tmp/fuma --save /tmp/view.raw < /dev/null; then exit 1; fi
reject() {
    if /tmp/fuma --phases --restore /tmp/bad < /tmp/second > /tmp/out; then exit 1; fi
    test ! -s /tmp/out
}
printf 'x' > /tmp/bad
reject
cat /tmp/view.raw >> /tmp/bad
reject
cp /tmp/view.raw /tmp/bad
printf 'x' | dd of=/tmp/bad bs=1 seek=28 conv=notrunc
reject
echo FUMA:VIEW
base64 /tmp/view.raw
echo FUMA:VIEWEND
echo FUMA:SCROLL
gzip -n -1 < /tmp/scroll | base64
echo FUMA:SCROLLED
echo FUMA:FRAMES
/tmp/fuma | gzip -1 | base64
echo FUMA:END
END
chmod +x program
echo "$kernel_version" > release
{ cat "$sdk/linux-build/комплект.cpio.gz"
  printf '%s\n' input phases program release main.c жест-листа.h положение-листа.h снимок-положения.h graph.o drag.o 0.ppm 1.ppm 2.ppm | cpio -o -H newc | gzip -1
} > boot.cpio.gz
"$sdk/bin/fum-linux" "$image" "$d/boot.cpio.gz" --собрать-ядро | tr -d '\r' > "linux-kvm.log"
grep -qx FUMA:OK "linux-kvm.log" || { head -c 600 "linux-kvm.log" >&2; exit 1; }
sed -n '/^FUMA:FRAMES$/,/^FUMA:END$/p' "linux-kvm.log" | sed '1d;$d' | base64 -D | gzip -dc > "linux-kvm.ppm"
sed -n '/^FUMA:VIEW$/,/^FUMA:VIEWEND$/p' "linux-kvm.log" | sed '1d;$d' | base64 -D > "linux-kvm.view"
sed -n '/^FUMA:SCROLL$/,/^FUMA:SCROLLED$/p' "linux-kvm.log" | sed '1d;$d' | base64 -D | gzip -dc > "linux-kvm.scroll"
test "$(wc -c < linux-kvm.view)" -eq 4096
echo "PASS перезапуск процесса, 9 кадров на актуальном ядре"
node <<'CHECK'
const assert = require('node:assert/strict');
const data = require('node:fs').readFileSync('linux-kvm.scroll');
const header = Buffer.from('P6\n160 241\n255\n');
const stride = 160*3, size = header.length + stride*241;
assert.equal(data.length,8*size);
function rows(frame, y=0, count=241) {
    const start=frame*size+header.length;
    return data.subarray(start+y*stride,start+(y+count)*stride);
}
for (let i=0;i<8;i++) assert.ok(data.subarray(i*size,i*size+header.length).equals(header));
assert.ok(rows(0).equals(rows(1)), 'движение ниже порога');
assert.ok(!rows(0,0,120).equals(rows(2,0,120)), 'текст остался на месте');
assert.ok(rows(0,17,103).equals(rows(2,0,103)), 'смещение на 17 пикселей');
assert.ok(rows(0,120,121).equals(rows(2,120,121)), 'картина сдвинулась');
assert.ok(!rows(2).equals(rows(3)) && rows(2).equals(rows(4)), 'возврат к позиции');
assert.ok(!rows(4).equals(rows(5)) && rows(5).equals(rows(6)), 'нижний предел');
assert.ok(rows(0).equals(rows(7)), 'верхний предел');
console.log('PASS прокрутка, 8 кадров на актуальном ядре');
CHECK
if [[ $1 == --apple-vm-gpu ]]; then
    test "$(wc -c < linux-kvm.ppm)" -eq "$((4*(640*480*3+15)))"
    return 0
fi
test "$(wc -c < linux-kvm.ppm)" -eq "$((3*(800*570*2+400*801+640*480)+4*15))"
cmp <(head -c 1368015 linux-kvm.ppm) <(tail -c 1368015 linux-kvm.ppm)
shasum -a 256 linux-kvm.ppm
echo 'PASS Linux ARM64, 4 кадра на актуальном ядре'
