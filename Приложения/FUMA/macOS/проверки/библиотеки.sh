#!/bin/bash
set -euo pipefail
mkdir -p .fum-sdk
swiftc -swift-version 6 Приложения/FUMA/macOS/проверки/метки.swift -o .fum-sdk/метки
gen() { .fum-sdk/метки --библиотеки; }
registry=Приложения/FUMA/Привязки/библиотеки.json
gen < "$registry" | cmp - Приложения/FUMA/macOS/Sources/ИсполнениеОператора/Библиотеки.swift
output=$(jq '. + [{"имя":"example9","суффикс":"Example"}]' "$registry" | gen)
grep -Fq '#if FUMA_EXAMPLE9' <<< "$output"
grep -Fq 'подключитьExample()' <<< "$output"
for filter in '. + .' '.[0]["имя"]="../git"' '.[0]["суффикс"]="Git()"' '. + [.[0] | .["имя"]="other"]' '. + [.[0] | .["суффикс"]="Other"]' '[]'; do
    input=$(jq "$filter" "$registry")
    rc=0
    output=$(gen <<< "$input") || rc=$?
    [[ "$rc" == 2 && -z "$output" ]]
done
.fum-sdk/метки
