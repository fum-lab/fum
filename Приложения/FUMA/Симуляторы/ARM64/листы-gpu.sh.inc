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
#include "снимок-положения.h"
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
    static SheetView view;
    unsigned count=sizeof events/sizeof events[0];
    if (step>=count) return 0;
    if (!step) view.gesture=fum_sheet_start(0,3);
    if (step==2) {
        static unsigned char raw[VIEW_BYTES];
        if (!view_encode(raw,&view)) return 0;
        view.gesture=fum_sheet_start(0,3);
        if (!view_decode(&view,raw)) return 0;
        view_put(raw+8,3);
        view_put(raw+40,view_sum(raw));
        if (view_decode(&view,raw)) return 0;
        FumSheetState before=view.gesture;
        if (sheet_event(&view,1,-65537,0)!=-1) return 0;
        for (unsigned i=0;i<5;i++) if (view.gesture.values[i]!=before.values[i]) return 0;
    }
    int64_t page=sheet_event(&view,events[step].phase,events[step].dx,events[step].dy);
    if (page!=events[step].target) return 0;
    if (!compose_sheet(&view,640,480,photos+images[page].offset,images[page].w,images[page].h,dst,4)) return 0;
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
# Передача между загрузками FUMOS через отдельную страницу VirtIO Block.
(
mkdir resume
cd resume
profile=(-DFUMA_VZ_STREAM)
source "$here/граф-vz.sh.inc"
cat > resume.c <<'END'
#include "снимок-положения.h"
static unsigned char pixels[160*241*3];
static const unsigned char rgb[3]={1,2,3};
static int draw(SheetView *v,int phase,int dx,int dy,int page) {
    return sheet_event(v,phase,dx,dy)==page &&
        compose_sheet(v,160,241,rgb,1,1,pixels,3);
}
int fuma_check_graph_write(unsigned char *raw,unsigned len) {
    if (len!=VIEW_BYTES) return 1;
    for (unsigned i=0;i<len;i++) if (raw[i]) return 1;
    SheetView v={.gesture=fum_sheet_start(0,3)};
    return !(draw(&v,0,0,-17,0) && draw(&v,0,-90,0,1) &&
             draw(&v,0,0,-23,1) && draw(&v,0,-90,0,2) &&
             draw(&v,0,0,-31,2) && draw(&v,0,-20,1,2) && view_encode(raw,&v));
}
int resume_view(unsigned char *raw,unsigned len) {
    SheetView v;
    if (len!=VIEW_BYTES || !view_decode(&v,raw)) return 3;
    return !(v.gesture.values[0]==2 && v.gesture.values[3]==-20 &&
             v.scroll[0]==17 && v.scroll[1]==23 && v.scroll[2]==31 &&
             draw(&v,1,-40,0,0) && draw(&v,0,-90,0,1) && draw(&v,0,-90,0,2));
}
END
"$llvm/clang" --target=aarch64-none-elf -mstrict-align -mgeneral-regs-only -ffreestanding -fpie -O2     -Wall -Wextra -Werror -I "$here" -c resume.c -o resume.o
"${link[@]}" -m aarch64elf -r ../graph.o ../drag.o resume.o -o graph.o
page_run() {
    local name=$1
    shift
    timeout -s KILL 8 "$vz" --проверить-arm64 "$PWD/$name.Image" "$PWD/view.raw" "$@" |
        cmp - <(printf 'FUMA:VZ:PSCI:OFF\n')
}
truncate -s 4096 view.raw
build save -DFUMA_VZ_WRITE
page_run save --запись
cmp view.raw ../linux-kvm.view
build read -Dfuma_check_graph=resume_view
page_run read
cmp view.raw ../linux-kvm.view
printf 'x' | dd of=view.raw bs=1 seek=28 conv=notrunc 2>/dev/null
build damaged -Dfuma_check_graph=resume_view -DFUMA_GRAPH_REJECTION=3
page_run damaged
echo "PASS FUMOS VirtIO Block, совпадение с Linux, продолжение жеста, отказ при порче"
)
