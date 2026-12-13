#!/bin/bash
set -euo pipefail

[[ ( $# == 1 || ( $# == 2 && $2 == /* ) ) && $1 == /* && ! -e $1 && ! -L $1 ]] || exit 2
own=$(cd "$(dirname "$0")" && pwd -P)
mkdir "$1"
output=$(cd "$1" && pwd -P)
buffer="$own/../../текстовый-буфер"
keyboard="$buffer/../раскладка-клавиатуры"
jq -n --slurpfile leap "$buffer/поиск-leap.json" --slurpfile edit "$buffer/переход.json" \
    --slurpfile route "$buffer/маршрут-клавиши.json" --slurpfile assign "$keyboard/определение.json" \
    --slurpfile canvas "$own/../../../../Приложения/FUMA/Симуляторы/ARM64/выбор-холста.json" \
    --slurpfile chord "$buffer/аккорд-переноса-строки.json" \
    --slurpfile sheets "$buffer/листы-и-холст.json" '
    def definition: {
        "идентификатор": .["идентификатор"], "версия": .["версия"],
        "вход": "объект", "выход": "объект", "граф": .["шаги"][0]["аргументы"]["граф"]
    };
    def call($program; $input):
        ["вызвать", $program["идентификатор"], $program["идентификатор"], $program["версия"], $input];
    def field($name; $key): ["путь", ["переменная", $name], $key];
    def graph($bindings; $result):
        {"схема": "fuma.граф-JSON.2", "числа": "целые64-без-дробей",
         "переменные": $bindings, "результат": $result};
    def step: {"идентификатор": "проверка-перехода-leap", "версия": 1};
    def event($index; $prior):
        call(step; {
            "память": field($prior; "память"),
            "поиск": field($prior; "поиск"),
            "последний": field($prior; "последний"),
            "команды": field("вход"; "команды"),
            "раскладка": field("вход"; "раскладка"),
            "событие": ["путь", field("вход"; "события"), $index]
        });
    def transition: graph(
            [
                {"имя": "событие", "значение": ["путь-или-null", ["переменная", "вход"], "событие"]},
                {"имя": "физическое", "значение": ["не-null", ["переменная", "событие"]]},
                {"имя": "маршрут", "значение": ["если", ["переменная", "физическое"],
                    call($route[0]; ["переменная", "вход"]), ["null"]]},
                {"имя": "назначение", "значение": ["если", ["переменная", "физическое"],
                    call($assign[0]; {
                        "событие": field("маршрут"; "событие"),
                        "раскладка": field("вход"; "раскладка"),
                        "правило": ["null"]
                    }), field("вход"; "назначение")]},
                {"имя": "поиск", "значение": call($leap[0]; {
                    "память": field("вход"; "память"),
                    "поиск": field("вход"; "поиск"),
                    "последний": field("вход"; "последний"),
                    "назначение": ["переменная", "назначение"],
                    "команда": ["если", ["переменная", "физическое"], field("маршрут"; "команда"), ["null"]]
                })},
                {"имя": "переход", "значение": call($edit[0]; {
                    "память": field("вход"; "память"),
                    "назначение": field("поиск"; "назначение"),
                    "строкиКурсора": ["null"]
                })},
                {"имя": "память", "значение": field("переход"; "память")}
            ];
            {"память": ["переменная", "память"], "исход": field("поиск"; "исход"),
             "поиск": field("поиск"; "поиск"), "последний": field("поиск"; "последний")}
    );
    def summary($name): {"память": field($name; "память"), "исход": field($name; "исход")};
    def sequence: graph(
        [
            {"имя": "начало", "значение": event(0; "вход")},
            {"имя": "ввод", "значение": event(1; "начало")},
            {"имя": "конец", "значение": event(2; "ввод")}
        ];
        {"начало": summary("начало"), "ввод": summary("ввод"), "конец": summary("конец"),
         "поиск": field("конец"; "поиск"), "последний": field("конец"; "последний")}
    );
    {
        "схема": "fum.определение-оператора.2",
        "правила": [],
        "определения": (([$leap[0], $edit[0], $route[0], $assign[0]] | map(definition))
            + [step + {"вход": "объект", "выход": "объект", "граф": transition},
               ($canvas[0] | definition | .["граф"]["результат"] |= {"выбранный": .}), ($chord[0] | definition), ($sheets[0] | definition)]),
        "шаги": [{"оператор": "вычислить-JSON", "аргументы": {"граф": (
            sequence | .["результат"] as $sequence | .["переменные"] as $bindings |
            graph(
                [{"имя": "цепочка", "значение": ["путь-или-null", ["переменная", "вход"], "цепочка"]},
                 {"имя": "одиночный", "значение": ["если", ["не-null", ["переменная", "цепочка"]],
                     ["null"], call(step; ["переменная", "вход"])]}]
                + ($bindings | map(.["значение"] = ["если", ["не-null", ["переменная", "цепочка"]],
                    .["значение"], ["null"]]));
                ["если", ["не-null", ["переменная", "цепочка"]], $sequence, summary("одиночный")]
            )
        )}}]
    }
' > "$output/граф-диска.json"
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
    "$output/граф-диска.json" "$output/эталоны.json" "$output/ожидаемый-диск.raw" "$output/ввод.raw" \
    "$output/иная-клавиша.raw" "$output/неверная-версия.raw" "$output/середина-скаляра.raw" \
    "$output/подменённый-снимок.raw"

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
jq '.[-1]."ожидание"."конец"."память"."номер" = 5' \
    "$output/эталоны.json" > "$output/длинные-эталоны.json"
FUMA_RV64_OUTPUT="$output/длинный-диск" bash "$own/проверить-выбор-кадра-ucd.sh" --журнал-leap \
    "$output/граф-диска.json" "$output/длинные-эталоны.json" "$output/длинный-ожидаемый-диск.raw" \
    "$output/длинный-ввод.raw" "$output/неверная-версия.raw"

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
jq '.[-1]."ожидание"."конец" = {
    "память": {"текст": "B", "номер": 8, "начало": 1, "конец": 1}, "исход": "обычный-ввод"
} | .[-1]."ожидание"."последний" = null' "$output/эталоны.json" > "$output/смешанные-эталоны.json"

cp "$output/смешанный-ввод.raw" "$output/суррогат.raw"
printf '\000\330' | dd of="$output/суррогат.raw" bs=1 seek=56 conv=notrunc 2>/dev/null
cp "$output/смешанный-ввод.raw" "$output/разорванный-utf8.raw"
printf '\002' | dd of="$output/разорванный-utf8.raw" bs=1 seek=120 conv=notrunc 2>/dev/null
cp "$output/смешанный-ввод.raw" "$output/вне-холста.raw"
printf '\200\002' | dd of="$output/вне-холста.raw" bs=1 seek=40 conv=notrunc 2>/dev/null
FUMA_RV64_OUTPUT="$output/смешанный-диск" bash "$own/проверить-выбор-кадра-ucd.sh" --журнал-leap \
    "$output/граф-диска.json" "$output/смешанные-эталоны.json" "$output/смешанный-ожидаемый-диск.raw" \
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
jq '.[-1]."ожидание"."конец" = {
    "память": {"текст": "x\n", "номер": 3, "начало": 2, "конец": 2}, "исход": "обычный-ввод"
} | .[-1]."ожидание"."последний" = null' "$output/эталоны.json" > "$output/аккорд-эталоны.json"
cp "$output/аккорд-ввод.raw" "$output/дубликат-клавиши.raw"
printf '\054' | dd of="$output/дубликат-клавиши.raw" bs=1 seek=59 conv=notrunc 2>/dev/null
FUMA_RV64_OUTPUT="$output/аккорд-диск" bash "$own/проверить-выбор-кадра-ucd.sh" --журнал-leap \
    "$output/граф-диска.json" "$output/аккорд-эталоны.json" "$output/аккорд-ожидаемый-диск.raw" \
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
jq '.[-1]."ожидание"."конец" = {
    "память": {"текст": "B\n", "номер": 3, "начало": 2, "конец": 2}, "исход": "обычный-ввод"
} | .[-1]."ожидание"."последний" = null' "$output/эталоны.json" > "$output/листы-эталоны.json"
cp "$output/листы-ввод.raw" "$output/несуществующий-лист.raw"
printf '\003' | dd of="$output/несуществующий-лист.raw" bs=1 seek=512 conv=notrunc 2>/dev/null
FUMA_RV64_OUTPUT="$output/листы-диск" bash "$own/проверить-выбор-кадра-ucd.sh" --журнал-leap \
    "$output/граф-диска.json" "$output/листы-эталоны.json" "$output/листы-ожидаемый-диск.raw" \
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
jq '.[-1]."ожидание"."конец" = {
    "память": {"текст": "B\nё", "номер": 1, "начало": 3, "конец": 3}, "исход": "обычный-ввод"
} | .[-1]."ожидание"."последний" = null' "$output/эталоны.json" > "$output/продолжение-эталоны.json"
FUMA_RV64_OUTPUT="$output/продолжение-диск" bash "$own/проверить-выбор-кадра-ucd.sh" --журнал-leap \
    "$output/граф-диска.json" "$output/продолжение-эталоны.json" "$output/продолжение-ожидаемый-диск.raw" \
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
jq '.[-1]."ожидание"."конец" = {
    "память": {"текст": "ÅC", "номер": 1, "начало": 1, "конец": 1}, "исход": "обычный-ввод"
} | .[-1]."ожидание"."последний" = null' "$output/эталоны.json" > "$output/внутри-графемы-эталоны.json"
FUMA_RV64_OUTPUT="$output/внутри-графемы-диск" bash "$own/проверить-выбор-кадра-ucd.sh" --журнал-leap \
    "$output/граф-диска.json" "$output/внутри-графемы-эталоны.json" "$output/внутри-графемы-ожидаемый-диск.raw" \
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
jq '.[-1]."ожидание"."конец" = {
    "память": {"текст": "ABC", "номер": 3, "начало": 2, "конец": 2}, "исход": "обычный-ввод"
} | .[-1]."ожидание"."последний" = null' "$output/эталоны.json" > "$output/скалярная-правка-эталоны.json"
FUMA_RV64_OUTPUT="$output/скалярная-правка-диск" bash "$own/проверить-выбор-кадра-ucd.sh" --журнал-leap \
    "$output/граф-диска.json" "$output/скалярная-правка-эталоны.json" "$output/скалярная-правка-ожидаемый-диск.raw" \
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
jq '.[-1]."ожидание"."конец" = {
    "память": {"текст": "AC", "номер": 4, "начало": 1, "конец": 1}, "исход": "обычный-ввод"
} | .[-1]."ожидание"."последний" = null' "$output/эталоны.json" > "$output/hid-скаляры-эталоны.json"
FUMA_RV64_OUTPUT="$output/hid-скаляры-диск" bash "$own/проверить-выбор-кадра-ucd.sh" --журнал-leap \
    "$output/граф-диска.json" "$output/hid-скаляры-эталоны.json" "$output/hid-скаляры-ожидаемый-диск.raw" \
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
jq '.[-1]."ожидание"."конец" = {
    "память": {"текст": "x j", "номер": 4, "начало": 3, "конец": 3}, "исход": "обычный-ввод"
} | .[-1]."ожидание"."последний" = null' "$output/эталоны.json" > "$output/hid-и-текст-эталоны.json"
FUMA_RV64_OUTPUT="$output/hid-и-текст-диск" bash "$own/проверить-выбор-кадра-ucd.sh" --журнал-leap \
    "$output/граф-диска.json" "$output/hid-и-текст-эталоны.json" "$output/hid-и-текст-ожидаемый-диск.raw" \
    "$output/hid-и-текст-ввод.raw" "$output/разорванный-utf8.raw"

if [[ $# == 2 ]]; then
    prepared=$2
    (cd "$prepared" && shasum -c SHA256SUMS)
    for scenario in смешанный аккорд листы продолжение внутри-графемы скалярная-правка hid-скаляры hid-и-текст; do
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
