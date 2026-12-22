#!/bin/bash
set -euo pipefail
dir=$(dirname "$0")
# Независимые ожидания для границы обзора. Метки формируются штатным разбором.
jq -cn '
    def page($n; $tail; $mode; $answer):
        {"страница":["<meta>"*$n+$tail],"ожидание":[$mode,$answer]};
    page(63;"<title>edge</title>";4;["edge"]),
    page(64;"<title>late</title>";4;["late"]),
    ((["<!--","-->"],["<script>","</script>"],["<style>","</style>"]) as $pair |
        page(63;$pair[0]+"<title>fake</title>"*40+$pair[1]+"<title>real</title>";4;["real"])),
    page(63;"<title>first</title><title>later</title>";4;["first"]),
    page(63;"<title>bad<title>later</title>";4;[]),
    page(128;"";0;[])' |
while IFS= read -r row; do
    if [[ ${1-} == --страницы ]]; then printf '%s\n' "$row"; continue; fi
    jq -ce '."страница"' <<< "$row" | jq -c --argjson series false -f "$dir/метки.jq" |
        jq -sc --argjson row "$row" '
            if length<2 or any(range(1;length) as $i | .[$i-1][-1] != .[$i][0]; .)
            then error("Нарушена общая метка блоков") end |
            {"блоки":true,"вход":[0,4,.],"ожидание":$row."ожидание"}'
done | jq -s --arg mode "${1-}" '
    if length!=8 then error("Потерян пример границы")
    elif $mode=="--страницы" then .
    elif $mode!="" then error("Неизвестный режим")
    else . + [
        {"блоки":true,"вход":[0,4,[]],"ожидание":[0,[]]},
        {"блоки":true,"вход":[0,4,[[["script",""]],[["/script",""],["title","ok"],["/title",""]]]],"ожидание":[4,["ok"]]},
        {"блоки":true,"вход":[0,4,[[["title","ok"],["/title",""]],[["bad"]]]],"отказ":"значение"},
        {"блоки":true,"вход":[0,4,[[["script",1]]]],"отказ":"значение"},
        {"блоки":true,"вход":[0,4,[[range(66)|["meta",""]]]],"отказ":"значение"},
        {"блоки":true,"вход":[0,4,[[["style",""]],[],[["title","fake"],["/title",""]]]],"ожидание":[3,[]]}
    ] end'
