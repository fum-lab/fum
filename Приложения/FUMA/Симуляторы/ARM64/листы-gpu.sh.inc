# Передача между загрузками FUMOS через отдельную страницу VirtIO Block.
if [[ $1 != --fumos-live ]]; then
# Копирование и обнуление расширенного SheetView в госте без libc.
"$llvm/clang" --target=aarch64-none-elf -mstrict-align -mgeneral-regs-only -ffreestanding -fpie -O2 \
    -ffunction-sections -fdata-sections -c "$here/../../../../fuma/packages/три-исполнителя/среда-гостя.c" -o guest.o
"$llvm/llvm-objcopy" --only-section=.text.memcpy --only-section=.text.memset guest.o memory.o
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
#ifdef CHECK_EDIT
    if (!draw(&v,0,35004,97,0)) return 1;
#endif
    return !(draw(&v,0,0,-17,0) && draw(&v,0,-90,0,1) &&
             draw(&v,0,0,-23,1) && draw(&v,0,-90,0,2) &&
             draw(&v,0,0,-31,2) && draw(&v,0,-20,1,2) && view_encode(raw,&v));
}
// Сравниваем видимые строки с верхом того же листа до продолжения жеста.
static int visible_scroll(SheetView *v) {
    static unsigned char top[160*241*3];
    SheetView initial={.gesture=fum_sheet_start(2,3)};
    if (!compose_sheet(&initial,160,241,rgb,1,1,top,3) ||
        !compose_sheet(v,160,241,rgb,1,1,pixels,3) || v->scroll[2]!=31) return 0;
    unsigned different=0,ink=0;
    for (unsigned i=0;i<160*(120-31)*3;i++) {
        if (pixels[i]!=top[i+31*160*3]) return 0;
        different+=pixels[i]!=top[i];
        ink+=pixels[i]!=255;
    }
    return different && ink;
}
int resume_view(unsigned char *raw,unsigned len) {
    SheetView v;
    if (len!=VIEW_BYTES || !view_decode(&v,raw)) return 3;
#ifdef CHECK_EDIT
    if (!v.text[0].edited || !v.text[0].length || v.text[0].bytes[0]!='a' || v.point[0]!=2) return 1;
#endif
    return !(v.gesture.values[0]==2 && v.gesture.values[3]==-20 &&
             v.scroll[0]==17 && v.scroll[1]==23 && v.scroll[2]==31 &&
             visible_scroll(&v) && draw(&v,1,-40,0,0) && draw(&v,0,-90,0,1) && draw(&v,0,-90,0,2));
}
END
edit=()
if [[ $1 == --fumos-gpu ]]; then edit=(-DCHECK_EDIT); fi
"$llvm/clang" --target=aarch64-none-elf -mstrict-align -mgeneral-regs-only -ffreestanding -fpie -O2 \
    -Wall -Wextra -Werror -I "$here" ${edit[@]+"${edit[@]}"} -c resume.c -o resume.o
"${link[@]}" -m aarch64elf -r ../graph.o ../drag.o ../memory.o resume.o -o graph.o
page_run() {
    local name=$1
    shift
    timeout -s KILL 8 "$vz" --проверить-arm64 "$PWD/$name.Image" "$PWD/view.raw" "$@" |
        cmp - <(printf 'FUMA:VZ:PSCI:OFF\n')
}
truncate -s 4096 view.raw
build save -DFUMA_VZ_WRITE
page_run save --запись
if [[ $1 == --apple-vm-gpu ]]; then cmp view.raw ../linux-kvm.view; fi
cp view.raw ../saved.raw
build read -Dfuma_check_graph=resume_view
page_run read
cmp view.raw ../saved.raw
if [[ $1 == --apple-vm-gpu ]]; then cmp view.raw ../linux-kvm.view; fi
printf 'x' | dd of=view.raw bs=1 seek=28 conv=notrunc 2>/dev/null
build damaged -Dfuma_check_graph=resume_view -DFUMA_GRAPH_REJECTION=3
page_run damaged
echo "PASS FUMOS VirtIO Block, сдвиг текста 31 пиксель, продолжение жеста, отказ при порче"
)
fi
# В одном сеансе показываем листы и сверяем каждый буфер с прямым рендером или кадром Linux.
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
assembly=gpu.S
source "$here/картины.sh.inc"
: > expected.rgb
for i in 0 1 2; do
    if [[ $1 == --apple-vm-gpu ]]; then
        dd if=linux-kvm.ppm bs=921615 skip="$i" count=1 2>/dev/null | tail -c 921600 >> expected.rgb
    fi
