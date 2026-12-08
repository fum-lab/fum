#!/bin/bash
set -euo pipefail

[[ $# == 1 && -r $1 ]]
p=$(cd "$(dirname "$0")" && pwd -P)
llvm_bin=${FUMA_LLVM_BIN:-/opt/homebrew/opt/llvm/bin}
out=$(mktemp -d)
trap 'rm -r "$out"' EXIT
cat > "$out/эталон.S" <<'ASM'
.text
extr w9, w10, w11, #0
extr w9, w10, w11, #31
extr x9, x10, x11, #0
extr xzr, xzr, xzr, #63
crc32b w9, w10, w11
crc32h w9, w10, w11
crc32w w9, w10, w11
crc32x w9, w10, x11
crc32cb wzr, wzr, wzr
crc32ch w9, w10, w11
crc32cw w9, w10, w11
crc32cx w9, w10, xzr
rmif x10, #63, #5
rmif xzr, #0, #0
setf8 w10
setf16 wzr
pacga x9, x10, sp
pacia x9, sp
pacib x9, x10
pacda x9, sp
pacdb x9, x10
autia x9, sp
autib x9, x10
autda x9, sp
autdb x9, x10
paciza x9
pacizb x9
pacdza x9
pacdzb x9
autiza x9
autizb x9
autdza x9
autdzb x9
xpaci x9
xpacd x9
ldarb w9, [x10]
ldarh w9, [x10]
ldar w9, [x10]
ldar x9, [sp]
ldlarb w9, [x10]
ldlarh w9, [x10]
ldlar w9, [x10]
ldlar x9, [sp]
stlrb w9, [x10]
stlrh w9, [x10]
stlr w9, [x10]
stlr x9, [sp]
stllrb w9, [x10]
stllrh w9, [x10]
stllr w9, [x10]
stllr x9, [sp]
casb w9, w11, [x10]
caslb w9, w11, [x10]
casab w9, w11, [x10]
casalb w9, w11, [x10]
cash w9, w11, [x10]
caslh w9, w11, [x10]
casah w9, w11, [x10]
casalh w9, w11, [x10]
cas w9, w11, [x10]
casl w9, w11, [x10]
casa w9, w11, [x10]
casal w9, w11, [x10]
cas x9, x11, [sp]
casl x9, x11, [sp]
casa x9, x11, [sp]
casal x9, x11, [sp]
casp w8, w9, w12, w13, [x10]
caspl w8, w9, w12, w13, [x10]
caspa w8, w9, w12, w13, [x10]
caspal w8, w9, w12, w13, [x10]
casp x8, x9, x12, x13, [sp]
caspl x8, x9, x12, x13, [sp]
caspa x8, x9, x12, x13, [sp]
caspal x8, x9, x12, x13, [sp]
clrex
clrex #0
clrex #15
ASM
jq -Rn '[inputs | select(length > 0 and (startswith(".") | not))
    | split(" ") | {"операция":.[0], "операнды":(.[1:] | map(rtrimstr(",")))}]' \
    < "$out/эталон.S" > "$out/программа.json"
encode() {
    jq -er -L "$p" --slurpfile program "$out/программа.json" -f "$p/собрать-граф-a64.jq" "$1"
}
"$llvm_bin/clang" -target aarch64-none-elf -march=armv8.4-a+crc+pauth -c "$out/эталон.S" -o "$out/эталон.o"
"$llvm_bin/llvm-objdump" -d "$out/эталон.o" |
    awk '$1 ~ /^[0-9a-f]+:$/ && length($2) == 8 {print $2}' > "$out/llvm.words"
[[ $(wc -l < "$out/llvm.words") -eq 78 ]]
encode "$1" | cmp "$out/llvm.words" -

reject() {
    local mnemonic=$1 operands=$2 diagnostic=$3
    jq -cn --arg op "$mnemonic" --argjson args "$operands" \
        '[{"операция":$op,"операнды":$args}]' > "$out/программа.json"
    if encode "$catalog" > "$out/слова" 2> "$out/ошибка"; then
        printf 'Принята неверная инструкция %s %s\n' "$mnemonic" "$operands" >&2
        return 1
    fi
    [[ ! -s "$out/слова" ]]
    grep -Fq "$diagnostic" "$out/ошибка"
}
catalog=$1
reject extr '["w9","w10","w11","#32"]' 'Поле вне диапазона'
reject extr '["x9","w10","x11","#0"]' 'Ожидался регистр x'
reject crc32x '["w9","w10","w11"]' 'Ожидался регистр x'
reject crc32cb '["x9","w10","w11"]' 'Ожидался регистр w'
reject rmif '["sp","#0","#0"]' 'Ожидался регистр x'
reject rmif '["x10","#64","#0"]' 'Поле вне диапазона'
reject rmif '["x10","#0","#16"]' 'Поле вне диапазона'
reject setf16 '["x10"]' 'Ожидался регистр w'
reject pacia '["x9","xzr"]' 'Ожидался регистр X'
reject pacga '["x9","sp","x10"]' 'Ожидался регистр x'
reject pacga '["x9","x10","xzr"]' 'Ожидался регистр X'
reject autiza '["x9","sp"]' 'требует один регистр X'
reject xpacd '["sp"]' 'Ожидался регистр x'
reject ldarb '["x9","[x10]"]' 'Ожидался регистр w'
reject ldar '["x9","[xzr]"]' 'Ожидался регистр X'
reject stlr '["w9","[w10]"]' 'Ожидался регистр X'
reject stllr '["x9","[sp]!"]' 'требует регистр данных и адрес без смещения'
reject ldlar '["w9","[x10, #4]"]' 'Ожидался регистр X'
reject casalb '["x9","x11","[sp]"]' 'Ожидался регистр w'
reject casa '["x9","w11","[x10]"]' 'Ожидался регистр x'
reject casl '["w9","w11","[xzr]"]' 'Ожидался регистр X'
reject cas '["w9","w11","[sp]!"]' 'требует два регистра данных и адрес без смещения'
reject casp '["w9","w10","w12","w13","[x10]"]' 'требует чётное начало'
reject casp '["w8","w10","w12","w13","[x10]"]' 'требует чётное начало'
reject caspa '["x8","x9","w12","w13","[sp]"]' 'Ожидался регистр x'
reject caspal '["x8","x9","x12","x13","[xzr]"]' 'Ожидался регистр X'
printf 'EXTR, CRC, FlagM, PAuth, ldstord, CAS, CASP, CLREX: 78 слов совпали с LLVM, 26 неверных форм отклонены\n'
