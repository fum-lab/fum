#!/bin/bash
set -euo pipefail
umask 077
vz=${1:?Запускатель Apple VM}
image=${2:?Образ двух графов}
graph=${3:?Граф приёмки}
policy=${4:?Граф итога}
work=$(mktemp -d "${5:?Каталог проверки}/pair.XXXXXXXX")
echo "$work"
source "$(dirname "$0")/исполнить-решение-сеанса.sh.inc"
for spec in '1,2 1 0 11' '1,2 0 0 10' '3,3 2 1 21' '3,3 2 0 20' '1,1 0 0 00'; do
    read -r input expected same result <<< "$spec"
    disk="$work/$result.raw"
    block "$graph" "[$input]" > "$disk"
    truncate -s 2048 "$disk"
    block "$policy" "[0,0,$expected,$same]" >> "$disk"
    truncate -s 4096 "$disk"
    cp "$disk" "$work/reference"
    printf '\002\0\0\0\0\0\0\0%s' "$result" | dd of="$work/reference" bs=1 seek=1024 conv=notrunc 2>/dev/null
    run "$disk" paired
    cmp "$disk" "$work/reference"
    single "$graph" "[$input]" "${result:0:1}"
    code=$(dd if="$work/single" bs=1 skip=1032 count=1 2>/dev/null)
    single "$policy" "[0,$code,$expected,$same]" "${result:1:1}"
done
if [[ -n ${6:-} ]]; then
    # Один и тот же образ принимает длину программы с диска при каждом старте.
    for series in grant budget; do
        while read -r input && read -r answer <&3; do
            single "$6" "$input" "$answer" grant
        done < "$5/$series.inputs" 3< "$5/$series.answers"
    done
    awk '$1=="real" {n++; total+=$2} END {if(n!=13)exit 1; printf "grant %d %.2f s\n",n,total}' "$work/grant.time"
fi
for mode in paired separate; do
    awk -v mode="$mode" '$1=="real" {n++; total+=$2} END {if(n!=(mode=="paired"?5:10))exit 1; printf "%s %d %.2f s\n",mode,n,total}' "$work/$mode.time"
done
if [[ -n ${7:-} ]]; then
    for sample in перенести-корень-сеанса выбрать-образ-сеанса согласовать-публикацию-сеанса выбрать-интерпретатор-сеанса; do
        plutil -extract шаги.0.аргументы.граф json -o "$work/$sample" "$7/$sample.fuma"
        while read -r input answer; do
            result=$(guest_answer "$work/$sample" "$input" session)
            [[ $result == "$answer" ]] || exit 1
        done < "$7/$sample.tsv"
    done
    awk '$1=="real" {n++; total+=$2} END {if(n!=42)exit 1; printf "session %d %.2f s\n",n,total}' "$work/session.time"
fi
# Даже правильные байты ответа не отменяют ошибку запуска.
(
    work=$(mktemp -d "$work/failure.XXXXXXXX")
    vz="$work/reject"
    cat > "$vz" <<'BAD'
#!/bin/bash
cp "$(dirname "$3")/control" "$3" || exit 1
printf 'FUMA:VZ:PSCI:OFF\n'
exit 9
BAD
    chmod +x "$vz"
    if single "$graph" '[1,2]' 1; then exit 1; fi
    cmp "$work/log" <(printf 'FUMA:VZ:PSCI:OFF\n')
    cmp "$work/single" "$work/control"
)
# Комплект с интерпретатором должен выбирать его без настройки.
(
    unset FUMA_SESSION_EVALUATOR
    images=$(dirname "$image")
    if [[ $image == "$images/пара-графов.Image" ]]; then
        [[ $(session_image) == "$image" ]]
    fi
    images=$(mktemp -d "$work/images.XXXXXXXX")
    selected=$(session_image)
    [[ -z $selected ]]
    touch "$images/пара-графов.Image"
    if session_image; then exit 1; fi
    ln -s "$images/missing" "$images/broken"
    mv "$images/broken" "$images/пара-графов.Image"
    if session_image; then exit 1; fi
    FUMA_SESSION_EVALUATOR="$work/нет.Image"
    if session_image; then exit 1; fi
)
# Ответ считывается без эталона. Повреждение заголовка или хвоста недопустимо.
(
    work=$(mktemp -d "$5/frame.XXXXXXXX")
    run() {
        printf '\003\0\0\0\0\0\0\0[2]' | dd of="$1" bs=1 seek=1024 conv=notrunc 2>/dev/null || return 1
        if [[ $offset != ok ]]; then
            printf '\001' | dd of="$1" bs=1 seek="$offset" conv=notrunc 2>/dev/null || return 1
        fi
    }
    offset=ok
    result=$(guest_answer "$graph" '[1,2]' session)
    [[ $result == '[2]' ]] || exit 1
    for offset in 0 1024 1025 1031 1035 4095 4096; do
        if guest_answer "$graph" '[1,2]' session >/dev/null; then exit 1; fi
    done
)
if [[ -n ${7:-} ]]; then
    for name in согласовать-публикацию-сеанса подтвердить-образ-сеанса; do
        plutil -extract шаги.0.аргументы.граф json -o "$work/$name" "$7/$name.fuma"
    done
    first="$work/согласовать-публикацию-сеанса"
    second="$work/подтвердить-образ-сеанса"
    while read -r facts ticket expected; do
        result=$(guest_answer "$first" "$facts" linked "$second" "$ticket")
        [[ $result == "$expected" ]] || exit 1
        # На вход нового процесса передаём только сохранённую страницу и привязку к образу.
        cp "$work/single" "$work/saved"
        pin=$(session_pin "$work/saved" "$image")
        bash -euo pipefail -c 'source "$1"; work=$2; vz=$3; image=$4; replay_session "$work/saved" "$5"' _ \
            "$(dirname "$0")/исполнить-решение-сеанса.sh.inc" "$work" "$vz" "$image" "$pin"
        for offset in 8 1032 2056; do
            cp "$work/saved" "$work/bad"
            printf '\377' | dd of="$work/bad" bs=1 seek="$offset" conv=notrunc 2>/dev/null
            if replay_session "$work/bad" "$pin"; then exit 1; fi
        done
        ( image="$work/bad"; if replay_session "$work/saved" "$pin"; then exit 1; fi )
        id=$(guest_answer "$first" "$facts" split)
        choice=$(guest_answer "$second" "${ticket:0:3}$id${ticket:4}" split)
        [[ $id$choice == "$result" ]] || exit 1
    done < "$7/подтвердить-образ-сеанса.tsv"
    [[ $(grep -c "^real " "$work/replay.time") == 10 ]] || exit 1
    awk '$1=="real" {n++;t+=$2} END {if(n!=10)exit 1;print "linked",n,t}' "$work/linked.time"
    awk '$1=="real" {n++;t+=$2} END {if(n!=20)exit 1;print "split",n,t}' "$work/split.time"
