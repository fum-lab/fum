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
ASM
jq -Rn '[inputs | select(length > 0 and (startswith(".") | not))
    | split(" ") | {"операция":.[0], "операнды":(.[1:] | map(rtrimstr(",")))}]' \
    < "$out/эталон.S" > "$out/программа.json"
encode() {
    jq -er -L "$p" --slurpfile program "$out/программа.json" -f "$p/собрать-граф-a64.jq" "$1"
}
"$llvm_bin/clang" -target aarch64-none-elf -march=armv8.4-a+crc -c "$out/эталон.S" -o "$out/эталон.o"
"$llvm_bin/llvm-objdump" -d "$out/эталон.o" |
    awk '$1 ~ /^[0-9a-f]+:$/ && length($2) == 8 {print $2}' > "$out/llvm.words"
[[ $(wc -l < "$out/llvm.words") -eq 16 ]]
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
printf 'EXTR, CRC, RMIF, SETF: 16 слов совпали с LLVM, 8 неверных форм отклонены\n'
