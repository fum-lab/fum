suite_objects=()
build() {
    local name=$1
    shift
    "$llvm/clang" --target=aarch64-none-elf ${profile[@]+"${profile[@]}"} "$@" -c "$here/загрузка-графа-json-a64.S" -o boot.o || return 1
    "${link[@]}" -m aarch64elf -T "$here/размещение-интерпретатора-vz.ld" boot.o graph.o ${suite_objects[@]+"${suite_objects[@]}"} -o graph.elf || return 1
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
emit_check_graph() (
    local limit
    # Специальные режимы и прежнее ядро сохраняют собственный резерв.
    : > graph.c || return 1
    if [[ $# == 3 && "$kernel_dir" == "$here" ]] &&
        limit=$(jq -er -L "$root/fuma" --slurpfile cases "$2" '
          include "резерв"; try fixture_cells($cases[0]) catch empty
        ' "$1") && [[ "$limit" =~ ^[1-9][0-9]*$ ]]; then
        printf '#define FUMA_GRAPH_CELL_LIMIT %s\n' "$limit" > graph.c || return 1
    fi
    node "$here/выпустить-граф-json-a64.mjs" "$1" "$2" "${@:4}" >> graph.c || return 1
)
check_graph() (
    emit_check_graph "$@" || return 1
    run_guest_check "$3" fuma_check_graph
)
constructor_vz() (
    set -eo pipefail
    local doc=$1 plan=$2 number=$3
    jq -L "$root/fuma" -e --slurpfile p "$plan" --argjson n "$number" \
        'include "вызовы"; constructor_request($p[0];$n)' "$doc" > request.json || return 1
    jq -es 'if length==1 then .[0].input else error("Нужен один запрос") end' request.json > choice.json || return 1
    node "$here/выпустить-граф-json-a64.mjs" "$root/fuma/packages/внимание/уточнить-выбор.fuma" \
        choice.json --индекс-выбора > graph.c || return 1
    run_guest_check choice fuma_choice > answer.json || return 1
    jq -L "$root/fuma" -e --slurpfile p "$plan" --argjson n "$number" \
        --slurpfile q request.json --slurpfile a answer.json \
        'include "вызовы"; constructor_selected($p[0];$n;$q[0];$a[0])' "$doc"
)
run_guest_check() (
    case "$2" in
        fuma_check_graph|check_all_properties|fuma_choice) echo "#define FUMA_RUN_CHECK $2" >> graph.c || return 1 ;;
        *) return 1 ;;
    esac
    # Граф не получает указатель на диск. Только обёртка проверки меняет
    # метку FQT1 на FQR1 и добавляет код возврата в старшие 32 бита.
    cat >> graph.c <<'END' || return 1
int fuma_check_graph_write(volatile int64_t *page, uint32_t capacity) {
    if (capacity!=4096 || page[0]!=0x31545146) return 1;
    for (unsigned i=1;i<512;i++) if (page[i]) return 1;
    int status=FUMA_RUN_CHECK();
    page[0]=(int64_t)(((uint64_t)(uint32_t)status<<32) | 0x31525146);
    return 0;
}
END
    compile_graph || return 1
    build "$1" -DFUMA_VZ_STREAM -DFUMA_VZ_WRITE || return 1
    local result status
    result=$(mktemp "$d/result.XXXXXXXX") || return 1
    trap 'rm -f "$result"' EXIT
    printf FQT1 > "$result" || return 1
    truncate -s 4096 "$result" || return 1
    set -o pipefail
    timeout -s KILL 8 "$vz" --проверить-arm64 "$d/$1.Image" "$result" --запись |
        cmp - <(printf 'FUMA:VZ:PSCI:OFF\n') || return 1
    [[ $(wc -c < "$result") -eq 4096 ]] || return 1
    head -c 4 "$result" | cmp -s - <(printf FQR1) || return 1
    status=$(od -An -v -tu4 -j4 "$result" | awk '
        { for (i=1;i<=NF;i++) if (++n==1) code=$i; else if ($i!=0) exit 1 }
        END {if (n!=1023) exit 1; print code}
    ') || return 1
    if [[ $2 == fuma_choice ]]; then
        if [[ $status == 65536 ]]; then echo '[]'; return 0; fi
        if ((status > 65536 && status <= 131071)); then
            printf '[%d]\n' "$((status-65537))"
            return 0
        fi
        return 1
    fi
    if [[ $status != 0 ]]; then
        echo "Ошибка графа $1, код $status" >&2
        return 1
    fi
    echo "PASS $1"
)
