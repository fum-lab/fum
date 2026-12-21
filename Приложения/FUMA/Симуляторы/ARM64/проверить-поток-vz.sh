#!/bin/bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd -P)
root=$(cd "$here/../../../.." && pwd -P)
vz=${FUMA_VZ:-"$root/.fum-sdk/голая-машина-arm64/vz"}
llvm=${FUMA_LLVM:-/opt/homebrew/opt/llvm/bin}
link=("${FUMA_LLD:-$llvm/ld.lld}")
if [[ ${link[0]##*/} == lld ]]; then link+=(-flavor gnu); fi
d=$(mktemp -d "$root/.build/stream-vz.XXXXXXXX")
cd "$d"
jq '.[5:6]' "$here/перелистнуть.json" > save.json
jq '.[6:7]' "$here/перелистнуть.json" > resume.json
profile=(-DFUMA_VZ_STREAM)
build() {
    local name=$1
    shift
    "$llvm/clang" --target=aarch64-none-elf ${profile[@]+"${profile[@]}"} "$@" -c "$here/загрузка-графа-json-a64.S" -o boot.o
    "${link[@]}" -m aarch64elf -T "$here/размещение-интерпретатора-vz.ld" boot.o graph.o -o graph.elf
    "$llvm/llvm-objcopy" -O binary graph.elf "$name.Image"
    truncate -s "$(od -An -tu8 -j16 -N8 "$name.Image" | tr -d '[:space:]')" "$name.Image"
}
compile_graph() {
    "$llvm/clang" --target=aarch64-none-elf ${profile[@]+"${profile[@]}"} -mgeneral-regs-only -ffreestanding -fno-builtin \
        -fno-stack-protector -fno-jump-tables -fpie -O2 -Wall -Wextra -Werror -I "$here" -c graph.c -o graph.o
}
graph() {
    node "$here/выпустить-граф-json-a64.mjs" "$root/fuma/packages/текстовый-буфер/перелистнуть.fuma" "$1.json" "$2" > graph.c
    compile_graph
}
run() {
    local image=$1 disk=$2
    shift 2
    timeout -s KILL 8 "$vz" --проверить-arm64 "$d/$image.Image" "$d/$disk.raw" "$@" |
        cmp - <(printf 'FUMA:VZ:PSCI:OFF\n')
    echo "PASS $image $disk"
}
truncate -s 4096 state.raw
node -e 'const b=Buffer.alloc(4096); [1,3,1,20,1].forEach((v,i)=>b.writeBigInt64LE(BigInt(v),8*i)); process.stdout.write(b)' > expected.raw
graph save --сохранить-поток
build save -DFUMA_VZ_WRITE
run save state --запись
cmp expected.raw state.raw
truncate -s 4096 repeat.raw
run save repeat --запись
cmp state.raw repeat.raw
build occupied -DFUMA_VZ_WRITE -DFUMA_GRAPH_REJECTION=3
run occupied state --запись
cmp expected.raw state.raw
# Ошибочный результат не должен попасть на диск даже при разрешённой записи.
jq '.[0]."ожидание"[3] = 21' save.json > wrong.json
graph wrong --сохранить-поток
build mismatch -DFUMA_VZ_WRITE -DFUMA_GRAPH_REJECTION=1
truncate -s 4096 empty.raw
cp empty.raw candidate.raw
run mismatch candidate --запись
cmp empty.raw candidate.raw
graph resume --продолжить-поток
build resume
run resume state
cmp expected.raw state.raw
build reject -DFUMA_GRAPH_REJECTION=3
for offset in 24 4095; do
    cp state.raw bad.raw
    printf '\025' | dd of=bad.raw bs=1 seek="$offset" conv=notrunc 2>/dev/null
    cp bad.raw original.raw
    echo "Подмена байта $offset"
    run reject bad
    cmp original.raw bad.raw
done

# Тот же загрузчик исполняет выбор письма без диска и без доступа к исходному листу.
profile=()
forms="$root/Приложения/FUMA/Операторы/Лингвистика/Транслитерация-строки"
node "$forms/граф.mjs" --глифы | cmp - "$forms/глифы.fuma"
node "$here/выпустить-граф-json-a64.mjs" "$forms/глифы.fuma" "$forms/глифы.json" > graph.c
compile_graph
build forms
timeout -s KILL 8 "$vz" --проверить-arm64 "$d/forms.Image" |
    cmp - <(printf 'FUMA:VZ:PSCI:OFF\n')
echo "PASS forms"
