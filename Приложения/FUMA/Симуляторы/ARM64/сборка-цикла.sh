# Подключается только в отдельном процессе стенда.
begin_cycle_build() {
    output=$(mktemp -d "$1/cycle.XXXXXXXX") || return 1
    readonly cycle_root="$output"
    cycle_graphs=()
    trap 'finish_cycle_build "$?"' EXIT
}

register_cycle_graph() {
    [[ ${1%/*} == "$cycle_root" && ${1##*/} != . && ${1##*/} != .. && -n ${1##*/} && ! -L "$1" ]] || return 1
    cycle_graphs+=("$1")
}

finish_cycle_build() {
    local status=$1 folder
    trap - EXIT
    if [[ -d "$cycle_root" && ! -L "$cycle_root" ]]; then
        for folder in ${cycle_graphs[@]+"${cycle_graphs[@]}"}; do
            [[ -d "$folder" && ! -L "$folder" ]] || continue
            rm -f -- "$folder/граф" "$folder/перевод" || status=${status/#0/1}
        done
        rm -rf -- "$cycle_root/modules" || status=${status/#0/1}
    fi
    exit "$status"
}

# Весь каталог результатов можно учитывать вместе с предыдущими прогонами.
check_cycle_budget() {
    local scope used free limit=${FUMA_CYCLE_LIMIT_MIB-4096} reserve=$1 decision input
    scope=$(cd "${FUMA_CYCLE_RESULTS_ROOT-$cycle_root}" && pwd -P) || return 1
    [[ $(cd "$cycle_root" && pwd -P)/ == "$scope/"* && $scope != / ]] || return 1
    [[ $limit =~ ^[1-9][0-9]{0,9}$ && $reserve =~ ^[1-9][0-9]{0,9}$ ]] || return 1
    used=$(du -sk "$scope" | awk 'NR==1 {printf "%.0f",int(($1+1023)/1024)}') || return 1
    free=$(df -Pk "$cycle_root" | awk 'NR==2 {printf "%.0f",int($4/1024)}') || return 1
    [[ $used =~ ^[0-9]+$ && $free =~ ^[0-9]+$ ]] || return 1
    input="[$used,$limit,$free,$reserve]"
    decision=$("$cycle_root/build-budget/граф" "$budget_rule" <<< "$input") || return 1
    printf '%s\t%s\n' "$input" "$decision" >> "$cycle_root/budget.tsv" || return 1
    if [[ $decision != 1 ]]; then
        printf 'Недостаточно места для шага сборки (МиБ): занято %s, предел %s, свободно %s, резерв %s\n' "$used" "$limit" "$free" "$reserve" >&2
        return 1
    fi
}