fi
if [[ -n ${7:-} ]]; then
    history="$work/history"
    mkdir "$history"
    archived=$(archive_evaluator "$history" "$image")
    [[ $archived == "$history/${pin#* }.Image" ]] || exit 1
    [[ $(archive_evaluator "$history" "$image") == "$archived" ]] || exit 1
    ( image="$work/bad"; replay_session "$work/saved" "$pin" "$history" )
    mv "$archived" "$history/original"
    if replay_session "$work/saved" "$pin" "$history"; then exit 1; fi
    cp "$work/bad" "$archived"
    if replay_session "$work/saved" "$pin" "$history"; then exit 1; fi
    if archive_evaluator "$history" "$image"; then exit 1; fi
    cmp "$archived" "$work/bad"
    [[ $(grep -c '^real ' "$work/replay.time") == 11 ]] || exit 1
fi
if [[ -n ${7:-} ]]; then
    mkdir "$work/pages"
    seal_session "$work/saved" "$image" "$work/pages" "$work/history.page"
    ( unset image; replay_page "$work/history.page" "$work/pages" )
    for offset in 8 1032 2056 3072 3080 3144 4095; do
        cp "$work/history.page" "$work/bad"
        printf '\377' | dd of="$work/bad" bs=1 seek="$offset" conv=notrunc 2>/dev/null
        if replay_page "$work/bad" "$work/pages"; then exit 1; fi
    done
    if seal_session "$work/history.page" "$image" "$work/pages" "$work/overlap"; then exit 1; fi
    [[ $(grep -c '^real ' "$work/replay.time") == 12 ]] || exit 1
fi
if [[ -n ${7:-} && -f $5/выбор-сеанса.Image ]]; then
    image="$5/выбор-сеанса.Image"
    sector_block "$work/выбрать-интерпретатор-сеанса" "$work/block"
    pin=$(shasum -a 256 < "$work/block")
    dd if=/dev/zero of="$work/session" bs=512 count=64 2>/dev/null
    printf FUMTEST1 | dd of="$work/session" conv=notrunc 2>/dev/null
    dd if="$work/block" of="$work/session" bs=512 seek=59 conv=notrunc 2>/dev/null
    mkdir "$work/requests"
    for item in input expected query; do printf keep > "$work/requests/$item"; done
    while read -r input answer; do
        [[ ${#input} == 7 ]] || continue
        result=$(sector_answer "$work/session" "$input" "$work/requests" "${pin%% *}")
        [[ $result == "$answer" ]] || exit 1
    done < "$7/выбрать-интерпретатор-сеанса.tsv"
    for item in input expected query; do cmp "$work/requests/$item" <(printf keep); done
    [[ -z $(find "$work/requests" -mindepth 1 -type d -print) ]] || exit 1
    (
        run() {
            printf "\001\0\0\0\0\0\0\0%s" 1 | dd of="$1" bs=512 seek=61 conv=notrunc 2>/dev/null || return 1
            printf x | dd of="$1" bs=1 seek=1 conv=notrunc 2>/dev/null
        }
        if sector_answer "$work/session" "[1,1,0]" "$work/requests" "${pin%% *}"; then exit 1; fi
        failed=("$work"/requests/request.????????)
        [[ ${#failed[@]} == 1 && -s ${failed[0]}/query && -s ${failed[0]}/expected ]] || exit 1
        dd if="${failed[0]}/query" bs=512 skip=61 count=1 2>/dev/null | cmp - <(dd if="${failed[0]}/expected" bs=512 skip=61 count=1 2>/dev/null)
        if cmp -s "${failed[0]}/query" "${failed[0]}/expected"; then exit 1; fi
    )
    [[ $(grep -c '^real ' "$work/select.time") == 9 ]]
    # Тот же JSON с дополнительным пробелом проходит проверку нового хеша на хосте.
    cp "$work/выбрать-интерпретатор-сеанса" "$work/different"
    printf " " >> "$work/different"
    [[ $(image="$2" guest_answer "$work/different" "[1,1,0]" compatible) == 1 ]] || exit 1
    sector_block "$work/different" "$work/changed"
    dd if="$work/changed" of="$work/session" bs=512 seek=59 conv=notrunc 2>/dev/null
    changed=$(shasum -a 256 < "$work/changed")
    [[ $changed != "$pin" ]] || exit 1
    result=$(sector_answer "$work/session" "[1,1,0]" "$work/requests" "${changed%% *}")
    [[ $result == 0 ]] || exit 1
fi
