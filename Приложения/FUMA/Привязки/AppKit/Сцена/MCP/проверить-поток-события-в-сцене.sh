#!/bin/bash
set -euo pipefail

segment_dir=${1:?Укажите абсолютный каталог истории сцены}
event=${2:?Укажите UUID события}
after=${3:?Укажите UUID версии сцены после события}
[[ $# = 3 && $segment_dir = /* && "$(sw_vers -productVersion)" = 27.3 ]] || exit 2
scene=${BASH_SOURCE[0]%/*}
app="$PWD/.fum-sdk/app-modules-27/debug"
build="$PWD/.fum-sdk/arm64-apple-macos27.3/проверка-потока-события-в-сцене"

manifest=$("$app/fum-mcp" --поток-события-в-сцене "$segment_dir" "$event" "$after")
program=$(jq -ce '.["поток"][]' <<<"$manifest")

/bin/bash "$scene/собрать-перевод-потока.sh" "$app/fum" "$app/fum-mcp" "$build/событие" --события <<<"$program"
/bin/bash "$scene/собрать-перевод-потока.sh" "$app/fum" "$app/fum-mcp" "$build/части/событие" --файлы --события <<<"$program"

answers() {
    /usr/bin/perl -e 'alarm 90; exec @ARGV or die $!' "$@" <<<"$program" |
        jq -cesS 'if (map(.["процесс"])|unique|length)==1 then map(del(.["процесс"])) else error("Разные процессы") end'
}

native=$(answers "$app/fum" --поток-нативных-вызовов --события)
translated=$(answers "$build/событие")
split=$(answers "$build/части/событие")
if [[ $native != "$translated" || $native != "$split" ]]; then
    echo 'Рантайм и перевод дали разные ответы' >&2
    exit 1
fi

printf '%s\n' "$manifest" "$native" | jq -es '
    def error_code:
        if .["ошибка"]=="ошибка-api" and has("сбой")
        then .["сбой"] | .["домен"]+"/"+(.["код"]|tostring) else .["ошибка"] end;
    .[0] as $plan | .[1] as $actualRows |
    ($plan["ответы"] | map(.id))==($actualRows | map(.id)) and
    all(range(0; $actualRows|length);
        . as $i | $plan["ответы"][$i] as $savedRow | $actualRows[$i] as $observedRow |
        ($savedRow["ошибка"] == ($observedRow | error_code)) and
        (if $savedRow["ответ"] then
            ($observedRow["результат"] | type == "string") and
            ($observedRow["результат"] | utf8bytelength) == $savedRow["ответ"]["байтов"] and
            ($savedRow["ответ"]["результат"] == null or $savedRow["ответ"]["результат"] == $observedRow["результат"])
        else $observedRow["результат"]==null end))
' >/dev/null

hashes=$(jq -r '.["ответы"][] | select(.["ответ"]["хэш"] != null) | [.id, .["ответ"]["хэш"]] | @tsv' <<<"$manifest")
while IFS=$'\t' read -r id saved; do
    [[ -n $id ]] || continue
    actual=$(jq -ej --arg id "$id" '.[] | select(.id==$id) | .["результат"]' <<<"$native" | shasum -a 256)
    if [[ ${actual%% *} != "$saved" ]]; then
        printf 'Разошёлся хэш ответа %s\n' "$id" >&2
        exit 1
    fi
done <<<"$hashes"

jq -e '{"событие":.["событие"],"редакция":.["редакция"],"ответов":(.["ответы"]|length)}' <<<"$manifest"
