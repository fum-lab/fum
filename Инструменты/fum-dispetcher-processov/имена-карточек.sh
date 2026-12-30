#!/bin/bash
# Из корня FUM. Переводит штатный преобразователь LinguisticKit.
set -euo pipefail
translate=${1:?путь к преобразователю}
names() {
  jq -ce 'map(if test("[А-Яа-яЁё]") and (test("[^А-Яа-яЁёA-Za-z0-9 -]")|not)
    then gsub("[ -]+";" ") | sub("^ ";"") | sub(" $";"")
    else error("Нужно русское название, допускаются обозначения платформ и цифры") end)' |
    "$translate" |
    jq -ce 'map(ascii_downcase | gsub(" ";"-") |
      if length<=100 and test("^[a-z0-9]+(-[a-z0-9]+)*$") then .
      else error("Недопустимое имя карточки") end) |
      if length==(unique|length) then . else error("Совпали имена карточек") end'
}
case "${2:-}" in
  имя)
    shift 2
    test "$#" -gt 0
    jq -cn --args '$ARGS.positional' -- "$@" | names |
      jq -er --argjson count "$#" 'if length==$count then .[] else error("Число переводов") end'
    ;;
  сверить)
    test "$#" -le 3
    exec .build/release/fum-dispetcher-processov сверить-указатель "${@:3}"
    ;;
  *) echo 'Ожидается имя НАЗВАНИЕ или сверить [ИМЯ]' >&2; exit 2 ;;
esac
