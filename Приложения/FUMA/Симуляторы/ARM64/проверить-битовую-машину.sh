#!/bin/bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd -P)
root=$(cd "$here/../../../.." && pwd -P)
kernel_dir=$here

llvm=/opt/homebrew/opt/llvm/bin
link=("$llvm/ld.lld")
if [[ ! -x ${link[0]} ]]; then link=("${ANDROID_HOME:-$HOME/Library/Android/sdk}/build-tools/36.0.0/lld" -flavor gnu); fi
profile=()
source "$here/граф-vz.sh.inc"
d=$(mktemp -d "$root/.build/bits.XXXXXXXX")
trap 'rm -rf -- "$d"' EXIT
cd "$d"
vz="$d/vz"
xcrun swiftc -parse-as-library -swift-version 6 -strict-concurrency=complete -warnings-as-errors "$here/../VZ/Машина.swift" -o "$vz"
codesign --force --sign - --entitlements "$here/../vz.plist" "$vz"

# Одна команда FUMA. Вход — два бита, адрес бита и два адреса продолжения.
jq 'def read($i): ["путь",["переменная","вход"],$i];
  def old: ["переменная","бит"];
  def write($i): ["если",["равно",read(2),$i],["вычесть",1,old],read($i)];
  ."идентификатор"="шаг-битовой-машины" |
  ."шаги"[0]."аргументы"."граф" |= (
    ."переменные"=[{"имя":"бит","значение":["если",["равно",read(2),0],read(0),read(1)]}] |
    ."результат"=["массив",write(0),write(1),["если",["равно",old,0],read(3),read(4)]])' \
    "$root/fuma/packages/внимание/обновить-окно.fuma" > step.fuma
jq -e -L "$root/fuma" 'include "вызовы";
  exact_result(["массив",["целое","целое","целое","целое","целое"]])==["массив",["целое","целое","целое"]]' step.fuma
echo '[{"вход":[0,1,1,3,4],"ожидание":[0,0,4]}]' > example.json
printf '#define FUMA_GRAPH_CELL_LIMIT 64\n#define fuma_check_graph example_step\n' > graph.c
node "$here/выпустить-граф-json-a64.mjs" step.fuma example.json >> graph.c
cat >> graph.c <<'END'
#undef fuma_check_graph
typedef struct { unsigned char bit, zero, one; } Op;
typedef struct { unsigned char count; Op ops[6]; } Program;
static const Program programs[] = {
END
# Адрес 0 означает остановку. Одинаковые хвосты имеют один адрес.
jq -nr '
 def leaf($x;$y):
   [0,1] | map(. as $i | (if $i==0 then 2 else 1 end) as $w |
     select(($x/$w|floor)%2==($y/$w|floor)%2));
 range(256) as $t |
 [range(4) as $x | leaf($x;($t/pow(4;$x)|floor)%4)] as $leaves |
 ([$leaves[] | . as $l | range(length) as $i | $l[$i:]]|unique) as $tails |
 def addr($l): if $l==[] then 0 else 4+($tails|map(.==$l)|index(true)) end;
 [[0,2,3],[1,addr($leaves[0]),addr($leaves[1])],[1,addr($leaves[2]),addr($leaves[3])],
  ($tails[] | addr(.[1:]) as $k | [.[0],$k,$k])] |
 "{\(length),{"+(map("{"+join(",")+"}")|join(","))+"}},"' >> graph.c
cat >> graph.c <<'END'
};
_Static_assert(sizeof programs / sizeof *programs == 256, "tables");
static int verify(const Program *set, int minimal) {
    unsigned steps=0, stored=0, peak=0, raw=0;
    for (unsigned t=0;t<256;t++) {
        const Program *p=&set[t];
        stored+=p->count; raw+=3;
        if(p->count>peak) peak=p->count;
        for (unsigned x=0;x<4;x++) {
            unsigned a=x>>1, b=x&1, pc=p->count?1:0, n=0;
            while (pc) {
                if (++n>(minimal?4u*p->count:4u) || pc>p->count || pc>6) return 1;
                Op op=p->ops[pc-1];
                if (op.bit>1) return 2;
                unsigned input[]={a,b,op.bit,op.zero,op.one};
                cursor=5; failed=0;
                for (unsigned i=0;i<5;i++) cells[i]=(Value){input[i],0,INT};
                Value r=graph_main((Value){0,5,ARRAY});
                if (failed || r.kind!=ARRAY || r.count!=3 || r.data<0 || (uint64_t)r.data+3>cursor) return 3;
                Value *v=cells+r.data;
                for (unsigned i=0;i<3;i++)
                    if (v[i].kind!=INT || v[i].data<0 || v[i].data>(i==2?6:1)) return 4;
                a=v[0].data; b=v[1].data; pc=v[2].data;
            }
            if (2*a+b!=((t>>(2*x))&3)) return 5;
            if (!minimal && n<2) return 7;
            if (!minimal) raw+=n-2; steps+=n;
        }
    }
    if (minimal) return stored==810 && peak==5 ? 0 : 8;
    return steps==3072 && peak==6 && stored==1358 && raw==1792 ? 0 : 6;
}
// Свидетели верхней границы для таблиц, недостижимых четырьмя командами.
// Адрес 1 — вход, адрес 0 — остановка. Номер таблицы задаёт четыре пары битов.
static const Program five[256]={
    [98]={5,{{0,2,4},{0,3,3},{1,2,0},{1,2,5},{1,0,0}}},
    [101]={5,{{0,2,3},{0,3,2},{1,4,2},{0,5,0},{1,0,0}}},
    [112]={5,{{0,2,2},{0,4,3},{1,1,0},{1,0,5},{0,0,4}}},
    [114]={5,{{0,2,4},{0,3,3},{1,2,0},{0,5,5},{1,0,4}}},
    [118]={5,{{0,2,5},{0,0,3},{1,4,4},{1,0,2},{1,2,4}}},
    [133]={5,{{0,2,2},{0,4,3},{1,0,1},{1,5,0},{0,0,4}}},
    [140]={5,{{0,2,5},{0,0,3},{1,4,4},{1,2,0},{1,4,2}}},
    [141]={5,{{0,2,4},{0,3,3},{1,0,2},{0,5,5},{1,4,0}}},
    [166]={5,{{0,2,5},{0,4,3},{1,2,4},{1,0,0},{1,2,1}}},
    [173]={5,{{0,2,4},{0,3,3},{1,0,2},{0,5,0},{1,1,0}}},
    [192]={5,{{0,2,3},{0,3,2},{1,2,4},{0,5,0},{1,0,0}}},
    [205]={5,{{0,2,4},{0,3,3},{1,0,2},{1,5,2},{1,0,0}}},
    [242]={5,{{0,2,4},{0,3,3},{1,2,0},{0,5,0},{1,0,1}}},
    [252]={5,{{0,2,4},{0,3,3},{1,2,4},{0,5,0},{1,0,1}}},
};
static Program shortest[256];
static unsigned char known[256];

