#!/bin/bash
set -euo pipefail

[[ $# == 2 && $1 == /* && $2 == /* && -d $1 ]] || {
    echo 'Укажите абсолютные пути к подписанному FUMA.app и новому каталогу результата.' >&2
    exit 64
}
source_app=$1
output=$2
codesign --verify --deep --strict "$source_app"
mkdir "$output"
fixture="$output/Fixture.app"
ditto "$source_app" "$fixture"
identifier="fum.app.text-editor.window-regression.$(uuidgen | tr '[:upper:]' '[:lower:]')"
/usr/libexec/PlistBuddy -c "Set CFBundleIdentifier $identifier" "$fixture/Contents/Info.plist"
codesign --force --sign - "$fixture"
codesign --verify --deep --strict "$fixture"
resources="$fixture/Contents/Resources"

проверить(){
    local mode=$1 predicate=$2 run="$output/$1"
    shift 2
    mkdir "$run"
    if [[ ${1:-} == архив ]]; then
        mkdir "$run/history"
        set -- --история "$run/history"
    fi
    if ! open -n -W -a "$fixture" --stdout "$run/ответ.json" --stderr "$run/диагностика.log" \
        --args "--проверка-$mode" "$resources" "$@" 2>"$run/запуск.log"; then
        if ! grep -q 'failed .* with error -600' "$run/запуск.log" ||
            [[ -s "$run/ответ.json" || -s "$run/диагностика.log" ]]; then
            cat "$run/запуск.log" >&2
            exit 65
        fi
        sleep 0.5
        open -n -W -a "$fixture" --stdout "$run/ответ.json" --stderr "$run/диагностика.log" \
            --args "--проверка-$mode" "$resources" "$@" 2>>"$run/запуск.log"
    fi
    if ! jq -es "length == 1 and (.[0] | ($predicate))" "$run/ответ.json" >/dev/null; then
        echo "Не прошла сверка квитанции $mode. Диагностика в $run" >&2
        exit 65
    fi
    printf '%s\n' "$mode OK"
}

проверить целого-листа '
    ."строк" == 420 and ."новаяВерсия" == 8 and ."провереноДействийКлавиатуры" == 4 and
    ."полноэкранныйКадр" > 0 and ."кадрПослеВозврата" > ."полноэкранныйКадр"' архив
проверить стрелок-при-переносе '
    map(."начало") == [0,1,0,0,0] and map(."видимыеНачала") == [[0,1],[0,1],[0,1],[1,2],[0,1]]'
проверить бустрофедона '
    map(."выделение") == [[0,0],[7,8],[8,8]] and
    all(.[]; [."строки"[]."начало"] == [0,7,14,21,28,35,42,49,56,63,70,73])' архив
проверить грамматического-переноса '
    ."строки" == [[0,4],[4,15],[16,27],[27,31],[32,44],[44,48]] and
    ."контроль" == [[0,11],[11,15],[16,27],[27,31],[32,44],[44,48]]'
проверить восстановления-набора '
    ."восстановленнаяВерсия" == 3 and ."версияПослеEnter" == 4 and ."последнийКадр" > 0' архив

проверить_фон(){
    local run="$output/фонового-режима" waiter pid="" attempt result=0
    mkdir -p "$run/history"
    open -n -W -a "$fixture" --stdout "$run/ответ.json" --stderr "$run/диагностика.log" \
        --args --проверка-фонового-режима "$resources" --история "$run/history" &
    waiter=$!
    for ((attempt=0; attempt<200; attempt++)); do
        if [[ -f "$run/диагностика.log" ]]; then
            pid=$(sed -nE 's/^окно закрыто ([0-9]+)$/\1/p' "$run/диагностика.log")
        fi
        if [[ "$pid" =~ ^[0-9]+$ ]]; then
            open -a "$fixture" || result=$?
            break
        fi
        kill -0 "$waiter" 2>/dev/null || break
        sleep 0.05
    done
    wait "$waiter" || result=$?
    if [[ $result != 0 || ! "$pid" =~ ^[0-9]+$ ]] ||
        ! jq -es --arg pid "$pid" 'length == 1 and (.[0] |
            (.pid|tostring) == $pid and ."версия" == 1 and ."текст" == "p" and
            (."лист"|type == "string" and length > 0))' "$run/ответ.json" >/dev/null ||
        kill -0 "$pid" 2>/dev/null; then
        echo "Не прошла сверка фонового режима. Диагностика в $run" >&2
        exit 65
    fi
    printf '%s\n' 'фонового-режима OK'
}
проверить_фон
