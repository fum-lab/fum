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
read_address() {
    "${editor[@]}" --состояние-истории "$1" --адрес-версии </dev/null
}
read_address "$work/unicode" > head.json
jq -es 'length == 1 and (.[0] | keys == ["адрес","версия"] and ."версия" == 8
    and (."адрес" | startswith("версия:8:")))' head.json >/dev/null
head_address=$(jq -er '."адрес"' head.json)
ditto unicode interrupted
printf x >> interrupted/сегмент.fumobs
ditto interrupted interrupted-before
"${editor[@]}" --состояние-истории "$work/interrupted" > partial.json
jq -e '."неполныйХвост" == true and ."версия" == 8' partial.json >/dev/null
code=0
read_address "$work/interrupted" > partial-address.json 2> partial.err || code=$?
[[ $code == 2 && ! -s partial-address.json ]] || exit 1
diff -qr interrupted-before interrupted
check_version() {
    "${editor[@]}" --состояние-истории "$1" --проверить-адрес-версии < "$2"
}
reject_version() {
    local rc=0
    check_version "$1" "$2" > bad-ref.json 2> bad-ref.err || rc=$?
    [[ $rc == 2 && ! -s bad-ref.json ]] || exit 1
}
check_version "$work/unicode" head.json > confirmed.json
jq -es '. == [{"версия":8,"текущая":8}]' confirmed.json >/dev/null
reject_version "$work/interrupted" head.json
diff -qr interrupted-before interrupted
sed 's/"версия" : 8/"версия" : 7/' head.json > changed.json
jq -e '."версия" == 7' changed.json >/dev/null
reject_version "$work/unicode" changed.json
cat head.json head.json > twice.json
reject_version "$work/unicode" twice.json
reject_version "$work/unicode" /dev/null
printf '%1025s' x > oversized.json
reject_version "$work/unicode" oversized.json
sed '/"версия" : 8/i\
  "версия" : 8,
' head.json > duplicate.json
reject_version "$work/unicode" duplicate.json
version_reader=("${editor[@]}" --состояние-истории "$work/unicode" --версия)
printf 'aйё' | "${version_reader[@]}" 6 --сверить-текст-stdin > earlier.json
jq -es 'length == 1 and (.[0] | ."версия" == 6 and ."текущая" == 8 and
    ."начало" == 3 and ."конец" == 3 and (has("текст") | not))' earlier.json >/dev/null
address=$(jq -er '."адрес" | select(startswith("версия:6:"))' earlier.json)
printf 'aйё' | "${version_reader[@]}" "$address" --сверить-текст-stdin > by-address.json
cmp earlier.json by-address.json
mkdir independent
"${editor[@]}" --проверить-команды-без-окна "$resources" "$work/independent" --unicode > independent.json
other=("${editor[@]}" --состояние-истории "$work/independent" --версия)
printf 'aйё' | "${other[@]}" 6 --сверить-текст-stdin > other.json
code=0
printf 'aйёa' | "${other[@]}" "$head_address" --сверить-текст-stdin > foreign.json 2> foreign.err || code=$?
[[ $code == 2 && ! -s foreign.json ]] || exit 1
reject_version "$work/independent" head.json
foreign=$(jq -er '."адрес"' other.json)
[[ $address != "$foreign" ]] || exit 1
for invalid in "$foreign" "$address:" "${address/версия:6:/версия:06:}"; do
    code=0
    printf 'aйё' | "${version_reader[@]}" "$invalid" --сверить-текст-stdin > rejected.json 2> rejected.err || code=$?
    [[ $code == 2 && ! -s rejected.json ]] || exit 1
done
for number in 6 999 -1 xyz; do
    code=0
    printf 'aйёa' | "${version_reader[@]}" "$number" --сверить-текст-stdin > rejected.json 2> rejected.err || code=$?
    [[ $code == 2 && ! -s rejected.json ]] || exit 1
done
printf 'aйёa' | "${reader[@]}" > current.json
cmp unicode.json current.json
diff -qr saved unicode
mkdir undo redo wrong occupied
printf keep > occupied/marker
cycle=("${editor[@]}" --проверить-команды-без-окна "$resources")
code=0
"${cycle[@]}" "$work/unicode" "$work/wrong" --unicode-redo > wrong.json 2> wrong.err || code=$?
[[ $code == 2 && ! -s wrong.json && -z $(ls -A wrong) ]] || exit 1
code=0
"${cycle[@]}" "$work/unicode" "$work/occupied" --unicode-undo > occupied.json 2> occupied.err || code=$?
[[ $code == 2 && ! -s occupied.json && $(ls -A occupied) == marker && $(cat occupied/marker) == keep ]] || exit 1
"${cycle[@]}" "$work/unicode" "$work/undo" --unicode-undo > undo.json
printf 'aйё' | "${editor[@]}" --состояние-истории "$work/undo" --сверить-текст-stdin > short.json
jq -es 'length == 2 and .[0]."версия-текста" == .[1]."версия" and
    (.[1] | ."графем" == 3 and ."начало" == 3 and ."конец" == 3 and
     ."естьПовтор" == true and ."неполныйХвост" == false)' undo.json short.json >/dev/null
read_address "$work/undo" > undo-head.json
jq -e --arg address "$address" '."версия" == 6 and ."адрес" == $address' undo-head.json >/dev/null
printf 'aйёa' | "${editor[@]}" --состояние-истории "$work/undo" --версия "$head_address" --сверить-текст-stdin > future.json
jq -e '."версия" == 8 and ."текущая" == 6' future.json >/dev/null
ditto undo saved-undo
check_version "$work/undo" head.json > previous.json
jq -es '. == [{"версия":8,"текущая":6}]' previous.json >/dev/null
"${cycle[@]}" "$work/undo" "$work/redo" --unicode-redo > redo.json
printf 'aйёa' | "${editor[@]}" --состояние-истории "$work/redo" --сверить-текст-stdin > long.json
printf 'aйё' | "${editor[@]}" --состояние-истории "$work/redo" --версия "$address" --сверить-текст-stdin > copied.json
cmp earlier.json copied.json
read_address "$work/redo" > redo-head.json
cmp head.json redo-head.json
check_version "$work/redo" head.json > after-redo.json
cmp confirmed.json after-redo.json
cmp input.json redo.json
cmp unicode.json long.json
diff -qr saved unicode
diff -qr saved-undo undo
cat result.json
