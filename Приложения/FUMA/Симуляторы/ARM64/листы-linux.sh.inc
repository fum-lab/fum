# Процесс Linux ARM64 на свежем ядре Apple VM. Тот же graph.o, что в гостевой проверке.
sdk="$root/.fum-sdk"
source "$here/выпуск-linux.sh"
check_release
image="$sdk/linux-$release-kvm/Image"
check_image "$image"
(cd "$sdk/linux-build" && shasum -a 256 -c комплект.sha256)
cp "$here/листы-linux.c" main.c
if [[ -n ${FUMA_LINUX_INITRAMFS:-} ]]; then
    [[ $1 == --linux-process && $FUMA_LINUX_INITRAMFS == /* && -d $FUMA_LINUX_INITRAMFS ]]
    cp "$here/../init.S" init.S
else
    : > init.S
fi
cp "$here/жест-листа.h" "$here/положение-листа.h" "$here/движение-листа.h" "$here/снимок-положения.h" .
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
# В initramfs нет devtmpfs. Проверяем регистрацию драйвера до создания узла.
gcc -O2 -Wall -Wextra -Werror -x c -o /tmp/check-kvm - <<'KVM'
#include <fcntl.h>
#include <linux/kvm.h>
#include <stdio.h>
#include <sys/ioctl.h>
#include <unistd.h>
int main(void) {
    int fd = open("/dev/kvm", O_RDWR | O_CLOEXEC);
    if (fd < 0) { perror("open /dev/kvm"); return 1; }
    if (ioctl(fd, KVM_GET_API_VERSION, 0) != KVM_API_VERSION) return 2;
    int vm = ioctl(fd, KVM_CREATE_VM, 0);
    if (vm < 0) { perror("KVM_CREATE_VM"); return 3; }
    close(vm);
    close(fd);
    return 0;
}
KVM
minor=$(awk '$2 == "kvm" {print $1} END {if (!NR) exit 1}' /proc/misc)
if [[ -z $minor ]]; then
    echo FUMA:KVM:UNREGISTERED
else
    [[ $minor =~ ^[0-9]+$ ]] || exit 1
    test -c /dev/kvm || mknod /dev/kvm c 10 "$minor"
    if /tmp/check-kvm; then
        echo FUMA:KVM:CREATED
    else
        echo FUMA:KVM:UNAVAILABLE
    fi
fi
flags=()
if [[ -s init.S ]]; then flags=(-static -s); fi
gcc "${flags[@]}" -O2 -Wall -Wextra -Werror main.c graph.o drag.o -o /tmp/fuma
if [[ -s init.S ]]; then
    # Стабильные имена объектов в таблице символов ELF.
    gcc -c init.S -o /tmp/init.o
    gcc -c -DFUMA_LIVE_CONSOLE init.S -o /tmp/live.o
    gcc -static -nostdlib /tmp/init.o -o /tmp/init
    gcc -static -nostdlib /tmp/live.o -o /tmp/live
    echo FUMA:LIVE
    base64 /tmp/live
    echo FUMA:INIT
    base64 /tmp/init
    echo FUMA:PROGRAM
    base64 /tmp/fuma
    echo FUMA:READY
fi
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
  printf '%s\n' input phases program release main.c init.S жест-листа.h положение-листа.h движение-листа.h снимок-положения.h graph.o drag.o 0.ppm 1.ppm 2.ppm | cpio -o -H newc | gzip -1
} > boot.cpio.gz
"$sdk/bin/fum-linux" "$image" "$d/boot.cpio.gz" --собрать-ядро | tr -d '\r' > "linux-kvm.log"
grep -qx FUMA:OK "linux-kvm.log" || { head -c 600 "linux-kvm.log" >&2; exit 1; }
case "$(grep '^FUMA:KVM:' linux-kvm.log)" in
    FUMA:KVM:UNREGISTERED) echo 'Linux KVM не зарегистрирован, проверяется Linux-процесс' ;;
    FUMA:KVM:UNAVAILABLE) echo 'Linux KVM зарегистрирован, создание VM не подтверждено' ;;
    FUMA:KVM:CREATED) echo 'Linux KVM создал пустую VM без запуска гостя' ;;
    *) echo 'Нет однозначного результата проверки KVM' >&2; exit 1 ;;
esac
sed -n '/^FUMA:FRAMES$/,/^FUMA:END$/p' "linux-kvm.log" | sed '1d;$d' | base64 -D | gzip -dc > "linux-kvm.ppm"
if [[ -n ${FUMA_LINUX_INITRAMFS:-} ]]; then
    mkdir -p minimal/dev minimal/proc
    sed -n '/^FUMA:INIT$/,/^FUMA:PROGRAM$/p' linux-kvm.log | sed '1d;$d' | base64 -D > minimal/init
    sed -n '/^FUMA:PROGRAM$/,/^FUMA:READY$/p' linux-kvm.log | sed '1d;$d' | base64 -D > minimal/program
    chmod 755 minimal/init minimal/program
    cp input 0.ppm 1.ppm 2.ppm minimal/
    # Как в Linux-RV64, исключаем номера узлов, владельца и время хоста из newc.
    pack_sheets() (
        cd minimal
        local names=(init program "$@" dev proc 0.ppm 1.ppm 2.ppm)
        printf '%s\n' "${names[@]}" | cpio -o -H newc |
            perl -0777 -e '
                use strict;
                my $data = <STDIN>;
                my ($pos,$ino) = (0,0);
                for my $name (@ARGV,"TRAILER!!!") {
                    die "newc header" unless substr($data,$pos,6) eq "070701";
                    my $size = hex substr($data,$pos+54,8);
                    my $len = hex substr($data,$pos+94,8);
                    die "newc name" unless substr($data,$pos+110,$len) eq "$name\0";
                    my $mode = $name eq "TRAILER!!!" ? 0 :
                        $name =~ /^(dev|proc)$/ ? 0040755 :
                        $name =~ /^(init|program)$/ ? 0100755 : 0100644;
                    substr($data,$pos+6,32) = sprintf "%08x%08x%016x", ++$ino,$mode,0;
                    substr($data,$pos+46,8) = "0" x 8;
                    substr($data,$pos+62,16) = "0" x 16;
                    $pos = (($pos+110+$len+3)&~3) + (($size+3)&~3);
                }
                die "newc tail" if $pos>length($data) || substr($data,$pos) =~ /[^\0]/;
                print $data;
            ' "${names[@]}" | gzip -n -1
    )
    pack_sheets input > minimal.gz
    "$sdk/bin/fum-linux" "$image" "$d/minimal.gz" '' > console.raw
    # Консоль Linux добавляет CR перед LF, в том числе внутри RGB.
    node <<'COMPARE'
const fs = require('node:fs');
const assert = require('node:assert/strict');
const raw = fs.readFileSync('console.raw').toString('latin1').replace(/\r\n/g, '\n');
const end = 'FUMA:OK\n';
assert.ok(raw.endsWith(end));
assert.ok(Buffer.from(raw.slice(0, -end.length), 'latin1').equals(fs.readFileSync('linux-kvm.ppm')));
COMPARE
    sed -n '/^FUMA:LIVE$/,/^FUMA:INIT$/p' linux-kvm.log | sed '1d;$d' | base64 -D > minimal/init
    test -s minimal/init
    pack_sheets > live.gz
fi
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
if [[ -n ${FUMA_LINUX_INITRAMFS:-} ]]; then
    bash "$here/../../macOS/script/проверить-свайп.sh" "$image" "$d/live.gz"
    (set -C; cat minimal.gz > "$FUMA_LINUX_INITRAMFS/листы.cpio.gz")
    (set -C; cat live.gz > "$FUMA_LINUX_INITRAMFS/сеанс.cpio.gz")
    echo 'PASS минимальный initramfs Linux, совпали все 4 кадра'
fi
if [[ -n ${FUMA_LINUX_FRAMES:-} ]]; then
    (set -C; cat linux-kvm.ppm > "$FUMA_LINUX_FRAMES/листы.ppm")
fi
