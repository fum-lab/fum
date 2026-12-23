#!/bin/bash
set -euo pipefail
[[ $# == 1 && $1 == /* && -d $1 ]] || exit 64
cd "$(dirname "$0")/../../../.."
arm=Приложения/FUMA/Симуляторы/ARM64
d=$(cd "$1" && pwd -P)
root=$(pwd -P)
if [[ $d == "$root" || $d == "$root/"* || -n $(find "$d" -mindepth 1 -maxdepth 1 -print -quit) ]]; then
    echo "Для сборки нужен пустой каталог вне дерева FUM" >&2
    exit 64
fi
here="$PWD/$arm"; book="$PWD/fuma/packages/текстовый-буфер/картины.json"; font="$PWD/Приложения/FUMA/Операторы/Шрифт/Ресурсы/Canada1500-Regular.ttf"; cd "$d"
source "$here/состав-листов.sh.inc"
sheet_sources "$here" > inputs.sha256
check_fuma_suite() {
    local status=0 expected=${3:-0}
    node "$here/выпустить-граф-json-a64.mjs" "$1" "$2" --тесты-fuma > suite.c
    local count
    count=$(jq -er 'length' "$2")
    [[ $(grep -c ' = fuma_assert(' suite.c) == "$count" &&
       $(grep -c ' = fuma_test_step(' suite.c) == "$count" ]] || {
        echo "Не все примеры $2 проходят через оба графа проверки FUMA" >&2
        return 1
    }
    echo 'int main(void) { return fuma_check_graph(); }' >> suite.c
    xcrun clang -O2 -Werror -I "$here" suite.c -o check-suite
    ./check-suite || status=$?
    if [[ $status != "$expected" ]]; then
        echo "Ошибка FUMA в $2, ожидался код $expected, получен $status" >&2
        return 1
    fi
    echo "PASS FUMA $(basename "$2") код $status"
}
# В позициях 2 и 4 намеренные расхождения. После успеха в позиции 5 остаётся первое.
check_fuma_suite "$root/fuma/packages/сверка-результата-теста/определение.json" "$here/две-ошибки-сверки.json" 2
check_fuma_suite "$root/fuma/packages/текстовый-буфер/навигация-листа.fuma" "$here/навигация-листа.json"
sheet_images "$here" > картины.sha256
xcrun swiftc -parse-as-library -swift-version 6 -D FUMA_MEDIA_EDITOR "$here/ПодготовкаШрифта.swift" -o font
./font "$font" font.bin metrics
# Расширение только для листов. Старые профили CoreText сохраняют свои номера.
sheet_window_graph "$here" --символы-листа > symbols
printf '#define FUM_SHEET_SYMBOLS %d\n' "$(wc -l < symbols)" > graph.c
echo 'static const unsigned sheet_symbols[] = {' >> graph.c
while read -r point symbol size baseline; do
    printf '%d,\n' "$point" >> graph.c
    advance=$(hb-shape "$font" "$symbol" --font-size=1000 --output-format=json |
        jq -er 'select(length==1) | .[0] | select(.g!=".notdef" and .ax>0) | .ax')
    advance=$(((advance*size+15)/30))
    hb-view "$font" "$symbol" --font-size="$size" --font-extents="$baseline,$((40-baseline)),0" --margin=0,36,0,4 \
        --background=000000 --foreground=ffffff -O png |
        ffmpeg -nostdin -v error -i pipe:0 -vf crop=40:40:0:0 -pix_fmt gray -f rawvideo - > symbol.mask
    [[ $(wc -c < symbol.mask) == 1600 ]]
    cat symbol.mask >> metrics.atlas
    jq --argjson advance "$advance" '.+[$advance]' metrics.widths > extended.widths
    mv extended.widths metrics.widths
done < symbols
echo '};' >> graph.c
echo '#define fuma_check_graph check_ranges' >> graph.c
sheet_window_graph "$here" >> graph.c
echo '#undef fuma_check_graph' >> graph.c
xxd -i metrics.atlas >> graph.c
jq -er '"static const unsigned widths[] = {" + (map(tostring)|join(",")) + "};"' metrics.widths >> graph.c
jq -e 'length == 3 and all(.[]; ."текст"|type == "string" and length > 0)' "$book" >/dev/null
for index in 0 1 2; do
    jq -jr --argjson i "$index" '.[$i]."текст"' "$book" > "page$index"
    xxd -i "page$index" >> graph.c
done
echo '#include "кадр-бустрофедона.h"' >> graph.c
cat >> graph.c <<'END'
#include "растр-окна.h"
#include "композиция-окна.h"
#include "проверка-окна.h"
int fuma_check_graph(void) {
    return paint() || check_scroll() || check_pointer() || check_window(801,570,400,570) || check_window(400,801,400,400) ||
           check_window(401,401,200,401);
}
END
# До раздачи комплекта проверяем сам кадр, даже если ни один гость не запущен.
bash "$here/выпустить-жест-листа.sh" > drag.c
xcrun clang -O2 -Werror -I "$here" -Dfuma_check_graph=check_drag -c drag.c -o check-drag.o
xcrun clang -O0 -Werror -I "$here" -I . check-drag.o -x c - -o check-window <<'END'
#include "graph.c"
int main(void) { return fuma_check_graph(); }
END
./check-window || { echo "Не прошла проверка общего кадра FUMOS" >&2; exit 1; }
# Два соседних листа разных цветов. Проверяем каждый пиксель и сохранность
# положения до отпускания, включая возврат через ноль и переход через край.
cat > motion.c <<'END'
#include <string.h>
#include "движение-листа.h"
static unsigned draws[3];
static int pattern(SheetView *v,unsigned w,unsigned h,unsigned char *out) {
    for (unsigned y=0;y<h;y++) for (unsigned x=0;x<w;x++) {
        *out++=v->gesture.values[0];
        *out++=x;
        *out++=y;
    }
    return 1;
}
static int reject;
static int fill(SheetView *v,unsigned w,unsigned h,unsigned char *out) {
    unsigned page=v->gesture.values[0];
    draws[page]++;
    memset(out,1+page+v->scroll[page],w*h*3);
    if ((reject==1 && page) || (reject==2 && !page)) return 0;
    return 1;
}
int main(void) {
    SheetView v={.gesture=fum_sheet_start(0,3)};
    SheetView arrows=v;
    if (sheet_event(&arrows,0,35081,0)!=0 || arrows.dy!=-60 || arrows.key) return 21;
    arrows.dy=0;
    if (sheet_event(&arrows,0,35081+4096,0)!=0 || arrows.dy) return 22;
    if (sheet_event(&arrows,0,35082,0)!=0 || arrows.dy!=60 || arrows.key) return 23;
    if (sheet_event(&arrows,0,35079+1024,0)!=1 || arrows.key || arrows.dy) return 24;
    if (sheet_event(&arrows,0,35079+1024+4096,0)!=1) return 25;
    if (sheet_event(&arrows,0,35080+1024,0)!=0 || arrows.key) return 26;
    if (sheet_event(&arrows,0,35079,0)!=0 || arrows.key!=79) return 27;
    unsigned char before[sizeof v],dst[120*3*2];
    memcpy(before,&v,sizeof v);
    for (int x=-100;x<=100;x++) {
        int shift=(x>-8 && x<8)?0:x;
        if (!sheet_motion(&v,120,2,50000+x,0,dst,fill) || memcmp(before,&v,sizeof v)) return 1;
        for (int k=0;k<720;k++) {
            int col=(k/3)%120;
            if (dst[k]!=(col<shift?3:col>=120+shift?2:1)) return 2;
        }
    }
    if (draws[1]!=1 || draws[2]!=1) return 3;
    // Вне 15 кадров мёртвой зоны текущий лист нужен один раз для обеих сторон.
    if (draws[0]>16) return 8;
    memset(dst,0,sizeof dst);
    if (!sheet_motion(&v,120,2,50030,0,dst,fill) || dst[90]!=1) return 9;
    if (!sheet_motion(&v,119,2,50030,0,dst,fill) || draws[2]!=2) return 4;
    v.scroll[2]=9;
    if (!sheet_motion(&v,119,2,50031,0,dst,fill) || dst[0]!=12) return 5;
    reject=1;
    if (sheet_motion(&v,119,2,49969,0,dst,fill)) return 6;
    reject=0;
    if (!sheet_motion(&v,119,2,50031,0,dst,fill) || dst[0]!=12) return 7;
    reject=2;
    v.scroll[0]=5;
    if (sheet_motion(&v,119,2,50031,0,dst,fill)) return 10;
    reject=0;
    if (!sheet_motion(&v,119,2,50031,0,dst,fill) || dst[93]!=6) return 11;
    if (!sheet_motion(&v,120,2,0,0,dst,fill) ||
        !sheet_motion(&v,120,2,49992,0,dst,fill) || sheet_strip!=-8) return 12;
    if (!sheet_motion(&v,120,2,0,0,dst,fill) ||
        !sheet_motion(&v,119,2,49992,0,dst,fill) || sheet_strip) return 13;
    if (!sheet_motion(&v,120,2,0,0,dst,fill)) return 14;
    v.point[0]++;
    if (!sheet_motion(&v,120,2,50008,0,dst,fill) || sheet_strip) return 15;
    if (!sheet_motion(&v,120,2,0,0,dst,fill)) return 16;
    unsigned char saved[sizeof v];
    memcpy(saved,&v,sizeof v);
    if (!sheet_motion(&v,120,2,34816,34816,dst,fill) ||
        memcmp(saved,&v,sizeof v)) return 30;
    if (!sheet_motion(&v,120,2,50008,0,dst,fill) || sheet_strip!=8) return 16;
    // Вне полосы выходной буфер должен остаться нетронутым.
    for (int sign=-1;sign<=1;sign+=2) {
        if (!sheet_motion(&v,120,2,0,0,dst,pattern)) return 17;
        int offsets[]={0,8,105,19,120,8};
        for (int k=1;k<=5;k++) {
            int delta=sign*(offsets[k]-offsets[k-1]),dx=60000+sign*offsets[k];
            unsigned width=delta<0?-delta:delta;
            char kind;
            memset(dst,255,sizeof dst);
            if (sheet_packet(&v,120,2,dx,0,dst,pattern,&kind)!=width ||
                kind!=(delta<0?'L':'R')) return 18;
            for (unsigned i=width*6;i<sizeof dst;i++) if (dst[i]!=255) return 19;
            for (unsigned i=0;i<width*2;i++) {
                int screen=(delta<0?120-width:0)+i%width;
                int source=screen-sign*offsets[k];
                int page=source<0?2:source>=120?1:0;
                if (dst[3*i]!=page || dst[3*i+1]!=(source+120)%120 ||
                    dst[3*i+2]!=i/width) return 20;
            }
        }
    }
    return !sheet_motion(&v,120,2,-100,0,dst,fill) || v.gesture.values[0]!=1;
}
END
xcrun clang -O2 -I "$here" motion.c check-drag.o -o motion
./motion
for i in 0 1 2; do
    png_file=$(sheet_image_path "$book" "$i")
    ffmpeg -v error -i "$png_file" -frames:v 1 \
        -vf "scale='min(iw,2048)':'min(ih,2048)':force_original_aspect_ratio=decrease:flags=lanczos" \
        -pix_fmt rgb24 "$i.ppm"
done
check_sheet_sources "$here" inputs.sha256
check_sheet_images "$here" картины.sha256
sheet_manifest > комплект.sha256
