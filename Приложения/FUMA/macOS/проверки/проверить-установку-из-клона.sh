#!/bin/bash
set -euo pipefail
export GIT_OPTIONAL_LOCKS=0 GIT_NO_LAZY_FETCH=1 GIT_NO_REPLACE_OBJECTS=1
[[ $# == 1 && $1 =~ ^[0-9a-f]{40}$ ]] || exit 64
expected=$1
url=https://github.com/fum-lab/fuma.git
branch=fum-lab/fuma
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
cd -P "$work"
checkout="$PWD/Чистый клон FUMA"
public_git() {
    GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 GIT_TERMINAL_PROMPT=0 \
        /usr/bin/git -C "$PWD" "$@"
}
remote=$(public_git ls-remote --exit-code "$url" "refs/heads/$branch")
[[ $remote == "$expected"$'\t'"refs/heads/$branch" ]] || {
    echo 'Вершина FUMA отличается от ожидаемой ревизии.' >&2
    exit 2
}
public_git -c http.version=HTTP/1.1 clone --quiet --depth 1 --single-branch --no-tags --branch "$branch" "$url" "$checkout"
cd "$checkout"
[[ $(public_git rev-parse --verify HEAD) == "$expected" ]] || exit 2
[[ $(public_git rev-parse --is-shallow-repository) == true ]] || exit 2
check_tree() {
    public_git status --porcelain --untracked-files=all --ignored > "$work/status"
    [[ ! -s $work/status ]] || { echo 'В клоне есть локальные изменения или файлы.' >&2; exit 1; }
}
check_tree
bash Приложения/FUMA/macOS/проверки/проверить-установку-из-исходников.sh
check_tree
printf 'FUMA FRESH CLONE PASS %s\n' "$expected"