done
if [[ $1 == --fumos-live ]]; then
    [[ $FUMA_VZ_OUT == /* && -d $FUMA_VZ_OUT ]]
    "$llvm/clang" --target=aarch64-none-elf -I "$here" -I "$root/fuma/packages/три-исполнителя/ARM64" -DFUMA_WINDOW_GPU -DFUMA_VZ -DFUMA_VZ_PCI -DFUMA_EXPECTED_PCI=0x1043 -DFUMA_EXPECTED=11 -DFUMA_VZ_BLOCK -DFUMA_VZ_CONSOLE -c gpu.S -o serialboot.o
    "$llvm/clang" --target=aarch64-none-elf -mstrict-align -mgeneral-regs-only -ffreestanding -fpie -O2 -Wall -Wextra -Werror -I "$here" -I . -c "$here/консоль-vz.c" -o serial.o
    "${link[@]}" -m aarch64elf -T "$here/размещение-интерпретатора-vz.ld" serialboot.o serial.o graph.o drag.o -o serial.elf
    "$llvm/llvm-objcopy" -O binary serial.elf serial.Image
    truncate -s "$(od -An -tu8 -j16 -N8 serial.Image | tr -d '[:space:]')" serial.Image
    mv serial.Image FUMOS.Image
    bash "$here/../../macOS/script/проверить-свайп.sh" "$d/FUMOS.Image"
    printf '\0' > "$d/shift.initrd"
    FUMA_CHECK_LINUX=0 timeout 25 wish "$here/../../macOS/script/проверить-слои-shift.tcl" \
        "$d/FUMOS.Image" "$d/shift.initrd" "$d/shift.result"
    if ! grep -Fxq PASS "$d/shift.result"; then
        cat "$d/shift.result" >&2
        return 1
    fi
    echo "PASS FUMOS Shift, восемь состояний и три пробы для каждого"
    (set -C; cat FUMOS.Image > "$FUMA_VZ_OUT/FUMOS.Image")
    return 0
fi
flags=()
if [[ $1 == --apple-vm-gpu ]]; then
    test "$(wc -c < expected.rgb)" -eq "$((3*921600))"
    printf 'expected:\n.incbin "expected.rgb"\n' >> gpu.S
else
    flags=(-DFUMA_RESUME)
    printf 'expected:\n.incbin "saved.raw"\n' >> gpu.S
fi
cat > gpu.c <<'END'
#include "снимок-положения.h"
__attribute__((visibility("hidden"))) extern const unsigned char photos[], expected[];
static const struct { unsigned offset, w, h; } images[] = {
#include "photos.inc"
};
#ifndef FUMA_RESUME
static const struct { int phase, dx, dy, target; } events[] = {
    {0,-20,1,0}, {1,-39,0,0}, {1,-1,0,1}, {1,-100,0,1}, {4,-90,0,1},
    {0,0,20,1}, {1,90,1,1}, {2,0,0,1},
    {0,-50,0,1}, {3,-80,0,1}, {1,-90,0,1},
    {0,-30,0,1}, {1,-30,0,2}, {0,-90,0,0}, {0,90,0,2}, {0,-90,0,0}
};
#endif
unsigned fuma_window_gpu(unsigned char *dst, unsigned step) {
    static SheetView view;
#ifdef FUMA_RESUME
    // Первый кадр без события. Затем завершаем начатый на третьем листе жест.
    static const unsigned pages[]={2,0,1,2};
    static unsigned char reference[640*480*3];
    if (step>=sizeof pages/sizeof pages[0]) return 0;
    if (!step) {
        if (!view_decode(&view,expected) || view.gesture.values[0]!=2 ||
            view.gesture.values[3]!=-20 || view.gesture.values[4]!=1) return 0;
    } else if (sheet_event(&view,step==1,step==1?-40:-90,0)!=pages[step]) return 0;
    unsigned page=pages[step];
    SheetView direct={.gesture=fum_sheet_start(page,3),.scroll={17,23,31}};
    if (!page && sheet_event(&direct,0,35004,97)!=0) return 0;
    if (!compose_sheet(&direct,640,480,photos+images[page].offset,images[page].w,images[page].h,reference,3)) return 0;
    const unsigned char *rgb=reference;
    unsigned count=sizeof pages/sizeof pages[0];
#else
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
    const unsigned char *rgb=expected+page*921600;
#endif
    if (!compose_sheet(&view,640,480,photos+images[page].offset,images[page].w,images[page].h,dst,4)) return 0;
    for (unsigned i=0;i<640*480;i++)
        for (unsigned k=0;k<3;k++)
            if (dst[4*i+k]!=rgb[3*i+2-k]) return 0;
    return count;
}
END
"$llvm/clang" --target=aarch64-none-elf -mstrict-align -mgeneral-regs-only -ffreestanding -fpie -O2 \
    -Wall -Wextra -Werror -I "$here" ${flags[@]+"${flags[@]}"} -c gpu.c -o gpu.o
"$llvm/llvm-readelf" -r graph.o drag.o gpu.o > graph.relocations
if grep -E "R_AARCH64_ABS(64|32|16)" graph.relocations; then
    echo "Абсолютный адрес в перемещаемом графе" >&2
    exit 1
fi
"$llvm/clang" --target=aarch64-none-elf -I "$here" -I "$root/fuma/packages/три-исполнителя/ARM64" -DFUMA_WINDOW_GPU -DFUMA_VZ -DFUMA_VZ_PCI \
    -DFUMA_EXPECTED_PCI=0x1050 -DFUMA_EXPECTED=11 -DFUMA_VZ_BLOCK -DFUMA_VZ_GPU \
    -DFUMA_EXPECTED_PCI_CAPS=7 -DFUMA_GPU_CAPSETS=0 -DFUMA_GPU_DISPLAY_WIDTH=640 \
    -DFUMA_GPU_RESOURCE_FORMAT=2 -c gpu.S -o boot.o
"${link[@]}" -m aarch64elf -T "$here/размещение-интерпретатора-vz.ld" boot.o graph.o drag.o gpu.o memory.o -o gpu.elf
"$llvm/llvm-objcopy" -O binary gpu.elf gpu.Image
truncate -s "$(od -An -tu8 -j16 -N8 gpu.Image | tr -d '[:space:]')" gpu.Image
timeout -s KILL 8 "$vz" --проверить-arm64 "$d/gpu.Image" --графика | cmp - <(printf 'FUMA:VZ:PSCI:OFF\n')
if [[ $1 == --fumos-gpu ]]; then
    echo "PASS FUMOS VirtIO GPU 640×480, 4 кадра после восстановления"
else
    echo "PASS VirtIO GPU 640×480, один сеанс, 16 событий с накоплением, отменой и инерцией"
fi
