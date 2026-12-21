# Проверка состава каталога. Содержимое пары сверяется исполнителем отдельно.
journal_cycle_ready() {
    local dir=$1 state=$2 name
    local -a required forbidden
    case "$state" in
        accepted) required=(итог приёмка); forbidden=(отклонено отказ) ;;
        rejected) required=(отклонено отказ); forbidden=(итог приёмка) ;;
        *) return 1 ;;
    esac
    for name in "${required[@]}"; do
        [[ -f $dir/$name.json && ! -L $dir/$name.json && -s $dir/$name.json ]] || return 1
    done
    for name in "${forbidden[@]}"; do
        [[ ! -e $dir/$name.json && ! -L $dir/$name.json ]] || return 1
    done
    return 0
}
