#!/bin/bash
set -euo pipefail

[[ $# == 1 && $1 == /* && -x $1 ]] || exit 2
source_dir=$(cd "$(dirname "$0")" && pwd -P)
scratch=$(mktemp -d)
trap 'rm -f -- "$scratch/входы.json" "$scratch/наблюдения.json" "$scratch/байты" "$scratch/эталон"; rmdir -- "$scratch"' EXIT

jq -nc '
    def metric($width;$bearing): {"ширинаПродвижения":$width,"левыйБоковойВынос":$bearing};
    [[metric(500;-20), metric(65535;32767), metric(0;-32768)],
     [metric(-1;0)], [metric(65536;0)], [metric(1;-32769)], [metric(1;32768)], []]
    | map(tojson)
' > "$scratch/входы.json"

"$1" FUMA "$source_dir/экспорт-hmtx.json" "$scratch/входы.json" 1 > "$scratch/наблюдения.json"
jq -e '.["результаты"] | length==6 and (.[1:] | all(.["ошибка"]=="диапазон-JSON"))' \
    "$scratch/наблюдения.json" >/dev/null
jq -ce '.["результаты"][0]["наблюдение"]["результат"]["значение"] | fromjson' "$scratch/наблюдения.json" |
    /usr/bin/perl -MJSON::PP -ne 'for my $row (@{decode_json($_)}) {
        die "invalid record" unless @$row==4 && !grep { $_<0 || $_>255 || int($_)!=$_ } @$row;
        print pack("C4",@$row);
    }' > "$scratch/байты"
/usr/bin/perl -e 'print pack("n6",500,-20,65535,32767,0,-32768)' > "$scratch/эталон"
cmp "$scratch/эталон" "$scratch/байты"
printf 'hmtx: 12 байт совпали с эталоном, пять недопустимых входов отклонены\n'
