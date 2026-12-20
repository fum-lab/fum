#!/bin/bash
set -euo pipefail

check_journal_rejections() {
    local binary=$1 work=$2 bad args code
    local -a values
    for bad in подмена обрыв; do
        code=0
        "$binary" --продолжить-журнал 0 19 true false < "$work/$bad.json" > "$work/ответ" 2>/dev/null || code=$?
        [[ $code == 2 && ! -s "$work/ответ" ]] || return 1
    done
    for args in "-17" "-2 41" "-17 -1" "-17 abc" "-17 41 1" "-999999999999999999999 41"; do
        read -r -a values <<< "$args" || return 1
        code=0
        "$binary" --пример-журнала "${values[@]}" >/dev/null 2>&1 || code=$?
        [[ $code == 2 ]] || return 1
    done
}

if [[ ${BASH_SOURCE[0]} == "$0" ]]; then
    work=$(mktemp -d)
    trap 'rm -rf -- "$work"' EXIT
    printf 'изменён' > "$work/подмена.json"
    printf 'обрыв' > "$work/обрыв.json"
    mock_editor() {
        local input
        if [[ $1 == --продолжить-журнал ]]; then
            input=$(cat)
            if [[ $input == изменён ]]; then
                case $mode in
                    принят) return 0 ;;
                    вывод) echo 19 ;;
                esac
            fi
        elif [[ $mode == параметры && $# == 2 ]]; then
            return 0
        fi
        return 2
    }
    mode=верно
    check_journal_rejections mock_editor "$work" || exit 1
    for mode in принят вывод параметры; do
        if check_journal_rejections mock_editor "$work"; then
            echo "Ложный успех проверки журнала ($mode)" >&2
            exit 1
        fi
    done
    echo 'FUMA: ложный успех проверки журнала исключён'
fi
