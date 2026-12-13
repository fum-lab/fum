#!/bin/bash
set -euo pipefail

[[ $# == 1 && -r $1 ]] || exit 2
own=$(cd "$(dirname "$0")" && pwd -P)
jq -ce --slurpfile qwerty "$own/../раскладка-клавиатуры/латиница.json" \
        --slurpfile dvorak "$own/../раскладка-клавиатуры/дворак.json" '
        .[] | .["раскладка"] as $name
        | if $name == null then .
          elif $name == "латиница" then .["вход"]["раскладка"] = $qwerty[0]
          elif $name == "дворак" then .["вход"]["раскладка"] = $dvorak[0]
          else error("Неизвестная раскладка эталона") end
        | {"вход": .["вход"], "ожидание": .["ожидание"]}' \
        "$1"
