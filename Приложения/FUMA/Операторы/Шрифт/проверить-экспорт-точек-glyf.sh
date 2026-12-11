#!/bin/bash
set -euo pipefail

[[ $# == 1 && $1 == /* && -x $1 ]] || exit 2
source_dir=$(cd "$(dirname "$0")" && pwd -P)
scratch=$(mktemp -d)
trap 'rm -f -- "$scratch/входы.json" "$scratch/наблюдения.json"; rmdir -- "$scratch"' EXIT

jq -nc '
    def pt($x;$y;$on): {"икс":$x,"игрек":$y,"наКривой":$on};
    [[pt(300;-20;true),pt(280;200;false),pt(-10;220;true)],
     [], [pt(-32768;32767;true),pt(-1;0;true)],
     [pt(32768;0;true)], [pt(-32768;0;true),pt(32767;0;true)], [pt(0;0;1)]]
    | map(tojson)
' > "$scratch/входы.json"

"$1" FUMA "$source_dir/экспорт-точек-glyf.json" "$scratch/входы.json" 1 > "$scratch/наблюдения.json"
jq -ec '
    .["результаты"] | select(length == 6 and
        (.[3:] | map(.["ошибка"])) == ["диапазон-JSON","диапазон-JSON","тип-JSON"])
    | .[:3] | map(.["наблюдение"]["результат"]["значение"] | fromjson)
' "$scratch/наблюдения.json" | /usr/bin/perl -MJSON::PP -ne '
    my $cases=decode_json($_);
    my @expected=(
        [pack("Cnn",1,300,-20),pack("Cnn",0,-20,220),pack("Cnn",1,-290,20)],
        [],
        [pack("Cnn",1,-32768,32767),pack("Cnn",1,32767,-32767)]);
    for my $i (0..$#expected) {
        my ($origin,@records)=@{$cases->[$i]};
        die "invalid sentinel or record count" unless @$origin==0 && @records==@{$expected[$i]};
        for my $j (0..$#records) {
            my $record=$records[$j];
            die "invalid byte record" unless @$record==5 &&
                !grep { $_<0 || $_>255 || int($_)!=$_ } @$record;
            die "bytes differ" unless pack("C5",@$record) eq $expected[$i][$j];
        }
    }
'
printf 'glyf: пять записей точек совпали с эталоном, пустой контур и три отказа проверены\n'
