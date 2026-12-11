#!/bin/bash
set -euo pipefail

[[ $# == 1 && $1 == /* && -x $1 ]] || exit 2
source_dir=$(cd "$(dirname "$0")" && pwd -P)
scratch=$(mktemp -d)
trap 'rm -f -- "$scratch/входы.json" "$scratch/наблюдения.json"; rmdir -- "$scratch"' EXIT

jq -nc '
    def fixture:
        {"точки":[{"икс":300,"игрек":-20},{"икс":280,"игрек":200},{"икс":-10,"игрек":220}],
         "длиныКонтуров":[1,2],"границы":{"иксMin":-10,"игрекMin":-20,"иксMax":300,"игрекMax":220}};
    [fixture, {"точки":[],"длиныКонтуров":[],"границы":{}},
     (fixture | .["длиныКонтуров"]=[1,1]), (fixture | .["длиныКонтуров"]=[0,3]),
     (fixture | .["границы"]["иксMin"]=-11), (fixture | .["границы"]["игрекMax"]=219)]
    | map(tojson)
' > "$scratch/входы.json"

"$1" FUMA "$source_dir/экспорт-заголовка-glyf.json" "$scratch/входы.json" 1 > "$scratch/наблюдения.json"
jq -ec '
    .["результаты"] | select(length == 6 and
        (.[2:] | all(.["ошибка"]=="диапазон-JSON")))
    | .[:2] | map(.["наблюдение"]["результат"]["значение"] | fromjson)
    | map(.["заголовок"] + (.["концы"]|flatten) + .["длинаИнструкций"])
' "$scratch/наблюдения.json" | /usr/bin/perl -MJSON::PP -ne '
    my ($header,$empty)=@{decode_json($_)};
    die "invalid bytes" if grep { $_<0 || $_>255 || int($_)!=$_ } @$header;
    die "invalid header" unless pack("C*",@$header) eq pack("n8",2,-10,-20,300,220,0,2,0);
    die "empty glyph has bytes" if @$empty;
'
printf 'glyf: 16 байт заголовка и концов контуров совпали, пустой глиф и четыре отказа проверены\n'
