#!/bin/bash
set -euo pipefail

[[ $# == 2 && $1 == /*.app && $2 == /* && ! -e $2 && ! -L $2 ]] || exit 2
app=$1
output=$2
contents="$app/Contents"
editor="$contents/MacOS/fum-text-window"
plist="$contents/Info.plist"
[[ -x $editor ]] || exit 2
/usr/bin/codesign --verify --deep --strict "$app"
[[ $(/usr/bin/plutil -extract FUMADefaultEditorRuntime raw "$plist") == unix ]] || exit 2
worktree=$(/usr/bin/plutil -extract FUMAChangeWorktree raw "$plist")

git_read() {
    GIT_OPTIONAL_LOCKS=0 GIT_NO_LAZY_FETCH=1 GIT_NO_REPLACE_OBJECTS=1 /usr/bin/git -C "$worktree" "$@"
}

# Приёмка запускает пишущего агента только на двухфайловой фикстуре.
if [[ $worktree != /* || ! -f $worktree/.git || -L $worktree/.git ]]; then exit 2; fi
root=$(git_read rev-parse --show-toplevel)
branch=$(git_read symbolic-ref HEAD)
files=$(git_read ls-files)
state=$(git_read status --porcelain=v1)
if [[ $root != "$worktree" || $branch != refs/heads/codex/fuma-fixture* ||
      $files != $'.gitignore\nFUMA.txt' || -n $state ]]; then
    printf 'Нужна чистая двухфайловая фикстура Codex.\n' >&2
    exit 2
fi
printf 'OLD\n' | cmp - "$worktree/FUMA.txt"
before=$(git_read rev-parse HEAD)

mkdir "$output"
mkdir "$output/"{ответы,правка,отказ}

run() {
    local command=$1 history=$2 receipt=$3 expected=$4
    /usr/bin/time -p "$editor" "$command" --история "$output/$history" \
        > "$output/$receipt.stdout" 2> "$output/$receipt.stderr"
    printf '%s\n' "$expected" | cmp - "$output/$receipt.stdout"
}

run --проверить-агента-fumos-unix ответы живые-ответы FUMA:UNIX:CANVAS:CODEX:OK
run --проверить-восстановление-агента-fumos-unix ответы повтор-ответа FUMA:UNIX:CANVAS:CODEX:OK
jq -es 'length == 2 and all(.[]; .["квитанцияМодели"]["sha256Входа"] | test("^sha256:[a-f0-9]{64}$"))' \
    "$output/ответы"/холст-*.json > /dev/null
cp -R "$output/ответы" "$output/подмена-квитанции"
record="$output/подмена-квитанции/холст-00000000000000000001.json"
jq '.["квитанцияМодели"]["sha256Входа"] = ("sha256:" + ("0" * 64))' "$record" > "$record.tmp"
mv "$record.tmp" "$record"
status=0
"$editor" --проверить-восстановление-агента-fumos-unix --история "$output/подмена-квитанции" \
    > "$output/подмена-квитанции.stdout" 2> "$output/подмена-квитанции.stderr" || status=$?
[[ $status == 2 && ! -s $output/подмена-квитанции.stdout ]] || exit 1

run --проверить-изменение-fuma правка живая-правка FUMA:UNIX:CANVAS:CHANGE:OK
printf 'NEW\n' | cmp - "$worktree/FUMA.txt"
[[ $(git_read status --porcelain=v1) == ' M FUMA.txt' ]] || exit 1
run --проверить-повтор-изменения-fuma правка повтор-правки FUMA:UNIX:CANVAS:CHANGE:OK

status=0
"$editor" --проверить-изменение-fuma --история "$output/отказ" \
    > "$output/занято.stdout" 2> "$output/занято.stderr" || status=$?
[[ $status == 2 ]] || exit 1
/usr/bin/grep -Fx 'Изменение FUMA: занято' "$output/занято.stderr" > /dev/null
[[ ! -e $output/отказ/холст-00000000000000000001.json ]] || exit 1
printf 'NEW\n' | cmp - "$worktree/FUMA.txt"
[[ $(git_read status --porcelain=v1) == ' M FUMA.txt' &&
   $(git_read rev-parse HEAD) == "$before" && $(git_read symbolic-ref HEAD) == "$branch" ]] || exit 1
printf 'FUMA:UNIX:DEMO:OK\n'
