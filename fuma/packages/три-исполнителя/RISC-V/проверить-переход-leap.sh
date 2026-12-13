#!/bin/bash
set -euo pipefail

[[ ( $# == 1 || ( $# == 2 && $2 == /* ) ) && $1 == /* && ! -e $1 && ! -L $1 ]] || exit 2
own=$(cd "$(dirname "$0")" && pwd -P)
mkdir "$1"
output=$(cd "$1" && pwd -P)
buffer="$own/../../текстовый-буфер"
keyboard="$buffer/../раскладка-клавиатуры"
bash "$own/связать-переход-leap.sh" > "$output/граф-диска.json"
jq 'del(."определения"[-3:])' "$output/граф-диска.json" > "$output/граф.json"

jq -n --slurpfile commands "$keyboard/команды-leap.json" --slurpfile layout "$keyboard/латиница.json" '
    def fixture($text; $start; $end; $action; $search; $last; $left; $right; $result):
        {"вход": {"память": {"текст": $text, "номер": 0, "начало": $start, "конец": $end},
                  "поиск": $search, "последний": $last,
                  "назначение": {"номер": 1, "действие": $action}},
         "ожидание": {"память": {"текст": $text, "номер": 1, "начало": $left, "конец": $right},
                       "исход": $result}};
    def active($direction; $anchor; $end; $template; $match):
        {"направление": $direction, "начало": $anchor, "конец": $end,
         "шаблон": $template, "совпадение": $match};
    [
        fixture("x👩‍💻ёё"; 0; 1; {"операция": "вставить", "текст": "ё"};
            active(1; 0; 1; ""; null); null; 2; 3; "совпадение"),
        fixture("xﬃǽy"; 4; 4; {"операция": "вставить", "текст": "a"};
            active(-1; 4; 4; ""; null); null; 2; 3; "совпадение"),
        fixture("x👩‍💻ёё"; 2; 3; {"операция": "повторить-leap"};
            null; {"направление": 1, "шаблон": "ё"}; 3; 4; "совпадение"),
        fixture("x👩‍💻ёё"; 2; 3; {"операция": "отменить-leap"};
            active(1; 0; 1; "ё"; 2); null; 0; 1; "поиск-отменён"),
        {
            "вход": {"цепочка": true, "память": {"текст": "xǽﬃy", "номер": 0, "начало": 0, "конец": 0},
                      "поиск": null, "последний": null, "команды": $commands[0], "раскладка": $layout[0],
                      "события": [
                          {"номер": 1, "клавиша": 231, "фаза": "вниз", "модификаторы": 8},
                          {"номер": 2, "клавиша": 4, "фаза": "вниз", "модификаторы": 8},
                          {"номер": 3, "клавиша": 231, "фаза": "вверх", "модификаторы": 0}
                      ]},
            "ожидание": {
                "начало": {"память": {"текст": "xǽﬃy", "номер": 1, "начало": 0, "конец": 0},
                            "исход": "поиск-начат"},
                "ввод": {"память": {"текст": "xǽﬃy", "номер": 2, "начало": 1, "конец": 2},
                           "исход": "совпадение"},
                "конец": {"память": {"текст": "xǽﬃy", "номер": 3, "начало": 1, "конец": 2},
                           "исход": "поиск-закончен"},
                "поиск": null, "последний": {"направление": 1, "шаблон": "a"}
            }
        }
    ]
' > "$output/эталоны.json"
jq -e 'if .[-1]."ожидание"."ввод"."память"."конец" == 2
    then .[-1]."ожидание"."ввод"."память"."конец" = 1
    else error("Проверьте контрольное выделение LEAP") end' \
    "$output/эталоны.json" > "$output/контроль.json"

FUMA_RV64_OUTPUT="$output" bash "$own/проверить-выбор-кадра-ucd.sh" --граф-редактора \
    "$output/граф.json" "$output/эталоны.json" "$output/контроль.json"

guest="$output/повтор-ввода.elf"
FUMA_RV64_OUTPUT="$output/сборка" bash "$own/проверить-выбор-кадра-ucd.sh" --собрать-повтор-leap "$guest"
shasum -a 256 "$guest" > "$output/выпуск.sha256"

# Снимок и отчёты составляются отдельно от ожидаемых значений графа.
perl -e '
    my $reports = join "", map { pack("Q<C8", 0, @$_, (0) x 5) }
        ([128, 0, 0], [128, 0, 4], [128, 0, 0], [0, 0, 0]);
    my $journal = "FUMAINP2" . pack("Q<", length($reports) / 16) . $reports;
    my $text = pack("H*", "78c7bdefac8379");
    my $seed = pack("Q<3C", 0, 1, 0, length($text)) . $text;
    $seed .= "\0" x (512 - length($seed));
    substr($seed, 468, 1) = chr(1);
    print $journal, "\0" x (512 - length($journal)), $seed, "\0" x 3072;
' > "$output/ввод.raw"
cp "$output/ввод.raw" "$output/иная-клавиша.raw"
printf '\035' | dd of="$output/иная-клавиша.raw" bs=1 seek=42 conv=notrunc 2>/dev/null
cp "$output/ввод.raw" "$output/неверная-версия.raw"
printf 0 | dd of="$output/неверная-версия.raw" bs=1 seek=7 conv=notrunc 2>/dev/null

cp "$output/ввод.raw" "$output/середина-скаляра.raw"
printf '\003' | dd of="$output/середина-скаляра.raw" bs=1 seek=980 conv=notrunc 2>/dev/null

perl -0777 -pe '
    die "ожидался диск из восьми секторов" unless length($_) == 4096;
    my $snapshot = substr($_, 512, 512);
    substr($snapshot, 468, 1) = chr(2);
    substr($_, 1024, 512) = $snapshot;
' "$output/ввод.raw" > "$output/ожидаемый-диск.raw"

cp "$output/ожидаемый-диск.raw" "$output/подменённый-снимок.raw"
printf '\003' | dd of="$output/подменённый-снимок.raw" bs=1 seek=1492 conv=notrunc 2>/dev/null

FUMA_RV64_OUTPUT="$output/диск" bash "$own/проверить-выбор-кадра-ucd.sh" --журнал-leap \
    "$guest" "$output/ожидаемый-диск.raw" "$output/ввод.raw" \
    "$output/неверная-версия.raw" "$output/середина-скаляра.raw" \
    "$output/подменённый-снимок.raw"

# Другой допустимый запрос не совпадает. Процесс записывает снимок
# исходного листа и сохраняет исходную позицию каретки.
perl -0777 -pe 'substr($_, 1024, 512) = substr($_, 512, 512)' \
    "$output/иная-клавиша.raw" > "$output/иная-клавиша-ожидаемый-диск.raw"
FUMA_RV64_OUTPUT="$output/иная-клавиша-диск" bash "$own/проверить-выбор-кадра-ucd.sh" --журнал-leap \
    "$guest" "$output/иная-клавиша-ожидаемый-диск.raw" "$output/иная-клавиша.raw" "$output/неверная-версия.raw"

# Вторая история меняет запрос и удаляет лишнюю клавишу перед совпадением.
perl -0777 -pe '
    my $reports = join "", map { pack("Q<C8", 0, @$_, (0) x 5) }
        ([128, 0, 0], [128, 0, 29], [128, 0, 0], [128, 0, 42],
         [128, 0, 0], [128, 0, 4], [128, 0, 0], [0, 0, 0]);
    my $journal = "FUMAINP2" . pack("Q<", length($reports) / 16) . $reports;
    substr($_, 0, 512) = $journal . "\0" x (512 - length($journal));
' "$output/ввод.raw" > "$output/длинный-ввод.raw"
perl -0777 -pe 'substr($_, 0, 512) = ""' "$output/ожидаемый-диск.raw" > "$output/секторы-результата.raw"
{
    dd if="$output/длинный-ввод.raw" bs=512 count=1 2>/dev/null
    cat "$output/секторы-результата.raw"
} > "$output/длинный-ожидаемый-диск.raw"
FUMA_RV64_OUTPUT="$output/длинный-диск" bash "$own/проверить-выбор-кадра-ucd.sh" --журнал-leap \
    "$guest" "$output/длинный-ожидаемый-диск.raw" \
    "$output/длинный-ввод.raw" "$output/неверная-версия.raw"

# Промежуточная строка длиннее поля снимка. Удаление возвращает её к 254 байтам.
for erase in 0 1; do
    perl -e '
        my $events = pack("Q<2", 2, 0x1f642);
        $events .= pack("Q<C8", 0, 0, 0, 4, (0) x 5) . ("\0" x 16);
        $events .= (pack("Q<C8", 0, 0, 0, 42, (0) x 5) . ("\0" x 16)) x 2 if $ARGV[0];
        my $header = "FUMAINP2" . pack("Q<", length($events) / 16) . $events;
        my $seed = pack("Q<3C", 0, 1, 1, 254) . ("a" x 254);
        $seed .= "\0" x (512 - length($seed));
        substr($seed, 468, 3) = pack("C3", 255, 0, 1);
        print $header, "\0" x (512 - length($header)), $seed, "\0" x 3072;
    ' "$erase" > "$output/граница-$erase.raw"
done
perl -0777 -pe 'substr($_, 1024, 512) = substr($_, 512, 512)' \
    "$output/граница-1.raw" > "$output/граница-эталон.raw"
FUMA_RV64_OUTPUT="$output/граница-диск" bash "$own/проверить-выбор-кадра-ucd.sh" --журнал-leap \
    "$guest" "$output/граница-эталон.raw" "$output/граница-1.raw" "$output/подменённый-снимок.raw"

# Длинный результат и повтор с длинным основанием на отдельном диске.
for n in 2560 254 1023; do
    BASE_BYTES=$n perl -0777 -pe '
        my $n = $ENV{BASE_BYTES};
        if ($n > 254) {
            my $seed = pack("Q<5", 0, 1, 1, $n, $n) . ("\0" x 472);
            substr($seed, 470, 1) = chr(3);
            substr($_, 512, 512) = $seed;
            substr($_, 4096 - $n, $n) = "a" x $n;
        }
    ' "$output/граница-0.raw" > "$output/основа-$n.raw"
    if [[ $n == 2560 ]]; then continue; fi
    BASE_BYTES=$n perl -0777 -pe '
        my $n = $ENV{BASE_BYTES};
        my $text = ("a" x $n) . pack("C5", 240, 159, 153, 130, 97);
        my $snap = pack("Q<5", 0, 1, 1, length($text), length($text)) . ("\0" x 472);
        substr($snap, 470, 1) = chr(3);
        substr($_, 1024, 512) = $snap;
        substr($_, 1536, length($text)) = $text;
    ' "$output/основа-$n.raw" > "$output/итог-$n.raw"
    perl -0777 -pe 'substr($_, 1536, 1) = "b"' "$output/итог-$n.raw" > "$output/подмена-$n.raw"
    FUMA_RV64_OUTPUT="$output/длинный-$n" bash "$own/проверить-выбор-кадра-ucd.sh" --журнал-leap \
        "$guest" "$output/итог-$n.raw" "$output/основа-$n.raw" "$output/подмена-$n.raw" "$output/основа-2560.raw"
done

# Продолжение берёт байты из заново открытого результата.
saved=("$output/длинный-1023"/rv64-ucd-catalog.*/повтор-сохранённого.raw)
[[ ${#saved[@]} == 1 && -f ${saved[0]} ]]
shasum -a 256 "${saved[0]}" > "$output/основание.sha256"
perl -0777 -pe '
    my $journal = "FUMAINP2" . pack("Q<3", 1, 2, 0x451);
    my $seed = substr($_, 1024, 512);
    my $size = unpack("Q<", substr($seed, 24, 8));
    die unless $size == 1028;
    my $body = substr($_, 1536, $size);
    $_ = $journal . ("\0" x (512 - length($journal))) . $seed . ("\0" x (3072 - $size)) . $body;
' "${saved[0]}" > "$output/правка.raw"
perl -0777 -pe '
    my $snap = pack("Q<7", 0, 1, 1, 1030, 1030, 1028, 1028) . "\xd1\x91" . ("\0" x 454);
    substr($snap, 470, 1) = chr(4);
    substr($_, 1024, 512) = $snap;
' "$output/правка.raw" > "$output/правка-итог.raw"
perl -0777 -pe 'substr($_, 1064, 1) = chr(5)' "$output/правка-итог.raw" > "$output/ложная-ссылка.raw"
FUMA_RV64_OUTPUT="$output/правка-диск" bash "$own/проверить-выбор-кадра-ucd.sh" --журнал-leap \
    "$guest" "$output/правка-итог.raw" "$output/правка.raw" "$output/ложная-ссылка.raw"
shasum -c "$output/основание.sha256"

# Следующий запуск получает основание из проверенной записи диапазонов.
patch=("$output/правка-диск"/rv64-ucd-catalog.*/повтор-сохранённого.raw)
[[ ${#patch[@]} == 1 && -f ${patch[0]} ]]
perl -0777 -pe '
    my $prior = substr($_, -1028);
    my $snap = substr($_, 1024, 512);
    my ($size, $caret, $left, $right) = unpack("Q<4", substr($snap, 24));
    die unless ord(substr($snap, 470, 1)) == 4 && $left <= $right && $right <= length($prior);
    my $added = $size - $left - (length($prior) - $right);
    die unless $added >= 0 && $added <= 412;
    my $body = substr($prior, 0, $left) . substr($snap, 56, $added) . substr($prior, $right);
    die unless $body eq ("a" x 1023) . "\xf0\x9f\x99\x82a\xd1\x91";
    my $seed = substr($snap, 0, 40) . ("\0" x 472);
    substr($seed, 470, 1) = chr(3);
    my $journal = "FUMAINP2" . pack("Q<5", 2, 3, 511, 2, 0x732b);
    $_ = $journal . ("\0" x (512 - length($journal))) . $seed . ("\0" x (3072 - $size)) . $body;
' "${patch[0]}" > "$output/середина.raw"
perl -0777 -pe '
    my $snap = pack("Q<7", 0, 1, 1, 1033, 514, 511, 511) . "\xe7\x8c\xab" . ("\0" x 453);
    substr($snap, 470, 1) = chr(4);
    substr($_, 1024, 512) = $snap;
' "$output/середина.raw" > "$output/середина-итог.raw"
perl -0777 -pe 'substr($_, 1072, 1) = chr(0)' "$output/середина-итог.raw" > "$output/ложный-хвост.raw"
FUMA_RV64_OUTPUT="$output/середина-диск" bash "$own/проверить-выбор-кадра-ucd.sh" --журнал-leap \
    "$guest" "$output/середина-итог.raw" "$output/середина.raw" "$output/ложный-хвост.raw"

# Гость получает ссылки и исходные байты, затем сам восстанавливает текст.
middle=("$output/середина-диск"/rv64-ucd-catalog.*/повтор-сохранённого.raw)
[[ ${#middle[@]} == 1 && -f ${middle[0]} ]]
perl -0777 -pe '
    my $journal = "FUMAINP2" . pack("Q<3", 1, 2, 0x21);
    my $seed = substr($_, 1024, 512);
    substr($seed, 472, 8) = substr($_, 512 + 24, 8);
    substr($_, 0, 1536) = $journal . ("\0" x (512 - length($journal))) . $seed . ("\0" x 512);
' "${middle[0]}" > "$output/ссылки.raw"
perl -0777 -pe '
    my $snap = pack("Q<7", 0, 1, 1, 1034, 515, 511, 511) . "\xe7\x8c\xab!" . ("\0" x 452);
    substr($snap, 470, 1) = chr(4);
    substr($_, 1024, 512) = $snap;
' "$output/ссылки.raw" > "$output/ссылки-итог.raw"
for offset in 24 32 40 48 472; do
    OFFSET=$offset perl -0777 -pe 'substr($_, 512 + $ENV{OFFSET}, 8) = "\xff" x 8' \
        "$output/ссылки.raw" > "$output/порча-$offset.raw"
done
FUMA_RV64_OUTPUT="$output/ссылки-диск" bash "$own/проверить-выбор-кадра-ucd.sh" --журнал-leap \
    "$guest" "$output/ссылки-итог.raw" "$output/ссылки.raw" "$output"/порча-*.raw

# В копию проверенной истории дописывается только очередной пакет.
perl -0777 -pe '
    die unless substr($_, 1536, 1024) eq ("\0" x 1024);
    substr($_, 1536, 32) = "FUMAINP2" . pack("Q<3", 1, 2, 0x21);
' "${middle[0]}" > "$output/цепь.raw"
from_host=("$output/ссылки-диск"/rv64-ucd-catalog.*/повтор-сохранённого.raw)
[[ ${#from_host[@]} == 1 && $(wc -c < "${from_host[0]}") -eq 4096 ]]
cp "$output/цепь.raw" "$output/цепь-итог.raw"
dd if="${from_host[0]}" of="$output/цепь-итог.raw" bs=512 skip=2 seek=4 count=1 conv=notrunc 2>/dev/null
for offset in 1080 1536 2104; do
    OFFSET=$offset perl -0777 -pe 'substr($_, $ENV{OFFSET}, 1) = "?"' \
        "$output/цепь-итог.raw" > "$output/обрыв-$offset.raw"
done
FUMA_RV64_OUTPUT="$output/цепь-диск" bash "$own/проверить-выбор-кадра-ucd.sh" --журнал-leap \
    "$guest" "$output/цепь-итог.raw" "$output/цепь.raw" "$output"/обрыв-*.raw

# Десять следующих переходов пересекают границу кольца VirtIO из восьми мест.
chain=("$output/цепь-диск"/rv64-ucd-catalog.*/повтор-сохранённого.raw)
[[ ${#chain[@]} == 1 && -f ${chain[0]} ]]
perl -0777 -pe '
    my $tail = "\xe7\x8c\xab!";
    for my $i (1..10) {
        $tail .= chr(64 + $i);
        my $journal = "FUMAINP2" . pack("Q<3", 1, 2, 64 + $i);
        my $snap = pack("Q<7", 0, 1, 1, 1034 + $i, 515 + $i, 511, 511) . $tail;
        $snap .= "\0" x (512 - length($snap));
        substr($snap, 470, 1) = chr(4);
        $_ .= $journal . ("\0" x 480) . $snap;
    }
    $_ .= "\0" x 2048;
' "${chain[0]}" > "$output/серия-итог.raw"
# Каждый новый гость читает фактический диск предшественника.
control="$output/контроль.elf"
FUMA_RV64_OUTPUT="$output/сборка-c" bash "$own/проверить-выбор-кадра-ucd.sh" --собрать-повтор-leap "$control" --контроль-c
if cmp -s "$guest" "$control"; then exit 1; fi
mixed="$output/смена.raw"
cp "${chain[0]}" "$mixed"
dd if=/dev/zero bs=512 count=24 >> "$mixed" 2>/dev/null
for ((i=0; i<10; i++)); do
    sector=$((8 + 2*i))
    dd if="$output/серия-итог.raw" of="$mixed" bs=512 skip="$sector" seek="$sector" count=1 conv=notrunc 2>/dev/null
    writer="$control"
    if (( i % 2 )); then writer="$guest"; fi
    bash "$own/повторить-ввод.sh" "$writer" "$mixed" > "$output/смена.stdout"
    printf 'FUMA:OK\n' | cmp - "$output/смена.stdout"
    dd if="$output/серия-итог.raw" bs=512 count=$((sector+2)) 2>/dev/null > "$output/ожидание.raw"
    dd if=/dev/zero bs=512 count=$((30-sector)) 2>/dev/null >> "$output/ожидание.raw"
    cmp "$output/ожидание.raw" "$mixed"
done
cmp "$output/серия-итог.raw" "$mixed"
perl -0777 -pe 'substr($_, 27 * 512, 512) = "\0" x 512' "$output/серия-итог.raw" > "$output/серия.raw"
perl -0777 -pe 'substr($_, 16 * 512, 1024) = "\0" x 1024' "$output/серия.raw" > "$output/пропуск.raw"
perl -0777 -pe 'substr($_, 23 * 512 + 56, 1) = "?"' "$output/серия.raw" > "$output/порча-серии.raw"
perl -0777 -pe 'substr($_, 25 * 512, 512) = "\0" x 512' "$output/серия.raw" > "$output/две-правки.raw"
FUMA_RV64_OUTPUT="$output/серия-диск" bash "$own/проверить-выбор-кадра-ucd.sh" --журнал-leap \
    "$guest" "$output/серия-итог.raw" "$output/серия.raw" "$output/пропуск.raw" "$output/порча-серии.raw" "$output/две-правки.raw"

# Тот же порядок правок, что в короткой полосе штатного стенда Apple VM.
perl -e '
    my $reports = ("\0" x 16) . pack("Q<L<2", 1, 200, 30) . join("", map { pack("Q<2", 2, $_) } (0x41, 0x030a, 0x42));
    $reports .= pack("Q<2", 3, 0) . pack("Q<2", 3, 3) . pack("Q<L<2", 4, 0, 3) . pack("Q<2", 3, 1);
    my $journal = "FUMAINP2" . pack("Q<", length($reports) / 16) . $reports;
    print $journal, "\0" x (512 - length($journal)), pack("Q<3", 0, 1, 0), "\0" x 3560;
' > "$output/смешанный-ввод.raw"
perl -0777 -pe '
    substr($_, 1024, 512) = pack("Q<3Ca", 0, 1, 1, 1, "B") . ("\0" x 486);
    substr($_, 1492, 2) = pack("C2", 2, 1);
' "$output/смешанный-ввод.raw" > "$output/смешанный-ожидаемый-диск.raw"

cp "$output/смешанный-ввод.raw" "$output/суррогат.raw"
printf '\000\330' | dd of="$output/суррогат.raw" bs=1 seek=56 conv=notrunc 2>/dev/null
cp "$output/смешанный-ввод.raw" "$output/разорванный-utf8.raw"
printf '\002' | dd of="$output/разорванный-utf8.raw" bs=1 seek=120 conv=notrunc 2>/dev/null
cp "$output/смешанный-ввод.raw" "$output/вне-холста.raw"
printf '\200\002' | dd of="$output/вне-холста.raw" bs=1 seek=40 conv=notrunc 2>/dev/null
FUMA_RV64_OUTPUT="$output/смешанный-диск" bash "$own/проверить-выбор-кадра-ucd.sh" --журнал-leap \
    "$guest" "$output/смешанный-ожидаемый-диск.raw" \
    "$output/смешанный-ввод.raw" "$output/суррогат.raw" "$output/разорванный-utf8.raw" "$output/вне-холста.raw"

perl -e '
    my @hid = ([0, 44, 0], [8, 44, 0], [8, 44, 13],
               [8, 13, 0], [0, 13, 0], [0, 0, 0]);
    my $reports = join "", map { pack("Q<C8", 0, $_->[0], 0, @{$_}[1,2], (0) x 4) } @hid;
    my $journal = "FUMAINP2" . pack("Q<", scalar @hid) . $reports;
    my $seed = pack("Q<3Ca", 0, 1, 0, 1, "x");
    print $journal, "\0" x (512 - length($journal)), $seed, "\0" x (3584 - length($seed));
' > "$output/аккорд-ввод.raw"
perl -0777 -pe '
    substr($_, 1024, 512) = pack("Q<3Ca2", 0, 1, 1, 2, "x\n") . ("\0" x 485);
    substr($_, 1492, 1) = chr(3);
' "$output/аккорд-ввод.raw" > "$output/аккорд-ожидаемый-диск.raw"
cp "$output/аккорд-ввод.raw" "$output/дубликат-клавиши.raw"
printf '\054' | dd of="$output/дубликат-клавиши.raw" bs=1 seek=59 conv=notrunc 2>/dev/null
FUMA_RV64_OUTPUT="$output/аккорд-диск" bash "$own/проверить-выбор-кадра-ucd.sh" --журнал-leap \
    "$guest" "$output/аккорд-ожидаемый-диск.raw" \
    "$output/аккорд-ввод.raw" "$output/дубликат-клавиши.raw"

perl -e '
    my $reports = pack("Q<C8", 0, 0, 0, 41, (0) x 5) . ("\0" x 16)
        . pack("Q<L<2", 1, 200, 145)
        . pack("Q<C8", 0, 0, 0, 40, (0) x 5) . ("\0" x 16);
    my $journal = "FUMAINP2" . pack("Q<", length($reports) / 16) . $reports;
    my $seed = pack("Q<3", 1, 3, 1) . join("", map { pack("Ca", 1, $_) . ("\0" x 59) } qw(A B C));
    print $journal, "\0" x (512 - length($journal)), $seed, "\0" x (3584 - length($seed));
' > "$output/листы-ввод.raw"
perl -0777 -pe '
    my $snapshot = substr($_, 512, 512);
    substr($snapshot, 85, 3) = pack("Ca2", 2, "B\n");
    substr($snapshot, 468, 2) = pack("C2", 3, 3);
    substr($_, 1024, 512) = $snapshot;
' "$output/листы-ввод.raw" > "$output/листы-ожидаемый-диск.raw"
cp "$output/листы-ввод.raw" "$output/несуществующий-лист.raw"
printf '\003' | dd of="$output/несуществующий-лист.raw" bs=1 seek=512 conv=notrunc 2>/dev/null
FUMA_RV64_OUTPUT="$output/листы-диск" bash "$own/проверить-выбор-кадра-ucd.sh" --журнал-leap \
    "$guest" "$output/листы-ожидаемый-диск.raw" \
    "$output/листы-ввод.raw" "$output/несуществующий-лист.raw"

saved=("$output/листы-диск"/rv64-ucd-catalog.*/повтор-1.raw)
[[ ${#saved[@]} == 1 && -f ${saved[0]} ]]
perl -0777 -pe '
    my $journal = "FUMAINP2" . pack("Q<3", 1, 2, 0x451);
    my $seed = substr($_, 1024, 512);
    $_ = $journal . ("\0" x (512 - length($journal))) . $seed . ("\0" x 3072);
' "${saved[0]}" > "$output/продолжение-ввод.raw"
perl -0777 -pe '
    my $snapshot = substr($_, 512, 512);
    substr($snapshot, 85, 5) = pack("Ca4", 4, "B\n\xd1\x91");
    substr($snapshot, 468, 1) = chr(5);
    substr($_, 1024, 512) = $snapshot;
' "$output/продолжение-ввод.raw" > "$output/продолжение-ожидаемый-диск.raw"
FUMA_RV64_OUTPUT="$output/продолжение-диск" bash "$own/проверить-выбор-кадра-ucd.sh" --журнал-leap \
    "$guest" "$output/продолжение-ожидаемый-диск.raw" \
    "$output/продолжение-ввод.raw" "$output/несуществующий-лист.raw"

perl -e '
    my $reports = pack("Q<2", 3, 1);
    my $journal = "FUMAINP2" . pack("Q<", length($reports) / 16) . $reports;
    my $seed = pack("Q<3Ca4", 0, 1, 1, 4, "A\xcc\x8aC");
    print $journal, "\0" x (512 - length($journal)), $seed, "\0" x (3584 - length($seed));
' > "$output/внутри-графемы-ввод.raw"
perl -0777 -pe '
    my $snapshot = substr($_, 512, 512);
    substr($snapshot, 468, 1) = chr(2);
    substr($_, 1024, 512) = $snapshot;
' "$output/внутри-графемы-ввод.raw" > "$output/внутри-графемы-ожидаемый-диск.raw"
FUMA_RV64_OUTPUT="$output/внутри-графемы-диск" bash "$own/проверить-выбор-кадра-ucd.sh" --журнал-leap \
    "$guest" "$output/внутри-графемы-ожидаемый-диск.raw" \
    "$output/внутри-графемы-ввод.raw" "$output/разорванный-utf8.raw"

saved=("$output/внутри-графемы-диск"/rv64-ucd-catalog.*/повтор-1.raw)
[[ ${#saved[@]} == 1 && -f ${saved[0]} ]]
perl -0777 -pe '
    my $reports = pack("Q<4", 2, 0x42, 3, 2) . pack("Q<L<2", 4, 2, 4);
    my $journal = "FUMAINP2" . pack("Q<", length($reports) / 16) . $reports;
    my $seed = substr($_, 1024, 512);
    $_ = $journal . ("\0" x (512 - length($journal))) . $seed . ("\0" x 3072);
' "${saved[0]}" > "$output/скалярная-правка-ввод.raw"
perl -0777 -pe '
    my $snapshot = substr($_, 512, 512);
    substr($snapshot, 24, 5) = pack("Ca4", 3, "ABC\0");
    substr($snapshot, 468, 1) = chr(3);
    substr($_, 1024, 512) = $snapshot;
' "$output/скалярная-правка-ввод.raw" > "$output/скалярная-правка-ожидаемый-диск.raw"
FUMA_RV64_OUTPUT="$output/скалярная-правка-диск" bash "$own/проверить-выбор-кадра-ucd.sh" --журнал-leap \
    "$guest" "$output/скалярная-правка-ожидаемый-диск.raw" \
    "$output/скалярная-правка-ввод.raw" "$output/разорванный-utf8.raw"

perl -e '
    my $reports = join "", map { pack("Q<C8", 0, 0, 0, $_, (0) x 5) . ("\0" x 16) }
        (80, 80, 79, 42);
    my $journal = "FUMAINP2" . pack("Q<", length($reports) / 16) . $reports;
    my $seed = pack("Q<3Ca4", 0, 1, 1, 4, "A\xcc\x8aC");
    print $journal, "\0" x (512 - length($journal)), $seed, "\0" x (3584 - length($seed));
' > "$output/hid-скаляры-ввод.raw"
perl -0777 -pe '
    my $snapshot = substr($_, 512, 512);
    substr($snapshot, 24, 5) = pack("Ca4", 2, "AC\0\0");
    substr($snapshot, 468, 1) = chr(2);
    substr($_, 1024, 512) = $snapshot;
' "$output/hid-скаляры-ввод.raw" > "$output/hid-скаляры-ожидаемый-диск.raw"
FUMA_RV64_OUTPUT="$output/hid-скаляры-диск" bash "$own/проверить-выбор-кадра-ucd.sh" --журнал-leap \
    "$guest" "$output/hid-скаляры-ожидаемый-диск.raw" \
    "$output/hid-скаляры-ввод.raw" "$output/разорванный-utf8.raw"

perl -e '
    my $reports = join "", map { pack("Q<C8", 0, 0, 0, $_, (0) x 5) . ("\0" x 16) } (44, 13);
    $reports .= pack("Q<4", 2, 0x20, 2, 0x6a);
    my $journal = "FUMAINP2" . pack("Q<", length($reports) / 16) . $reports;
    my $seed = pack("Q<3Ca", 0, 1, 1, 1, "x");
    print $journal, "\0" x (512 - length($journal)), $seed, "\0" x (3584 - length($seed));
' > "$output/hid-и-текст-ввод.raw"
perl -0777 -pe '
    my $snapshot = substr($_, 512, 512);
    substr($snapshot, 24, 4) = pack("Ca3", 3, "x j");
    substr($snapshot, 468, 1) = chr(4);
    substr($_, 1024, 512) = $snapshot;
' "$output/hid-и-текст-ввод.raw" > "$output/hid-и-текст-ожидаемый-диск.raw"
FUMA_RV64_OUTPUT="$output/hid-и-текст-диск" bash "$own/проверить-выбор-кадра-ucd.sh" --журнал-leap \
    "$guest" "$output/hid-и-текст-ожидаемый-диск.raw" \
    "$output/hid-и-текст-ввод.raw" "$output/разорванный-utf8.raw"

perl -0777 -pe 'substr($_, 0, 512) = "FUMAINP2" . pack("Q<", 1) . ("\0" x 496)' \
    "$output/hid-и-текст-ввод.raw" > "$output/нулевой-отчёт-ввод.raw"
perl -0777 -pe 'substr($_, 1024, 512) = substr($_, 512, 512)' \
    "$output/нулевой-отчёт-ввод.raw" > "$output/нулевой-отчёт-ожидаемый-диск.raw"
FUMA_RV64_OUTPUT="$output/нулевой-отчёт-диск" bash "$own/проверить-выбор-кадра-ucd.sh" --журнал-leap \
    "$guest" "$output/нулевой-отчёт-ожидаемый-диск.raw" "$output/нулевой-отчёт-ввод.raw" "$output/неверная-версия.raw"

if [[ $# == 2 ]]; then
    prepared=$2
    (cd "$prepared" && shasum -c SHA256SUMS)
    for scenario in смешанный аккорд листы продолжение внутри-графемы скалярная-правка hid-скаляры hid-и-текст нулевой-отчёт; do
        original="$output/$scenario-ввод.raw"
        unix="$output/$scenario-unix.raw"
        apple="$output/$scenario-apple-vm.raw"
        "$prepared/unix-replay" < "$original" > "$unix"
        cmp "$output/$scenario-ожидаемый-диск.raw" "$unix"
        cp "$original" "$apple"
        /usr/bin/perl -e 'alarm 20; exec @ARGV or die $!' "$prepared/vz" --проверить-arm64 \
            "$prepared/guest.Image" "$apple" --запись-и-графика |
            cmp - <(printf 'FUMA:VZ:PSCI:OFF\n')
        cmp "$unix" "$apple"
        shasum -a 256 "$original" "$unix" "$apple"
    done
    for disk in "$output/суррогат.raw" "$output/разорванный-utf8.raw" "$output/вне-холста.raw" "$output/дубликат-клавиши.raw"; do
        status=0
        "$prepared/unix-replay" < "$disk" > "$output/отказ-unix.raw" || status=$?
        [[ $status == 1 && ! -s "$output/отказ-unix.raw" ]]
    done
fi

shasum -c "$output/выпуск.sha256"
