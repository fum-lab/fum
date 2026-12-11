#!/bin/bash
set -euo pipefail

fail() {
    printf 'Ошибка приёмки TrueType: %s\n' "$*" >&2
    exit 1
}

probe=${1:?Укажите абсолютный путь к пробнику}
out=${2:?Укажите новый абсолютный каталог результатов}
[[ $# == 2 && $probe = /* && -x $probe && $out = /* ]] || fail "Требуются исполняемый пробник и новый абсолютный каталог"
source_dir=$(cd -P "$(dirname "$0")" && pwd)
font="$source_dir/Ресурсы/Synthax-Regular.ttf"
[[ $(shasum -a 256 < "$font" | cut -d ' ' -f 1) == 11d5ad87547c00e771dcf3d666b14f36ebc383f7c21f95c9b9201b3536d01d4a ]] || fail "SHA-256 исходного шрифта отличается от эталона"
mkdir "$out" || fail "Каталог результата уже существует или недоступен"
mkdir "$out/входы" "$out/первый" "$out/второй" || fail "Создание каталогов прогона"

подмена() {
    local case_name=$1 offset=$2 octets=$3
    cp "$font" "$out/входы/$case_name.ttf" || fail "$case_name: копирование входа"
    printf '%b' "$octets" | dd of="$out/входы/$case_name.ttf" bs=1 seek="$offset" conv=notrunc 2>/dev/null || fail "$case_name: запись подмены"
}

запустить() {
    local scalar=$1 input_file=$2
    if [[ $scalar == - ]]; then
        "$probe" происхождение-sfnt < "$input_file"
    else
        "$probe" происхождение-глифа-sfnt "$scalar" < "$input_file"
    fi
}

успех() {
    local case_name=$1 scalar=$2 expected_hash=$3 run
    for run in первый второй; do
        запустить "$scalar" "$font" > "$out/$run/$case_name.json" 2> "$out/$run/$case_name.stderr" || fail "$case_name: успешный вход отклонён"
        [[ ! -s "$out/$run/$case_name.stderr" ]] || fail "$case_name: непустой stderr"
    done
    cmp "$out/первый/$case_name.json" "$out/второй/$case_name.json" || fail "$case_name: разные отчёты"
    [[ $(shasum -a 256 < "$out/первый/$case_name.json" | cut -d ' ' -f 1) == "$expected_hash" ]] || fail "$case_name: SHA-256 отчёта отличается от эталона"
    printf 'успех %s %s\n' "$case_name" "$expected_hash"
}

отказ() {
    local case_name=$1 scalar=$2 expected=$3 run status
    for run in первый второй; do
        status=0
        запустить "$scalar" "$out/входы/$case_name.ttf" > "$out/$run/$case_name.json" 2> "$out/$run/$case_name.stderr" || status=$?
        [[ $status == 1 && ! -s "$out/$run/$case_name.json" ]] || fail "$case_name: ожидается код 1 и пустой stdout"
        jq -es --argjson expected "$expected" '. == [$expected]' "$out/$run/$case_name.stderr" > /dev/null || fail "$case_name: отказ отличается от эталона"
    done
    cmp "$out/первый/$case_name.stderr" "$out/второй/$case_name.stderr" || fail "$case_name: разные отказы"
    printf 'отказ %s %s\n' "$case_name" "$expected"
}

успех каталог - 29c222b970923bbe533b79876be8bd94184099b3b130ca7fad6bf88e1f2b3522
успех простой A 8a83ce58ed72c3a0105fde6eef5bc9f146744527756d5d0e5a227ea6ae02a833
успех составной В 3066f0f325cd0be5885a2045739b92e06007bdf5543f414dd8fafa99abc97332

dd if="$font" of="$out/входы/усечение.ttf" bs=1 count=11 2>/dev/null || fail "усечение: подготовка входа"
подмена смещение-cmap 404 '\0000\0000\0000\0000'
подмена заголовок-cmap4 414 '\0000\0003'
подмена резерв-cmap4 496 '\0000\0001'
подмена флаг-глифа 1941 '\0201'
подмена компонент 31284 '\0377\0377'
подмена loca 53488 '\0377\0377'

отказ усечение - '{"код":"усечениеЗаголовка","байты":[6,12]}'
отказ смещение-cmap A '{"код":"повреждение","стадия":"смещение-cmap","байты":[[404,408]]}'
отказ заголовок-cmap4 A '{"код":"повреждение","стадия":"заголовок-cmap4","байты":[[408,416]]}'
отказ резерв-cmap4 A '{"код":"повреждение","стадия":"сегменты-cmap4","байты":[[496,498]]}'
отказ флаг-глифа A '{"код":"повреждение","стадия":"флаги-точек-глифа","байты":[[1941,1957]]}'
отказ компонент В '{"код":"повреждение","стадия":"переход-составного-глифа","байты":[[31282,31288]]}'
отказ loca A '{"код":"повреждение","стадия":"loca","байты":[[53488,53744]]}'
