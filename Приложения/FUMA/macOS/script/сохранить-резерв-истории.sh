#!/bin/bash
set -euo pipefail
umask 077
if [[ $# != 4 || $1 != /* || $2 != /* || $3 != /* || ! $4 =~ ^[[:alnum:]_.-]+/[[:alnum:]_.-]+$ ]]; then
    printf 'Использование: %s КАТАЛОГ_РЕЗЕРВА АРХИВ РЕДАКТОР ВЛАДЕЛЕЦ/РЕПОЗИТОРИЙ\n' "$0" >&2
    exit 64
fi
base=$1
history=$2
app=$3
repo=$4
meta="$base/git/.git"
ref=refs/heads/main
remote="https://github.com/$repo.git"
git_history() { git --git-dir="$meta" --work-tree="$history" -C "$history" "$@"; }
[[ ! -L "$history" && "$(stat -f %Lp "$history")" == 700 ]]
mkdir "$base/занято" || exit 75
trap 'rmdir "$base/занято"' EXIT
[[ "$(git_history symbolic-ref HEAD)" == "$ref" ]]
[[ "$(git_history remote get-url --all --push origin)" == "$remote" ]]
[[ "$(gh api "repos/$repo" --jq '.full_name + ":" + .visibility')" == "$repo:private" ]]
# При открытом редакторе берём только подтверждённую копию.
request=''
if /usr/bin/pgrep -f -x "$app" >/dev/null; then
    queue="${history%/*}/Резерв-${history##*/}"
    mkdir -p "$queue"
    [[ ! -L "$queue" && "$(stat -f %Lp "$queue")" == 700 ]]
    request="$queue/$(/usr/bin/uuidgen)"
    mkdir "$request"
    for ((attempt=0; attempt<30; attempt++)); do
        [[ ! -f "$request/отказ" ]] || exit 74
        [[ ! -f "$request/готово" ]] || break
        sleep 1
    done
    [[ -f "$request/готово" && "$(cat "$request/готово")" == 'fuma.снимок-истории.1' ]] || exit 75
    history="$request/Снимок"
    [[ ! -L "$history" && "$(stat -f %Lp "$history")" == 700 ]]
fi
# Проверяем составную копию штатным читателем до изменения Git.
unexpected=$(cd "$history" && find . ! -type d ! -type f -print) || exit 74
[[ -z "$unexpected" ]] || exit 74
unexpected=$(cd "$history" && find . -type f ! -name 'сегмент.fumobs' ! -name 'размер-*.json' \
    ! -path './Продолжения/полнота' -print) || exit 74
[[ -z "$unexpected" ]] || exit 74
if [[ -d "$history/Продолжения" ]]; then
    "$app" --состояние-истории "$history" >/dev/null 2>&1 || exit 74
fi
# Сверяем сохранённые пути и у открытого, и у закрытого источника.
paths=$(git_history -c core.quotePath=false ls-tree -r --name-only HEAD) || exit 74
while IFS= read -r entry; do
    [[ -z "$entry" || -f "$history/$entry" ]] || exit 74
done <<< "$paths"
git_history add -f -A -- .
first=$(git_history write-tree)
git_history add -f -A -- .
[[ "$(git_history write-tree)" == "$first" ]] || exit 75
if ! git_history diff --cached --quiet; then
    git_history -c core.hooksPath=/dev/null -c commit.gpgsign=false -c user.name='FUMA Backup' -c user.email='fuma-backup@users.noreply.github.com' commit -qm 'Сохранить каталог истории FUMA'
fi
oid=$(git_history rev-parse --verify HEAD)
[[ "$(git_history rev-parse 'HEAD^{tree}')" == "$first" ]]
current=$(git_history ls-remote --refs origin "$ref")
if [[ "$current" != "$oid"$'\t'"$ref" ]]; then
    [[ "$(gh api "repos/$repo" --jq '.visibility')" == private ]]
    git_history push origin "$oid:$ref"
    [[ "$(git_history ls-remote --refs origin "$ref")" == "$oid"$'\t'"$ref" ]]
fi
if [[ -n "$request" ]]; then
    /bin/rm -r -- "$request/Снимок"
fi
printf 'Подтверждён резерв %s\n' "$oid"
