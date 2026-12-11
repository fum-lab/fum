#!/bin/bash
set -euo pipefail

[[ $# -ge 1 && $1 == /* && -x $1 ]] || exit 2
probe=$1
other_output=
vz_receipts=
if [[ $# == 4 && $2 == --сверить-порядок && $3 == /* && $4 == /* && -d $3 && -d $4 ]]; then
    other_output=$3
    vz_receipts=$4
    prefix=rv64
    guest=RV64
elif [[ $# == 3 && ( $2 == --сверить-с-vz || $2 == --сверить-с-rv64 ) && $3 == /* && -d $3 ]]; then
    other_output=$3
    if [[ $2 == --сверить-с-vz ]]; then
        prefix=vz
        guest='Apple VM'
    else
        prefix=rv64
        guest=RV64
    fi
elif [[ $# != 1 ]]; then
    exit 2
fi
source_dir=$(cd "$(dirname "$0")" && pwd -P)
repo=$(cd "$source_dir/../../../.." && pwd -P)
profile=${FUMA_PAGE_PROFILE:-"$source_dir/рецепты-страницы.json"}
temp=$(mktemp -d)
trap 'rm -rf -- "$temp"' EXIT
: > "$temp/unix-observations"
: > "$temp/vz-observations"
sha256() { shasum -a 256 < "$1" | cut -d' ' -f1; }
trusted_sha=$(sha256 "$profile")
mkdir "$temp/cache" "$temp/empty-root" "$temp/changed-root"
jq -er '."рецепты"[] | [."адресРезультата", ."граф", ."страницаSHA256"] | @tsv' "$profile" > "$temp/inputs"

packing="$repo/Прототипы/память-структурирующих-операторов/Sources/FUMStructuringOperatorMemory/Определения/сектор-страницы.json"
check_sector() {
    local word=$1 bytes=$2
    printf '[%s,7]' "$word" | "$probe" исполнить --определение "$packing" --вход текст |
        jq -e --argjson bytes "$bytes" '."результат"."значение" | fromjson |
            length == 512 and .[0:8] == $bytes and all(.[8:][]; . == 39)' >/dev/null
}
check_sector -9223372036854775808 '[0,0,0,0,0,0,0,128]'
check_sector -1 '[255,255,255,255,255,255,255,255]'
check_sector 9223372036854775807 '[255,255,255,255,255,255,255,127]'

read_page() {
    "$probe" восстановить-страницу "$1" "$2" "$trusted_sha" "$temp/cache" "$address"
}

check_success() {
    local root=$1 count=$2 mode=${3:-}
    read_page "$root" "$profile" | jq -er --arg sha "$expected" --argjson count "$count" \
        --argjson address "$address" --arg mode "$mode" '
        select(."адресРезультата" == $address and ."страницаSHA256" == $sha and ."вычислений" == $count)
        | [."адресРезультата", $mode, ."вычислений"] | @tsv
    ' > "$temp/observation"
    if [[ -n $mode ]]; then cat "$temp/observation" >> "$temp/unix-observations"; fi
    [[ $(sha256 "$page") == "$expected" ]] || return 1
}

check_failure() {
    local previous
    previous=$(sha256 "$page")
    if read_page "$1" "$2" > "$temp/refusal" 2> "$temp/error"; then
        printf 'Ожидался отказ для адреса %s\n' "$address" >&2
        return 1
    fi
    [[ ! -s "$temp/refusal" && -s "$temp/error" && $(sha256 "$page") == "$previous" ]] || return 1
}

while IFS=$'\t' read -r address graph expected; do
    page="$temp/cache/$address.bin"
    check_success "$repo" 8
    check_success "$temp/empty-root" 0 hit
    mv "$page" "$temp/previous.bin"
    check_success "$repo" 8 absent
    cmp "$page" "$temp/previous.bin"
    printf '\0' | dd of="$page" bs=1 seek=160 conv=notrunc 2>/dev/null
    [[ $(wc -c < "$page") -eq 4096 && $(sha256 "$page") != "$expected" ]] || exit 1
    check_success "$repo" 8 corrupt
    printf '\0' | dd of="$page" bs=1 seek=160 conv=notrunc 2>/dev/null
    [[ $(wc -c < "$page") -eq 4096 && $(sha256 "$page") != "$expected" ]] || exit 1
    check_failure "$temp/empty-root" "$profile"
    mkdir -p "$temp/changed-root/$(dirname "$graph")"
    cp "$repo/$graph" "$temp/changed-root/$graph"
    printf '\n' >> "$temp/changed-root/$graph"
    check_failure "$temp/changed-root" "$profile"
    check_failure "$repo" "$temp/отсутствующий-профиль.json"
    cp "$profile" "$temp/changed-profile.json"
    printf '\n' >> "$temp/changed-profile.json"
    check_failure "$repo" "$temp/changed-profile.json"
    # Одинаковые байты не подтверждают исходный рецепт.
    jq -e --argjson address "$address" '
        ."рецепты" |= map(if ."адресРезультата" == $address
            then ."смещение" -= ."вход" | ."начало" += 1 else . end)
    ' "$profile" > "$temp/равные-байты.json"
    alternative_sha=$(sha256 "$temp/равные-байты.json")
    [[ $alternative_sha != "$trusted_sha" ]] || exit 1
    mkdir -p "$temp/alternative"
    "$probe" восстановить-страницу "$repo" "$temp/равные-байты.json" "$alternative_sha" "$temp/alternative" "$address" |
        jq -e --arg sha "$expected" '."страницаSHA256" == $sha and ."вычислений" == 8' >/dev/null
    cmp "$temp/previous.bin" "$temp/alternative/$address.bin" || exit 1
    check_failure "$repo" "$temp/равные-байты.json"
    cp "$temp/previous.bin" "$page"
    check_failure "$repo" "$temp/равные-байты.json"
    printf '%s: равнозначный рецепт отклонён при сверке происхождения\n' "$address"
    if [[ -n "$other_output" ]]; then
        # Сверяем подтверждённую копию Unix, сохранённую до проверки отказов.
        cmp "$temp/previous.bin" "$other_output/$prefix-page-$address.bin" || exit 1
        printf '%s: страница Unix побайтно совпала со страницей %s\n' "$address" "$guest"
    fi
    if [[ -n $vz_receipts ]]; then
        cmp "$temp/previous.bin" "$vz_receipts/vz-page-$address.bin"
        jq -er --argjson address "$address" '
            select(."адресРезультата" == $address)
            | ."случаи"[]
            | select(."режим" == "hit" or ."режим" == "absent" or ."режим" == "corrupt")
            | select(."кодВыхода" == 0)
            | [$address, ."режим", ."вычислений"] | @tsv
        ' "$vz_receipts/receipt-$address.json" >> "$temp/vz-observations"
    fi
    printf '%s: четыре чтения, четыре отказа, SHA-256 %s\n' "$address" "$expected"
done < "$temp/inputs"
if [[ -n $vz_receipts ]]; then
    cmp "$temp/unix-observations" "$other_output/наблюдения.tsv"
    cmp "$temp/unix-observations" "$temp/vz-observations"
    printf 'Unix, RV64 и Apple VM: совпал порядок наблюдений hit, absent, corrupt\n'
fi
