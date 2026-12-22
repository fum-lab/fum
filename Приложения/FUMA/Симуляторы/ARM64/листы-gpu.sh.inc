# В одном сеансе показываем листы и сверяем каждый буфер с кадром процесса Linux.
cat > gpu.S <<'END'
#include "загрузка.S"
.section .bss.stack,"aw",@nobits
.balign 16
.zero 65536
.LwindowStackEnd:
.section .rodata
.global photos, expected
photos:
END
: > photos.inc
: > expected.rgb
offset=0
for i in 0 1 2; do
    read -r sw sh < <(sed -n '2p;2q' "$i.ppm")
    [[ "$sw" =~ ^[0-9]+$ && "$sh" =~ ^[0-9]+$ ]]
    (( sw>0 && sw<=480 && sh>0 && sh<=480 ))
    bytes=$((sw*sh*3))
    tail -c "$bytes" "$i.ppm" > "$i.rgb"
    test "$(wc -c < "$i.rgb")" -eq "$bytes"
    printf '.incbin "%s.rgb"\n' "$i" >> gpu.S
    printf '{%d,%d,%d},\n' "$offset" "$sw" "$sh" >> photos.inc
    offset=$((offset+bytes))
    dd if=linux-kvm.ppm bs=921615 skip="$i" count=1 2>/dev/null | tail -c 921600 >> expected.rgb
done
test "$(wc -c < expected.rgb)" -eq "$((3*921600))"
printf 'expected:\n.incbin "expected.rgb"\n' >> gpu.S
cat > gpu.c <<'END'
#include "жест-листа.h"
extern int compose_sheet(unsigned, unsigned, unsigned, const unsigned char *, unsigned, unsigned, unsigned char *, unsigned);
__attribute__((visibility("hidden"))) extern const unsigned char photos[], expected[];
static const struct { unsigned offset, w, h; } images[] = {
#include "photos.inc"
};
static const struct { int phase, dx, dy, target; } events[] = {
    {0,-20,1,0}, {1,-39,0,0}, {1,-1,0,1}, {1,-100,0,1}, {4,-90,0,1},
    {0,0,20,1}, {1,90,1,1}, {2,0,0,1},
    {0,-50,0,1}, {3,-80,0,1}, {1,-90,0,1},
    {0,-30,0,1}, {1,-30,0,2}, {0,-90,0,0}, {0,90,0,2}, {0,-90,0,0}
};
unsigned fuma_window_gpu(unsigned char *dst, unsigned step) {
    static FumSheetState state;
    unsigned count=sizeof events/sizeof events[0];
    if (step>=count) return 0;
    if (!step) state=fum_sheet_start(0,3);
    if (step==2) {
        FumSheetState before=state;
        if (fum_sheet_event(&state,1,-65537,0)!=-1) return 0;
        for (unsigned i=0;i<5;i++) if (state.values[i]!=before.values[i]) return 0;
    }
    int64_t page=fum_sheet_event(&state,events[step].phase,events[step].dx,events[step].dy);
    if (page!=events[step].target) return 0;
    if (!compose_sheet(page,640,480,photos+images[page].offset,images[page].w,images[page].h,dst,4)) return 0;
    for (unsigned i=0;i<640*480;i++)
        for (unsigned k=0;k<3;k++)
            if (dst[4*i+k]!=expected[page*921600+3*i+2-k]) return 0;
    return count;
}
END
"$llvm/clang" --target=aarch64-none-elf -mstrict-align -mgeneral-regs-only -ffreestanding -fpie -O2 \
    -Wall -Wextra -Werror -I "$here" -c gpu.c -o gpu.o
"$llvm/llvm-readelf" -r graph.o drag.o gpu.o > graph.relocations
if grep -E "R_AARCH64_ABS(64|32|16)" graph.relocations; then
    echo "Абсолютный адрес в перемещаемом графе" >&2
    exit 1
fi
"$llvm/clang" --target=aarch64-none-elf -I "$here" -I "$root/fuma/packages/три-исполнителя/ARM64" -DFUMA_WINDOW_GPU -DFUMA_VZ -DFUMA_VZ_PCI \
    -DFUMA_EXPECTED_PCI=0x1050 -DFUMA_EXPECTED=11 -DFUMA_VZ_BLOCK -DFUMA_VZ_GPU \
    -DFUMA_EXPECTED_PCI_CAPS=7 -DFUMA_GPU_CAPSETS=0 -DFUMA_GPU_DISPLAY_WIDTH=640 \
    -DFUMA_GPU_RESOURCE_FORMAT=2 -c gpu.S -o boot.o
"${link[@]}" -m aarch64elf -T "$here/размещение-интерпретатора-vz.ld" boot.o graph.o drag.o gpu.o -o gpu.elf
"$llvm/llvm-objcopy" -O binary gpu.elf gpu.Image
truncate -s "$(od -An -tu8 -j16 -N8 gpu.Image | tr -d '[:space:]')" gpu.Image
timeout -s KILL 8 "$vz" --проверить-arm64 "$d/gpu.Image" --графика | cmp - <(printf 'FUMA:VZ:PSCI:OFF\n')
echo "PASS VirtIO GPU 640×480, один сеанс, 16 событий с накоплением, отменой и инерцией"
