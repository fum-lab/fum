#!/bin/bash
set -euo pipefail
[[ $# == 1 && $1 == /*.app ]] || exit 2
app=$(cd -P -- "$1" && pwd -P)
codesign --verify --deep --strict "$app"
binary="$app/Contents/MacOS/fum-text-window"
resources="$app/Contents/Resources"
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
mkdir "$work/home" "$work/history"
cd -P "$work"
work=$PWD
editor=(/usr/bin/env -i HOME="$work/home" PATH=/usr/bin:/bin:/usr/sbin:/sbin
    DEVELOPER_DIR="$work/no-xcode" "$binary")
run_editor() {
    "${editor[@]}" \
        --проверить-запись-страниц-без-окна "$resources" "$work/history"
}
run_editor > result.json
jq -e '."версия-текста" > 0 and ."версия-листа" > ."версия-текста" and
       ."кадр-холста" > 0 and ."страниц-версии-текста" == 1' result.json >/dev/null
ditto history before
"${editor[@]}" \
    --состояние-истории "$work/history" > restored.json
jq -e -s 'length == 2 and .[0]."версия-листа" == .[1]."версия" and
    (.[1] | ."графем" == 4 and ."начало" == 4 and ."конец" == 4 and
     ."естьОтмена" == true and ."неполныйХвост" == false)' result.json restored.json >/dev/null
diff -qr before history
code=0
run_editor > second.json 2> second.err || code=$?
[[ $code == 2 && ! -s second.json ]] || exit 1
grep -Fq проверкаВводаТребуетПустогоСеанса second.err
if grep -Fq sandbox_extension_issue_file_to_process second.err; then
    cat second.err >&2
    exit 1
fi
diff -qr before history
mkdir unicode
"${editor[@]}" --проверить-команды-без-окна "$resources" "$work/unicode" --unicode > input.json
ditto unicode saved
reader=("${editor[@]}" --состояние-истории "$work/unicode" --сверить-текст-stdin)
printf 'aйёa' | "${reader[@]}" > unicode.json
jq -es 'length == 2 and .[0]."версия-текста" == .[1]."версия" and
    (.[1] | ."графем" == 4 and ."начало" == 4 and ."конец" == 4 and
     ."естьОтмена" == true and ."неполныйХвост" == false)' input.json unicode.json >/dev/null
diff -qr saved unicode
# Заменяем ё на е с отдельным знаком диерезиса.
code=0
printf 'aйе\314\210a' | "${reader[@]}" > mismatch.json 2> mismatch.err || code=$?
[[ $code == 2 && ! -s mismatch.json ]] || exit 1
grep -Fq несовпадениеТекста mismatch.err
diff -qr saved unicode
cat result.json
