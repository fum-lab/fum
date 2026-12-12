#!/bin/bash
set -euo pipefail

[[ $# == 1 && $1 == /* && ! -e $1 && ! -L $1 ]]
output=$1
source_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
package="$source_dir/../../../../fuma/packages/текстовый-буфер"
mkdir -- "$output"
jq -er -f "$source_dir/выпустить-переход-листа-a64.jq" \
    "$package/листы-и-холст.json" > "$output/transition.s"
jq -er '.[] | [
    ."вход"."лист", (."вход"."листы"|length), (."вход"."текст"|if . then 1 else 0 end),
    ."вход"."событие"."клавиша", (."вход"."событие"."фаза"|if . == "вниз" then 1 else 0 end),
    ."ожидание"."лист", (."ожидание"."листы"|length), (."ожидание"."текст"|if . then 1 else 0 end)
] | @tsv' "$package/эталоны-листов.json" > "$output/cases.tsv"

cat > "$output/adapter.S" <<'ASM'
.text
.p2align 2
.globl _fum_sheet_transition
_fum_sheet_transition:
    stp x29, x30, [sp, #-32]!
    str x5, [sp, #16]
    mov x29, sp
    bl .LsheetTransition
    ldr x5, [sp, #16]
    stp x0, x1, [x5]
    str x2, [x5, #16]
    ldp x29, x30, [sp], #32
    ret
#include "transition.s"
ASM

cat > "$output/check.c" <<'C'
#include <stdint.h>
#include <stdio.h>
#include <inttypes.h>

extern void fum_sheet_transition(uint64_t sheet, uint64_t count, uint64_t visible,
                                  uint64_t key, uint64_t down, uint64_t result[3]);

int main(void) {
    uint64_t row[8];
    size_t index = 0;
    int fields;
    while ((fields = scanf("%" SCNu64 " %" SCNu64 " %" SCNu64 " %" SCNu64
                           " %" SCNu64 " %" SCNu64 " %" SCNu64 " %" SCNu64,
                           &row[0], &row[1], &row[2], &row[3],
                           &row[4], &row[5], &row[6], &row[7])) == 8) {
        uint64_t result[3];
        fum_sheet_transition(row[0], row[1], row[2], row[3], row[4], result);
        ++index;
        if (result[0] != row[5] || result[1] != row[6] || result[2] != row[7]) {
            fprintf(stderr, "FUMA:UNIX:SHEET:NO %zu\n", index);
            return 1;
        }
    }
    if (fields != EOF || index == 0) return 2;
    printf("FUMA:UNIX:SHEET:OK %zu\n", index);
    return 0;
}
C
xcrun clang -arch arm64 -O2 -Wall -Wextra -Werror "$output/check.c" "$output/adapter.S" -o "$output/verify"
"$output/verify" < "$output/cases.tsv"
awk 'BEGIN { OFS="\t" } NR==1 { $6 += 1 } { print }' "$output/cases.tsv" > "$output/mutant.tsv"
status=0
"$output/verify" < "$output/mutant.tsv" > "$output/mutation.out" 2> "$output/mutation.err" || status=$?
[[ $status == 1 && ! -s "$output/mutation.out" ]]
printf 'FUMA:UNIX:SHEET:NO 1\n' | cmp - "$output/mutation.err"
