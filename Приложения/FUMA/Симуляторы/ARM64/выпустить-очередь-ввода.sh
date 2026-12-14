#!/bin/bash
# Профиль пакета вставок в конце текста. Выход — позиция и добавленный скаляр.
set -euo pipefail
root=$(cd "$(dirname "$0")/../../../.." && pwd -P)
probe=${FUMA_PROBE:-"$root/Прототипы/память-структурирующих-операторов/.build/debug/FUMStructuringOperatorMemoryProbe"}
run_graph() {
    "$probe" исполнить --определение "$root/fuma/packages/$1.json" --вход текст |
        jq -ec '."результат"."значение"|fromjson'
}
echo '// @generated FUMA · bash выпустить-очередь-ввода.sh > очередь-ввода.S.inc'
echo '.LeditorCapacity:'
# Число пар, которое поместится при неограниченном входе и без резерва.
for ((used=0; used<=128; used++)); do
    printf '[%d,0,129]\n' "$used" | run_graph обратная-связь/пакет-ввода |
        jq -er 'select(. >= 0 and . <= 28)'
done | paste -sd, - | sed 's/^/    .byte /'
echo '.LeditorPosition:'
for ((pos=0; pos<(512-56)/16; pos++)); do
    printf '{"позиция":[1,%d],"событие":{"начало":[1,%d]}}\n' "$pos" "$pos" |
        run_graph обратная-связь/принять-событие |
        jq -er '"    .byte \(if ."запись"==null then 0 else ."позиция"[1] end)"'
done
echo '.LeditorInsert:'
for ((code=32;code<=126;code++)); do
    jq -cn --argjson c "$code" '{"память":{"текст":"","начало":0,"конец":0,"номер":0},
        "назначение":{"номер":1,"действие":{"операция":"вставить","текст":([$c]|implode)}}}' |
        run_graph текстовый-буфер/переход |
        jq -er 'select(."изменилось" and ."память"."конец"==1)|."память"."текст"|explode|select(length==1)|.[0]'
done | paste -sd, - | sed 's/^/    .byte /'
echo '    .balign 4'
