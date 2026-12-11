#!/bin/bash
set -euo pipefail

[[ $# == 3 && $1 == /* && -d $1 && $3 == /* && ! -e $3 && ! -L $3 ]] || exit 2
image=$1
architecture=$2
output=$3
own=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
backends="$own/../../../../fuma/packages/три-исполнителя"
llvm=${FUMA_LLVM_BIN:-/opt/homebrew/opt/llvm/bin}

case $architecture in
    arm64)
        name=aarch64
        profile='{"архитектура":"aarch64","abi":"aapcs64","возможности":["a64"]}' ;;
    x86_64)
        name=x86_64
        profile='{"архитектура":"x86_64","abi":"sysv","возможности":["x86-64"]}' ;;
    *) exit 2 ;;
esac
page="$image/$name.bin"
selection=$(bash "$backends/найти-страницу-образа.sh" "$image" "$profile" "$page")
IFS=$'\t' read -r index page_sha rows inputs <<< "$selection"

mkdir -- "$output"
for scenario in normal mutation; do
    directory="$output/$scenario"
    mkdir -- "$directory"
    args=()
    expected=OK
    expected_status=0
    if [[ $scenario == mutation ]]; then
        args=(--mutate)
        expected=NO
        expected_status=1
    fi
    {
        printf '.quad %s\n' "$rows"
        /usr/bin/perl "$backends/таблица-переносимого-образа.pl" ${args[@]+"${args[@]}"} < "$inputs"
    } > "$directory/cases.S"
    xcrun clang -arch "$architecture" -O2 -Wall -Wextra -Werror \
        "-DFUMA_GRAPH_MACHINE=\"$page\"" "-DFUMA_CASES=\"$directory/cases.S\"" "-DFUMA_ROW_COUNT=$rows" \
        "$own/страница-образа-unix.c" "$own/страница-образа-unix.S" -o "$directory/verify"
    "$llvm/llvm-objcopy" --dump-section "__TEXT,__fumapage=$directory/машинная-страница.bin" "$directory/verify"
    cmp -- "$page" "$directory/машинная-страница.bin"
    status=0
    /usr/bin/arch "-$architecture" "$directory/verify" > "$directory/результат" || status=$?
    [[ $status == "$expected_status" ]]
    cmp <(printf 'FUMA:UNIX:IMAGE:%s\n' "$expected") "$directory/результат"
    cat "$directory/результат"
done
printf 'Unix %s, индекс %s, страница %s, случаев %s\n' "$architecture" "$index" "$page_sha" "$rows"
