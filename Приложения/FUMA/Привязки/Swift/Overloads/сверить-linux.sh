#!/bin/bash

ожиданиеПерегрузок() {
    local dir
    dir=$(dirname "${BASH_SOURCE[0]}")
    jq -ncSe --slurpfile input "$dir/проверка.jsonl" --slurpfile expected "$dir/ожидание.jsonl" \
        --slurpfile unavailable "$dir/отказы-linux.json" '
        ($unavailable[0] | keys) as $keys |
        if ($unavailable | length) != 1 or ($input | length) == 0 or
            ($input | map(.id)) != ($expected | map(.id)) or
            ($keys - ($input | map(."операция") | unique)) != []
        then error("Состав потока Linux") else . end |
        range(0; $input | length) as $i |
        if $unavailable[0][$input[$i]."операция"] then
            {id:$input[$i].id,"ошибка":"неизвестная-операция"}
        else $expected[$i] end'
}

вызовыПерегрузок() {
    local dir
    dir=$(dirname "${BASH_SOURCE[0]}")
    awk -F '"' 'FILENAME==ARGV[1] {excluded[$1]=1; next}
        /^ +try (await )?выполнить(Изменение|Ожидание)?\(&память, "/ && !($2 in excluded) {
            sub(/^ +/, ""); print
        }' <(jq -r 'keys[]' "$dir/отказы-linux.json") "$1"
}

проверитьКаталогSwiftLinux() {
    local keys count
    keys=$(awk -F '"' '/^        добавить(Изменение|Ожидание)?\("Swift[.]/{ print $2 }' Перегрузки.swift | sort)
    [[ -n $keys ]] || return 1
    count=$(printf '%s\n' "$keys" | wc -l)
    jq -cn --argjson count "$count" 'range(0;$count;32) |
        {id:tostring,"операция":"каталог-функций","аргументы":{"префикс":"Swift.","начало":tostring}}' |
        ./fum --поток-нативных-вызовов |
        jq -er --argjson count "$count" '."результат" | fromjson |
            if ."всего"!=$count then error("Состав каталога Swift Linux")
            else ."функции"[]."операция" end' |
        sort | cmp - <(printf '%s\n' "$keys")
    printf 'Каталог Swift Linux: %d ключей совпали\n' "$count"
}

проверитьПерегрузкиLinux() {
    local dir expected reference expectedDiagnostics expectedStatus=0 diagnostics status=0 errors translation runner
    local args=()
    dir=$(dirname "${BASH_SOURCE[0]}")
    [[ $(uname -s) == Linux && $(uname -m) == aarch64 ]] || return 2
    проверитьКаталогSwiftLinux
    expected=$(ожиданиеПерегрузок)
    # Допуск проверяется компилятором и обновляется при изменении состава отказывающих членов.
    reference=$(patch --silent --fuzz=0 --output=- "$dir/перевод.swift" < "$dir/../Linux.diff" && printf .)
    expectedDiagnostics=$(jq -r '.[]' "$dir/отказы-linux.json" | sort)
    if [[ -n $expectedDiagnostics ]]; then expectedStatus=1; fi
    diagnostics=$(printf %s "${reference%.}" | "$swiftc" "${flags[@]}" -typecheck - 2>&1) || status=$?
    errors=$(printf '%s\n' "$diagnostics" | sed -nE 's/^([^:]+:[0-9]+(:[0-9]+)?: )?error: (.*)$/\3/p' | sort)
    if [[ $status != "$expectedStatus" || $errors != "$expectedDiagnostics" ]]; then
        printf '%s\n' "$diagnostics" >&2
        echo "Изменились диагностики Linux для потока перегрузок" >&2
        return 1
    fi

    translation=$(./fum --перевести-вызовы-в-swift < "$dir/проверка.jsonl" && printf .)
    printf %s "${translation%.}" | вызовыПерегрузок - | cmp - <(вызовыПерегрузок "$dir/перевод.swift")
    printf %s "${translation%.}" > перевод-перегрузок.swift
    собратьПрограмму перевод-перегрузок перегрузки.o -module-name translated перевод-перегрузок.swift
    for runner in fum перевод-перегрузок; do
        args=()
        if [[ $runner == fum ]]; then args=(--поток-нативных-вызовов); fi
        "./$runner" "${args[@]}" < "$dir/проверка.jsonl" |
            jq -cS 'del(."процесс")' | cmp - <(printf '%s\n' "$expected")
    done
    printf 'Linux ARM64: %s ответов у каждого исполнителя, SHA-256 перевода ' "$(wc -l < "$dir/проверка.jsonl")"
    sha256sum < перевод-перегрузок.swift
}

if [[ $0 == "${BASH_SOURCE[0]}" ]]; then
    set -euo pipefail
    [[ $# == 1 && $1 == --ожидание ]] || exit 2
    ожиданиеПерегрузок
fi