// Независимый оракул на ARM64. Перебираем и недостижимые команды, и циклы.
// Больше 4*n шагов без остановки означают повтор пары (адрес, память).
static unsigned table(const Op *ops, unsigned n) {
    unsigned t=0;
    for (unsigned x=0;x<4;x++) {
        unsigned pc=1, s=x;
        for (unsigned k=0;k<4*n && pc;k++) {
            Op op=ops[pc-1];
            unsigned mask=2u>>op.bit;
            pc=(s&mask)?op.one:op.zero;
            s^=mask;
        }
        if (pc) return 256;
        t|=s<<(2*x);
    }
    return t;
}
static int search(void) {
    const unsigned coverage[]={1,7,52,168,242};
    unsigned total=1;
    known[228]=1; // 0,1,2,3 — тождественная пустая программа.
    for (unsigned n=1;n<=4;n++) {
        unsigned q=n+1, radix=2*q*q, limit=1;
        for (unsigned i=0;i<n;i++) limit*=radix;
        for (unsigned code=0;code<limit;code++) {
            Op ops[4];
            unsigned v=code;
            for (unsigned i=0;i<n;i++) {
                unsigned digit=v%radix;
                v/=radix;
                ops[i]=(Op){digit/(q*q),digit%q,(digit/q)%q};
            }
            unsigned t=table(ops,n);
            if (t==256 || known[t]) continue;
            known[t]=1;
            total++;
            shortest[t].count=n;
            for (unsigned i=0;i<n;i++) shortest[t].ops[i]=ops[i];
        }
        if (total!=coverage[n]) return 9;
    }
    for (unsigned t=0;t<256;t++) {
        if (known[t]) {
            if (five[t].count) return 10;
        } else {
            if (five[t].count!=5) return 11;
            shortest[t].count=5;
            for (unsigned i=0;i<5;i++) shortest[t].ops[i]=five[t].ops[i];
        }
    }
    return verify(shortest,1);
}
int fuma_check_graph(void) {
    int status=verify(programs,0);
    if (status) return status;
    return search();
}
END
run_guest_check bits fuma_check_graph
