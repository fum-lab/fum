#!/bin/bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd -P)
{
    printf '['
    cat "$here/переход-окон.fuma"
    printf ','
    cat "$here/бюджет-окон.fuma"
    printf ','
    cat "$here/окно-запросов.fuma"
    printf ']'
} | "$1" исполнить --определение "$here/связать-окна.fuma" --вход текст |
    jq -ce '."результат"."значение"|fromjson'
