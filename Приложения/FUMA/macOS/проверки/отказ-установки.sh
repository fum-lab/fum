#!/bin/bash
# Третий параметр задаёт путь, который не должен появиться даже как битая ссылка.
require_install_rejection() {
    [[ $1 == 2 && -f $2 && ! -L $2 && ! -s $2 ]] || return 1
    if [[ $# == 3 ]]; then
        [[ ! -e $3 && ! -L $3 ]] || return 1
    fi
}

if [[ ${BASH_SOURCE[0]} == "$0" ]]; then
    set -euo pipefail
    work=$(mktemp -d)
    trap 'rm -rf -- "$work"' EXIT
    out="$work/out"
    dest="$work/Новая версия"
    : > "$out"
    require_install_rejection 2 "$out" "$dest" || exit 1
    require_install_rejection 2 "$out" || exit 1
    for code in 0 1 137; do
        if require_install_rejection "$code" "$out" "$dest"; then exit 1; fi
    done
    if require_install_rejection 2 "$work/missing"; then exit 1; fi
    printf 'unexpected\n' > "$out"
    if require_install_rejection 2 "$out"; then exit 1; fi
    : > "$out"
    ln -s missing "$dest"
    if require_install_rejection 2 "$out" "$dest"; then exit 1; fi
    if require_install_rejection 2 "$out" "$work"; then exit 1; fi
    echo 'FUMA: семь ложных отказов установки отклонены'
fi
