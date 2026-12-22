# Процесс Linux ARM64 на двух ядрах Apple VM. Тот же graph.o, что в гостевой проверке.
root=$(cd "$here/../../../.." && pwd -P)
sdk="$root/.fum-sdk"
(cd "$sdk/linux-build" && shasum -a 256 -c комплект.sha256)
bash "$here/выпустить-жест-листа.sh" > drag.c
"$llvm/clang" --target=aarch64-none-elf -mgeneral-regs-only -mstrict-align -ffreestanding -fpie -O2 -I "$here" -Dfuma_check_graph=check_drag -c drag.c -o drag.o
cp "$here/листы-linux.c" main.c
cp "$here/жест-листа.h" .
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
test "$(uname -r)" = 7.3.7-fuma
test -c /dev/null || mknod /dev/null c 1 3
gcc -O2 -Wall -Wextra -Werror main.c graph.o drag.o -o /tmp/fuma
/tmp/fuma --phases < /phases > /tmp/stream.ppm
printf '96 120 0 0\n96 120 0 0\n96 120 -60 0\n96 120 0 0\n96 120 0 0\n96 120 60 0\n' | /tmp/fuma > /tmp/steps.ppm
cmp /tmp/stream.ppm /tmp/steps.ppm
echo FUMA:FRAMES
/tmp/fuma | gzip -1 | base64
echo FUMA:END
END
chmod +x program
{ cat "$sdk/linux-build/комплект.cpio.gz"
  printf '%s\n' input phases program main.c жест-листа.h graph.o drag.o 0.ppm 1.ppm 2.ppm | cpio -o -H newc | gzip -1
} > boot.cpio.gz
for kernel in linux-7.3.7 linux-kvm; do
    "$sdk/bin/fum-linux" "$sdk/$kernel/Image" "$d/boot.cpio.gz" --собрать-ядро | tr -d '\r' > "$kernel.log"
    grep -qx FUMA:OK "$kernel.log" || { head -c 600 "$kernel.log" >&2; exit 1; }
    sed -n '/^FUMA:FRAMES$/,/^FUMA:END$/p' "$kernel.log" | sed '1d;$d' | base64 -D | gzip -dc > "$kernel.ppm"
done
cmp linux-7.3.7.ppm linux-kvm.ppm
if [[ $1 == --apple-vm-gpu ]]; then
    test "$(wc -c < linux-kvm.ppm)" -eq "$((4*(640*480*3+15)))"
    return 0
fi
test "$(wc -c < linux-kvm.ppm)" -eq "$((3*(800*570*2+400*801+640*480)+4*15))"
cmp <(head -c 1368015 linux-kvm.ppm) <(tail -c 1368015 linux-kvm.ppm)
shasum -a 256 linux-kvm.ppm
echo 'PASS Linux ARM64, 4 кадра на каждом ядре'
