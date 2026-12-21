#!/bin/bash
set -euo pipefail
probe=${1:?Нужен исполнитель FUMA}
bench=${2:-.build/debug/fum-sravnitj-webkit}
dir=$(dirname "$0")
# Независимые ожидания для встроенных документов. Сбой сравнения не скрываем.
result=$(/usr/bin/perl -e 'alarm 45; exec @ARGV or die $!' "$bench" "$dir/заголовок.sh" "$probe")
printf '%s\n' "$result" | jq -se '
    length == 8 and map(.fuma) == map(.webkit) and
    map(.webkit) == ["start","late","real","A & B","&lt; < © &","Aё😀€&lt;","����","Az B! C"] and
    all(.[]; ."первыйWebKitNS">0 and ."первыйFUMANS">0 and (.fumaNS|length)==5 and (.webkitNS|length)==5 and
        all(.fumaNS[],.webkitNS[]; .>0))' >/dev/null
printf '%s\n' "$result"
