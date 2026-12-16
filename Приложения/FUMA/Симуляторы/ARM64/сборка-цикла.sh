# Подключается только в отдельном процессе стенда.
begin_cycle_build() {
    output=$(mktemp -d "$1/cycle.XXXXXXXX") || return 1
    readonly output
    cycle_graphs=()
    trap 'finish_cycle_build "$?"' EXIT
}

register_cycle_graph() {
    [[ ${1%/*} == "$output" && ${1##*/} != . && ${1##*/} != .. && -n ${1##*/} && ! -L "$1" ]] || return 1
    cycle_graphs+=("$1")
}

finish_cycle_build() {
    local status=$1 folder
    trap - EXIT
    if [[ -d "$output" && ! -L "$output" ]]; then
        for folder in ${cycle_graphs[@]+"${cycle_graphs[@]}"}; do
            [[ -d "$folder" && ! -L "$folder" ]] || continue
            rm -f -- "$folder/граф" "$folder/перевод" || status=${status/#0/1}
        done
        rm -rf -- "$output/modules" || status=${status/#0/1}
    fi
    exit "$status"
}
