build() {
    local name=$1
    shift
    "$llvm/clang" --target=aarch64-none-elf ${profile[@]+"${profile[@]}"} "$@" -c "$here/загрузка-графа-json-a64.S" -o boot.o || return 1
    "${link[@]}" -m aarch64elf -T "$here/размещение-интерпретатора-vz.ld" boot.o graph.o -o graph.elf || return 1
    "$llvm/llvm-objcopy" -O binary graph.elf "$name.Image"
    truncate -s "$(od -An -tu8 -j16 -N8 "$name.Image" | tr -d '[:space:]')" "$name.Image"
}
compile_graph() {
    "$llvm/clang" --target=aarch64-none-elf ${profile[@]+"${profile[@]}"} -mgeneral-regs-only -mstrict-align -ffreestanding -fno-builtin \
        -fno-stack-protector -fno-jump-tables -fpie -O2 -Wall -Wextra -Werror -MMD -MF graph.d -I "$kernel_dir" -I "$here" -c graph.c -o graph.o || return 1
    if [[ "$kernel_dir" != "$here" ]]; then
        grep -Fq "$kernel_dir/граф-json-a64.h" graph.d || return 1
    fi
}
build_http() {
    local profile=(-DFUMA_VZ_STREAM -DFUMA_VZ_STREAM_PAGES=34 -DFUMA_VZ_WRITE -DFUMA_VZ_WRITE_PAGE=17 -DFUMA_HTTP_INPUT)
    node "$here/выпустить-граф-json-a64.mjs" "$root/fuma/packages/браузер/границы.fuma" --ответ-http > graph.c || return 1
    compile_graph || return 1
    build http
}
check_graph() {
    node "$here/выпустить-граф-json-a64.mjs" "$1" "$2" "${@:4}" > graph.c || return 1
    compile_graph || return 1
    build "$3" || return 1
    (set -o pipefail
     timeout -s KILL 8 "$vz" --проверить-arm64 "$d/$3.Image" | cmp - <(printf 'FUMA:VZ:PSCI:OFF\n')) || return 1
    echo "PASS $3"
}
