#!/bin/bash
set -euo pipefail
probe=${1:?Укажите FUMStructuringOperatorMemoryProbe}
graph="$(dirname "$0")/сборка-редактора.json"
run() {
    printf '%s' "$1" | "$probe" исполнить --определение "$graph" --вход текст |
        jq -er '."результат"."значение"|fromjson|join(",")'
}
rows=()
for ((i=0;i<32;i++)); do
    changed=$((i&1))
    failed=$(((i>>1)&1))
    main=$(((i>>2)&1))
    enabled=$(((i>>3)&1))
    installed=$(((i>>4)&1))
    build=$((changed || failed))
    install=$((build && main && enabled && installed))
    actual=$(run "[$changed,$failed,$main,$enabled,$installed]")
    rows+=("$actual")
    [[ "$actual" == "$failed,$build,$install" ]] || { echo "Ошибка $i $actual" >&2; exit 1; }
done
for bad in '[]' '[0,1,1,1]' '[2,0,1,1,1]' '[1,0,1,1,false]' '[0,0,0,0,0,1]'; do
    if run "$bad" >/dev/null 2>&1; then echo "Принят $bad" >&2; exit 1; fi
done
echo 'FUMA 32/32, отказов 5/5'
table=Инструменты/fum-kommit/Sources/kommit/РешенияСборки.swift
generate() {
    echo '// Создано из сборка-редактора.json через проверить-сборку.sh. Не править вручную.'
    echo 'let решенияСборки: [(отметить: Bool, собрать: Bool, установить: Bool)] = ['
    printf '    (%s),\n' "${rows[@]}" | sed 's/0/false/g;s/1/true/g;s/,/, /g;s/), $/),/'
    echo ']'
}
if [[ ${2-} == --выпустить ]]; then generate > "$table"; else generate | cmp "$table" -; fi
