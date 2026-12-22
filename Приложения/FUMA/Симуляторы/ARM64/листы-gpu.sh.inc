# Сопоставляем буфер перед отправкой VirtIO GPU с потоком процесса Linux.
"$llvm/llvm-readelf" -r graph.o > graph.relocations
if grep -E "R_AARCH64_ABS(64|32|16)" graph.relocations; then
    echo "Абсолютный адрес в перемещаемом графе" >&2
    exit 1
fi
cat > gpu.c <<'END'
extern int compose_sheet(unsigned, unsigned, unsigned, const unsigned char *, unsigned, unsigned, unsigned char *, unsigned);
__attribute__((visibility("hidden"))) extern const unsigned char photo[], expected[];
int fuma_window_gpu(unsigned char *dst) {
    if (!compose_sheet(PAGE,640,480,photo,SW,SH,dst,4)) return 0;
    for (unsigned i=0;i<640*480;i++)
        for (unsigned k=0;k<3;k++)
            if (dst[4*i+k]!=expected[3*i+2-k]) return 0;
    return 1;
}
END
cat > gpu.S <<'END'
#include "загрузка.S"
.section .bss.stack,"aw",@nobits
.balign 16
.zero 65536
.LwindowStackEnd:
.section .rodata
.global photo, expected
photo:
.incbin "photo.rgb"
expected:
.incbin "expected.rgb"
END
for i in 0 1 2; do
    read -r sw sh < <(sed -n '2p;2q' "$i.ppm")
    [[ "$sw" =~ ^[0-9]+$ && "$sh" =~ ^[0-9]+$ ]]
    tail -c "$((sw*sh*3))" "$i.ppm" > photo.rgb
    dd if=linux-kvm.ppm bs=921615 skip="$i" count=1 2>/dev/null | tail -c 921600 > expected.rgb
    test "$(wc -c < expected.rgb)" -eq 921600
    "$llvm/clang" --target=aarch64-none-elf -mstrict-align -mgeneral-regs-only -ffreestanding -fpie -O2 \
        -Wall -Wextra -Werror -DPAGE="$i" -DSW="$sw" -DSH="$sh" -c gpu.c -o gpu.o
    "$llvm/clang" --target=aarch64-none-elf -I "$here" -I "$root/fuma/packages/три-исполнителя/ARM64" -DFUMA_WINDOW_GPU -DFUMA_VZ -DFUMA_VZ_PCI \
        -DFUMA_EXPECTED_PCI=0x1050 -DFUMA_EXPECTED=11 -DFUMA_VZ_BLOCK -DFUMA_VZ_GPU \
        -DFUMA_EXPECTED_PCI_CAPS=7 -DFUMA_GPU_CAPSETS=0 -DFUMA_GPU_DISPLAY_WIDTH=640 \
        -DFUMA_GPU_RESOURCE_FORMAT=2 -c gpu.S -o boot.o
    "${link[@]}" -m aarch64elf -T "$here/размещение-интерпретатора-vz.ld" boot.o graph.o gpu.o -o gpu.elf
    "$llvm/llvm-objcopy" -O binary gpu.elf gpu.Image
    truncate -s "$(od -An -tu8 -j16 -N8 gpu.Image | tr -d '[:space:]')" gpu.Image
    timeout -s KILL 8 "$vz" --проверить-arm64 "$d/gpu.Image" --графика | cmp - <(printf 'FUMA:VZ:PSCI:OFF\n')
    echo "PASS VirtIO GPU 640×480, лист $i"
done
