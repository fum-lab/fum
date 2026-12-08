#!/bin/bash
set -euo pipefail

fail() { printf '%s\n' "$1" >&2; exit 2; }
[[ $# -ge 2 ]] || fail 'Укажите полный OID и относительный путь проверочного сценария.'
candidate=$1
scenario=$2
shift 2
root=$(pwd -P)
git_root() {
    /usr/bin/env -i PATH=/usr/bin:/bin GIT_CONFIG_NOSYSTEM=1 GIT_CONFIG_GLOBAL=/dev/null \
        GIT_ATTR_NOSYSTEM=1 GIT_NO_LAZY_FETCH=1 GIT_NO_REPLACE_OBJECTS=1 \
        /usr/bin/git -C "$root" -c core.attributesFile=/dev/null "$@"
}
[[ $(git_root rev-parse --show-toplevel) == "$root" ]] ||
    fail 'Запустите проверку из корня основного репозитория.'
git_dir=$(git_root rev-parse --absolute-git-dir)
common_dir=$(git_root rev-parse --path-format=absolute --git-common-dir)
[[ "$git_dir" == "$common_dir" ]] || fail 'Связанное рабочее дерево не является корнем интеграции.'
[[ $candidate =~ ^([0-9a-f]{40}|[0-9a-f]{64})$ ]] || fail 'Нужен полный OID коммита.'
[[ $(git_root rev-parse --verify "$candidate^{commit}") == "$candidate" ]] ||
    fail 'OID должен обозначать коммит.'
case "/$scenario/" in
    *'/../'*|*'/./'*|*'//'*) fail 'Путь сценария должен быть относительным и нормализованным.' ;;
esac
[[ "$scenario" == *.sh ]] || fail 'Укажите отслеживаемый сценарий Bash.'
entry=$(git_root ls-tree "$candidate" -- "$scenario")
[[ "$entry" == "100644 blob "* || "$entry" == "100755 blob "* ]] ||
    fail 'Сценарий отсутствует в коммите или не является обычным файлом.'
[[ ! -s "$git_dir/info/attributes" ]] || fail 'Локальные атрибуты могут изменить экспорт Git.'
if git_root grep -q -E 'export-(ignore|subst)' "$candidate" -- ':(glob)**/.gitattributes'; then
    fail 'Атрибуты коммита могут изменить экспорт Git.'
else
    [[ $? == 1 ]] || fail 'Не удалось проверить атрибуты коммита.'
fi
git_root ls-tree -r "$candidate" | awk '$1 == "120000" { unsafe=1 } END { exit unsafe }' ||
    fail 'Символьная ссылка может вывести проверку за пределы экспорта.'

workspace=$(mktemp -d /private/tmp/fum-integration.XXXXXXXX)
trap 'rm -rf -- "$workspace"' EXIT
mkdir "$workspace/tree" "$workspace/tmp"
git_root archive --format=tar "$candidate" | /usr/bin/tar -xf - -C "$workspace/tree"
[[ -f "$workspace/tree/$scenario" ]] || fail 'Сценарий отсутствует в экспорте.'
printf 'Интеграционная проверка коммита %s\n' "$candidate"
(
    cd "$workspace/tree"
    /usr/bin/env -i PATH=/opt/homebrew/bin:/usr/bin:/bin:/usr/sbin:/sbin \
        LANG=en_US.UTF-8 TMPDIR="$workspace/tmp" /bin/bash "./$scenario" "$@"
)
