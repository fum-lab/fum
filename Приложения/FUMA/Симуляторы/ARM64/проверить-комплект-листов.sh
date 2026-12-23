#!/bin/bash
# Запуск с путём к каталогу common завершённой сборки.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd -P)
source "$here/состав-листов.sh.inc"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir "$tmp/копия" "$tmp/приём"
export FUMA_SHEETS=$(cd "$tmp/копия" && pwd -P)
for leaf in "${sheet_files[@]}" комплект.sha256; do
    cp "$1/$leaf" "$FUMA_SHEETS/"
done
приём() {
    bash -euo pipefail -c 'here=$1; cd "$2"; source "$here/комплект-листов.sh.inc"' _ "$here" "$tmp/приём"
}
отказ() {
    if приём 2>"$tmp/ошибка"; then echo "Принят испорченный комплект" >&2; exit 1; fi
    grep -Fq "$1" "$tmp/ошибка" || { cat "$tmp/ошибка" >&2; exit 1; }
}
приём
# Проверяем координаты готового комплекта, включая прокрутку до каждой строки.
xcrun clang -O0 -Werror -I "$here" -Dfuma_check_graph=check_drag -c "$tmp/приём/drag.c" -o "$tmp/drag.o"
xcrun clang -O0 -Werror -I "$tmp/приём" -I "$here" "$tmp/drag.o" -x c - -o "$tmp/folds" <<'FOLDS'
#include <stdio.h>
#include "graph.c"
// Четыре слова по 1…4 знака, три разделителя, поле 1…10 знаков.
// Эталон перебирает все окончания слов, включая точное попадание в край.
static int check_words(unsigned code, unsigned breaks, int width, unsigned scale) {
    cursor=failed=0;
    unsigned n=0;
    char chars[19];
    for (unsigned i=0;i<4;i++) {
        if (i) chars[n++]=(breaks & (1u<<(i-1))) ? '\n' : ' ';
        unsigned length=1+((code>>(2*i))&3);
        while (length--) chars[n++]='a';
    }
    unsigned advance[19];
    Value steps=reserve(ARRAY,n), spaces=reserve(ARRAY,n);
    if (failed) return 1;
    for (unsigned i=0;i<n;i++) {
        advance[i]=scale==1 ? 1 : (chars[i]==' ' ? 500 : 1250);
        cells[steps.data+i]=chars[i]=='\n' ? (Value){0,0,NIL} : (Value){advance[i],0,INT};
        cells[spaces.data+i]=(Value){chars[i]==' ',0,BOOL};
    }
#define FIELD(s) text(s,sizeof(s)-1)
    Value fields[]={FIELD("продвижения"),steps,FIELD("пробелы"),spaces,
                    FIELD("ширина"),{width,0,INT},FIELD("масштаб"),{scale,0,INT}};
#undef FIELD
    Value input=reserve(OBJECT,4);
    if (failed) return 1;
    for (unsigned i=0;i<8;i++) cells[input.data+i]=fields[i];
    Value lines=graph_main(input);
    if (failed || lines.kind!=ARRAY) return 1;
    int x=0, dir=1;
    unsigned start=0, row=0;
    while (start<n) {
        unsigned room=dir>0 ? width-x : x;
        unsigned end=start, used=0, prefix=start;
        for (unsigned i=start;i<n;i++) {
            if (chars[i]=='\n' || used+advance[i]>room*scale) break;
            used+=advance[i];
            prefix=i+1;
            if (i+1==n || chars[i+1]!='a') end=i+1;
        }
        // Берём префикс длинного слова, но хотя бы одну графему.
        if (end==start) end=prefix>start ? prefix : start+1;
        if (end<=start || end>n || row>=lines.count) return 1;
        unsigned ink=0;
        for (unsigned j=start;j<end;j++) ink+=advance[j];
        int next=x+dir*(int)(ink/scale>room ? room : ink/scale);
        if (end<n && chars[end]==' ') end++;
        int expected[]={start,end,x,next,dir};
        Value line=cells[lines.data+row++];
        if (line.kind!=ARRAY || line.count!=5) return 1;
        for (unsigned i=0;i<5;i++) {
            Value actual=cells[line.data+i];
            if (actual.kind!=INT || actual.data!=expected[i]) {
                fprintf(stderr,"Масштаб %u, строка %u, поле %u: ожидалось %d, получено %lld\n",
                        scale,row,i,expected[i],(long long)actual.data);
                return 1;
            }
        }
        start=end;
        if (start<n && chars[start]=='\n') { start++; x=0; dir=1; }
        else { x=next; dir=-dir; }
    }
    return row!=lines.count;
}
static int check_folds(unsigned width) {
    unsigned char strip[520*40];
    unsigned next=0, rows=0;
    // В строфе один скаляр на графему. Для пробелов и переводов достаточно первого байта.
    unsigned char text[sizeof page0];
    unsigned count=0;
    for (unsigned j=0; j<sizeof page0; ++j)
        if ((page0[j]&0xc0)!=0x80) text[count++]=page0[j];
    int origin=16, direction=1;
    for (unsigned i=0; i<sizeof page0; ++i) {
        RasterChoice r={.tap=1,.y=20};
        unsigned n=raster_choice(page0,sizeof page0,width,40*i,strip,width,width*40,&r);
        if (!i) rows=n;
        if (!n || n!=rows || !r.length || r.first!=next || r.total!=count || r.first+r.length>count ||
            r.origin!=origin || r.direction!=direction || r.top!=0) {
            fprintf(stderr,"Сгиб при ширине %u, строка %u, ожидалось x=%d, получено x=%d\n",
                    width,i+1,origin,r.origin);
            return 1;
        }
        if (width==400 && i==4 && (r.first!=88 || r.origin!=357 || r.direction!=-1)) return 1;
        next=r.first+r.length;
        if (i+1==rows)
            return next!=r.total || (width==400 && rows!=5) || (width==520 && rows!=4);
        if (next>=count) return 1;
        if (text[next]=='\n') {
            next++;
            origin=16;
            direction=1;
        } else {
            // Пробел после последнего слова остаётся в диапазоне, но за сгибом.
            unsigned end=r.length;
            while (end && text[r.first+end-1]==' ') --end;
            origin+=direction*(int)r.positions[end];
            direction=-direction;
        }
    }
    return 1;
}
int main(void) {
    for (unsigned code=0;code<256;code++)
        for (unsigned breaks=0;breaks<8;breaks++)
            for (int width=1;width<=10;width++)
                if (check_words(code,breaks,width,1) || check_words(code,breaks,width,1000)) {
                    fprintf(stderr,"Слова %u, разрывы %u, ширина %d\n",code,breaks,width);
                    return 1;
                }
    puts("PASS 40960 раскладок четырёх слов FUMA");
    for (unsigned w=240; w<=520; w+=8) if (check_folds(w)) return 1;
    return check_folds(401);
}
FOLDS
"$tmp/folds"
echo 'PASS сгибы и начала абзацев FUMOS'
if [[ -n ${FUMA_CANVAS_DIR:-} ]]; then
    (
        mkdir "$tmp/фото"
        for i in 0 1 2; do
            src=$(sheet_image_path "$here/../../../../fuma/packages/текстовый-буфер/картины.json" "$i")
            cp "$src" "$tmp/фото/"
        done
        export FUMA_CANVAS_DIR="$tmp/фото"
        приём
        printf x >> "$tmp/фото/${src##*/}"
        отказ 'Картины FUMOS отличаются'
    )
fi
printf '\n' >> "$FUMA_SHEETS/inputs.sha256"
отказ 'Состав листов FUMOS изменён'
(cd "$FUMA_SHEETS" && sheet_manifest > комплект.sha256)
отказ 'Исходники FUMOS отличаются'
rm "$FUMA_SHEETS/inputs.sha256"
отказ 'Неполный комплект листов FUMOS'
echo 'PASS FUMOS'
