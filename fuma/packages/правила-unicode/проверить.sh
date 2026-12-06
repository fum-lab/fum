#!/bin/bash
set -euo pipefail
export GIT_OPTIONAL_LOCKS=0 GIT_NO_LAZY_FETCH=1 GIT_NO_REPLACE_OBJECTS=1 GIT_ALLOW_PROTOCOL=

if [[ $# != 2 || $1 != /* || $2 != /* ]]; then
    echo 'Нужны абсолютные пути к UCD.zip и новому каталогу проверки' >&2
    exit 2
fi
zip=$1
output=$2
here=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
root=$(cd -- "$here/../../.." && pwd -P)
sources="$here/источники.json"

exact() {
    local file=$1 digest=$2 bytes=$3
    if [[ $(shasum -a 256 < "$file" | cut -d' ' -f1) != "$digest" || $(wc -c < "$file") -ne $bytes ]]; then
        printf 'контрольная-сумма: %s\n' "$file" >&2
        return 1
    fi
}
exact "$zip" "$(jq -er '."архив".sha256' "$sources")" "$(jq -er '."архив"."байты"' "$sources")"
mkdir -m 700 -- "$output"
pin=$(jq -er '."журнал".git' "$sources")
prefix=$(jq -er '."журнал"."каталог"' "$sources")
ucd=$(jq -er .ucd "$sources")
cldr=$(jq -er .cldr "$sources")
cldr_revision=$(jq -er '."журнал"."upstream-cldr"' "$sources")
git -C "$root" show "$pin:$prefix/manifest.json" > "$output/манифест-журнала.json"
[[ $(shasum -a 256 < "$output/манифест-журнала.json" | cut -d' ' -f1) == "$(jq -er '."журнал"."sha256-манифеста"' "$sources")" ]]
jq -e --arg ucd "$ucd" --arg cldr "$cldr" --arg rev "$cldr_revision" --slurpfile sources "$sources" '
    [ .[].id ] == ($sources[0]."журнал" | ."ресурсы-ucd" + ."ресурсы-cldr") and
    all(.[]; if .id <= 3 then .release == $ucd and .license == 3 else
      .release == $cldr and .license == 4 and
      (.source | startswith("https://raw.githubusercontent.com/unicode-org/cldr/" + $rev + "/")) end)
' "$output/манифест-журнала.json" >/dev/null

jq -er '.[] | [.file,.sha256,.bytes] | @tsv' "$output/манифест-журнала.json" |
    while IFS=$'\t' read -r file digest bytes; do
        # Храним только UnicodeData для независимого эталона и проверяемые лицензии.
        target="$output/ресурс"
        case "$file" in
            ucd/UnicodeData.txt|ucd/ReadMe.txt) target="$output/${file##*/}" ;;
            ucd/LICENSE.txt) target="$output/лицензия-UCD.txt" ;;
            cldr/LICENSE) target="$output/лицензия-CLDR.txt" ;;
        esac
        git -C "$root" show "$pin:$prefix/$file" > "$target"
        exact "$target" "$digest" "$bytes"
    done
[[ $(head -n 1 "$output/лицензия-UCD.txt") == 'UNICODE LICENSE V3' ]]
[[ $(head -n 1 "$output/лицензия-CLDR.txt") == 'UNICODE LICENSE V3' ]]
unzip -p "$zip" UnicodeData.txt | cmp - "$output/UnicodeData.txt"
unzip -p "$zip" ReadMe.txt | cmp - "$output/ReadMe.txt"

jq -er '."файлы"[] | [."файл",.sha256,."байты"] | @tsv' "$sources" |
    while IFS=$'\t' read -r file digest bytes; do
        target="$output/$file"
        mkdir -p -- "$(dirname -- "$target")"
        unzip -p "$zip" "$file" > "$target"
        exact "$target" "$digest" "$bytes"
    done
perl "$root/fuma/packages/разбор-ucd/эталон.pl" intervals "$output/UnicodeData.txt" > "$output/интервалы-ucd.jsonl"
node "$here/эталон.mjs" "$output" > "$output/ожидания.json"
cmp "$output/ожидания.json" "$here/ожидания.json"
printf 'Проверены 8 ресурсов начального журнала, 8 файлов UCD и воспроизводимость ожиданий UAX 29/15.\n'
