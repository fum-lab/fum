#!/bin/bash
set -euo pipefail

[[ $# == 2 || ( $# == 3 && $3 == --codex ) ]] || exit 64
[[ $1 == /*.app && $2 == /* && ! -e $2 && ! -L $2 ]] || exit 64
codesign --verify --deep --strict "$1"
navigation="$1/Contents/Resources/fuma/packages/источники-состояния/навигация.json"
[[ -f "$navigation" && ! -L "$navigation" ]]
jq -e '."идентификатор" == "навигация-состояния"' "$navigation" >/dev/null
editor="$1/Contents/MacOS/fum-text-window"
mkdir -m 700 "$2"
output=$(cd "$2" && pwd -P)
history="$output/история"
mkdir -m 700 "$history"
run_editor() {
    "$editor" "${2:---проверить-рисунок-агента-fumos-unix}" --история "$1"
}
move=1
expected='Draw a white rectangle'
if [[ ${3:-} == --codex ]]; then
    move=0
    expected='Narisuj belyj pryamougoljnik ot (100,100) do (600,400) na chyornom fone.'
    run_editor "$history" --проверить-рисунок-codex > "$output/первый.stdout"
    replay="$output/Replay.app"
    ditto "$1" "$replay"
    sentinel="$output/запрет-codex"
    cat > "$sentinel" <<'STUB'
#!/bin/bash
set -eu
printf 'запуск\n' >> "${0%/*}/лишний-вызов"
exit 65
STUB
    chmod +x "$sentinel"
    plutil -replace FUMACodexExecutable -string "$sentinel" "$replay/Contents/Info.plist"
    codesign --force --sign - "$replay"
    codesign --verify --deep --strict "$replay"
    editor="$replay/Contents/MacOS/fum-text-window"
else
    run_editor "$history" > "$output/первый.stdout"
fi
printf 'FUMA:UNIX:CANVAS:DRAW:OK\n' | cmp - "$output/первый.stdout"
record=холст-00000000000000000001.json
# Вложенный JSON удваивает экранирование кавычек. Граф меньше 64 КиБ, вход больше.
if [[ $# == 2 ]]; then
    wide="$output/большой"
    mkdir "$wide" "$wide/live"
    ditto "$1" "$wide/FUMA.app"
    context="$wide/FUMA.app/Contents/Resources/fuma/packages/переход-сцены/контекст-агента.json"
    jq -c '."шаги"[0]."аргументы"."граф"."результат".messages[2].content."контроль" = ("\u0022"*20000)' "$context" > "$wide/граф"
    mv "$wide/граф" "$context"
    codesign --force --sign - "$wide/FUMA.app"
    codesign --verify --deep --strict "$wide/FUMA.app"
    "$wide/FUMA.app/Contents/MacOS/fum-text-window" --проверить-рисунок-агента-fumos-unix --история "$wide/live" | cmp - "$output/первый.stdout"
    key=$(jq -er '."квитанцияМодели"."sha256Входа"|ltrimstr("sha256:")' "$wide/live/$record")
    file="ресурс-холста-$key"
    [[ $(wc -c < "$wide/live/$file") -gt 65536 ]]
    jq -e 'any(.messages[].content | fromjson?; ."контроль" == ("\u0022"*20000))' "$wide/live/$file" >/dev/null
    "$editor" --скопировать-историю-fumos-unix "$wide/live" "$wide/copy"
    cmp "$wide/live/$file" "$wide/copy/$file"
    run_editor "$wide/copy" | cmp - "$output/первый.stdout"
fi
hash=$(jq -er '."квитанцияМодели" | select(."профиль" == 5) | ."sha256Входа" | select(test("^sha256:[0-9a-f]{64}$")) | ltrimstr("sha256:")' "$history/$record")
resource="ресурс-холста-$hash"
printf '%s\n' "$hash" | cmp <(shasum -a 256 "$history/$resource" | cut -d' ' -f1) -
jq -e --argjson move "$move" --arg expected "$expected" --argjson request "$(jq -er '."пакет"."предложение"."запрос"' "$history/$record")" '
    .messages as $messages |
    ($messages | any(.role == "user" and .content == $expected)) and
    ($messages | map(select(.role == "system") | .content | fromjson?)
        | any(."схема" == "fum.контекст-агента-fumos.2" and ."редакцияЗапроса" == $request
            and ."редакцияХолста" == 0 and ."форматХолста" == "пусто"
            and ."навигация"."связи" == {"редактор":"r","холст":"c","история":"h"}
            and ."навигация"."ревизия" == $request
            and ."внимание" == {"запись":($request + $move),"кареткаUTF8":(($expected|utf8bytelength) - $move)} and ."внешниеКаналы" == "не-подключены"))
' "$history/$resource" >/dev/null
if [[ ${3:-} != --codex ]]; then
    jq -e '."квитанцияМодели"."путьЧтения" == ["редактор","холст"]' "$history/$record" >/dev/null
    jq -e 'any(.messages[] | select(.role=="system") | .content | fromjson?;
        ."путьЧтения" == ["редактор","холст"] and
        (."наблюдение" | fromjson | ."связи") == {"история":"h","сцена":"v"} and
        (."наблюдение" | fromjson | ."значение") == {"редакция":0,"формат":"пусто"})' "$history/$resource" >/dev/null
fi
shasum -a 256 "$history/$record" "$history/$resource" > "$output/до.sha256"
run_editor "$history" > "$output/повтор.stdout"
shasum -a 256 "$history/$record" "$history/$resource" | cmp - "$output/до.sha256"
cmp "$output/первый.stdout" "$output/повтор.stdout"

expect_refusal() {
    local variant=$1 rc=0
    run_editor "$output/$variant" > "$output/$variant.stdout" 2> "$output/$variant.stderr" || rc=$?
    [[ $rc == 2 && ! -s $output/$variant.stdout ]]
}
printf 'служебный\n' > "$history/локальный-файл"
copy="$output/копия"
"$editor" --скопировать-историю-fumos-unix "$history" "$copy"
[[ ! -e $copy/локальный-файл ]]
for source in "$history"/ввод-*.fum "$history"/граф-холста-*.json "$history/$record" "$history/$resource"; do
    cmp "$source" "$copy/${source##*/}"
done
scene=$(jq -er '."квитанцияМодели"."адресСцены" | select(test("^sha256:[0-9a-f]{64}$")) | ltrimstr("sha256:")' "$history/$record")
scene_file="ресурс-холста-$scene"
cmp "$history/$scene_file" "$copy/$scene_file"
jq -e --slurpfile rec "$history/$record" '
    ."ширина"==720 and ."высота"==480 and ."осьY"=="вниз" and
    ."запрос"==$rec[0]."пакет"."предложение"."запрос" and
    ."png"==$rec[0]."пакет"."предложение"."ресурс"."адрес" and
    (."команды"|startswith("FUMA1 "))' "$copy/$scene_file" >/dev/null
cp -R "$copy" "$output/подмена-сцены"
printf '\n' >> "$output/подмена-сцены/$scene_file"
expect_refusal подмена-сцены
run_editor "$copy" > "$output/повтор-копии.stdout"
cmp "$output/первый.stdout" "$output/повтор-копии.stdout"
rc=0
"$editor" --скопировать-историю-fumos-unix "$history" "$copy" > "$output/существующая.stdout" 2> "$output/существующая.stderr" || rc=$?
[[ $rc == 2 && ! -s $output/существующая.stdout ]]
cmp "$history/$resource" "$copy/$resource"

external="$output/внешний-рисунок"
"$editor" --скопировать-историю-fumos-unix "$history" "$external"
jq -er '."пакет"."байты"' "$external/$record" | base64 -D > "$output/рисунок.png"
address=$("$editor" --импортировать-ресурс-холста-fumos-unix "$output/рисунок.png" --история "$external")
[[ $address == "$(jq -er '."пакет"."предложение"."ресурс"."адрес"' "$external/$record")" ]]
jq 'del(."пакет"."байты")' "$external/$record" > "$output/внешняя-запись.json"
mv "$output/внешняя-запись.json" "$external/$record"
external_copy="$output/копия-внешнего-рисунка"
"$editor" --скопировать-историю-fumos-unix "$external" "$external_copy"
cmp "$output/рисунок.png" "$external_copy/ресурс-холста-${address#sha256:}"
run_editor "$external_copy" > "$output/повтор-внешнего-рисунка.stdout"
cmp "$output/первый.stdout" "$output/повтор-внешнего-рисунка.stdout"

cp -R "$history" "$output/отсутствие"
rm "$output/отсутствие/$resource"
expect_refusal отсутствие
rc=0
"$editor" --скопировать-историю-fumos-unix "$output/отсутствие" "$output/неполная-копия" \
    > "$output/неполная-копия.stdout" 2> "$output/неполная-копия.stderr" || rc=$?
[[ $rc == 2 && ! -e $output/неполная-копия && ! -s $output/неполная-копия.stdout ]]


graph=$(jq -er '."sha256Графа" | select(test("^[0-9a-f]{64}$"))' "$history/$record")
prepare_graph() {
    local variant=$1 filter=$2 new_graph
    cp -R "$history" "$output/$variant"
    jq "$filter" "$history/граф-холста-$graph.json" > "$output/$variant/замена-графа.json"
    new_graph=$(shasum -a 256 "$output/$variant/замена-графа.json" | cut -d' ' -f1)
    [[ $new_graph != "$graph" ]]
    mv "$output/$variant/замена-графа.json" "$output/$variant/граф-холста-$new_graph.json"
    rm "$output/$variant/граф-холста-$graph.json"
    jq --arg hash "$new_graph" '."sha256Графа" = $hash' "$history/$record" > "$output/$variant/$record"
}

prepare_graph прежний-граф '."версия" += 1'
run_editor "$output/прежний-граф" > "$output/прежний-граф.stdout"
cmp "$output/первый.stdout" "$output/прежний-граф.stdout"

prepare_graph отказ-правила '."шаги"[0]."аргументы"."граф"."результат" = {"отказ":"контроль"}'
expect_refusal отказ-правила

prepare_graph чужой-оператор '."шаги"[0] |= (."оператор" = "обрезать" | ."аргументы" = {})'
expect_refusal чужой-оператор

cp -R "$history" "$output/подмена-графа"
printf '\n' >> "$output/подмена-графа/граф-холста-$graph.json"
expect_refusal подмена-графа

check_graph() {
    local hash
    hash=$(jq -er --arg key "$1" '."квитанцияМодели"[$key] | select(test("^[0-9a-f]{64}$"))' "$history/$record")
    printf '%s\n' "$hash" | cmp <(shasum -a 256 "$history/граф-холста-$hash.json" | cut -d' ' -f1) -
    cp -R "$history" "$output/$2"
    printf '\n' >> "$output/$2/граф-холста-$hash.json"
    expect_refusal "$2"
}
check_graph sha256ГрафаКонтекста подмена-графа-контекста
check_graph sha256Навигации подмена-навигации
context_graph=$(jq -er '."квитанцияМодели"."sha256ГрафаКонтекста"' "$history/$record")

cp -R "$history" "$output/подмена-байтов"
printf '\n' >> "$output/подмена-байтов/$resource"
expect_refusal подмена-байтов

cp -R "$history" "$output/чужой-запрос"
jq -c '.messages |= map(if .role == "user" then .content = "altered" else . end)' \
    "$history/$resource" > "$output/чужой-запрос/изменённый-вход"
changed=$(shasum -a 256 "$output/чужой-запрос/изменённый-вход" | cut -d' ' -f1)
mv "$output/чужой-запрос/изменённый-вход" "$output/чужой-запрос/ресурс-холста-$changed"
jq --arg hash "sha256:$changed" '."квитанцияМодели"."sha256Входа" = $hash' \
    "$history/$record" > "$output/чужой-запрос/$record"
expect_refusal чужой-запрос

cp -R "$history" "$output/чужая-ревизия"
jq -cj '.messages[1].content |= (fromjson | ."редакцияЗапроса" += 1 | tojson)' \
    "$history/$resource" > "$output/чужая-ревизия/изменённый-вход"
changed=$(shasum -a 256 "$output/чужая-ревизия/изменённый-вход" | cut -d' ' -f1)
mv "$output/чужая-ревизия/изменённый-вход" "$output/чужая-ревизия/ресурс-холста-$changed"
jq --arg hash "sha256:$changed" '."квитанцияМодели"."sha256Входа" = $hash' \
    "$history/$record" > "$output/чужая-ревизия/$record"
expect_refusal чужая-ревизия
cp -R "$history" "$output/чужая-инструкция"
jq -cj '.messages[0].content="changed"' "$history/$resource" > "$output/изменённый-вход"
changed=$(shasum -a 256 "$output/изменённый-вход" | cut -d' ' -f1)
mv "$output/изменённый-вход" "$output/чужая-инструкция/ресурс-холста-$changed"
jq --arg hash "sha256:$changed" '."квитанцияМодели"."sha256Входа" = $hash' \
    "$history/$record" > "$output/чужая-инструкция/$record"
expect_refusal чужая-инструкция
cp -R "$history" "$output/чужой-путь"
jq '."квитанцияМодели"."путьЧтения"=["нет-связи"]' "$history/$record" > "$output/чужой-путь/$record"
expect_refusal чужой-путь
cp -R "$history" "$output/чужое-внимание"
jq '."квитанцияМодели"."записьВнимания" -= 1' "$history/$record" > "$output/чужое-внимание/$record"
expect_refusal чужое-внимание
mkdir "$output/без-ресурсов"
isolated="$output/без-ресурсов/fum-text-window"
cp -c "$editor" "$isolated" || cp "$editor" "$isolated"
"$isolated" --скопировать-историю-fumos-unix "$copy" "$output/автономная-копия"
diff -qr "$copy" "$output/автономная-копия"
for invalid in подмена-сцены чужой-путь чужое-внимание чужая-инструкция чужая-ревизия чужой-запрос подмена-графа-контекста подмена-навигации; do
    rc=0
    "$isolated" --скопировать-историю-fumos-unix "$output/$invalid" "$output/отказ-$invalid" \
        > "$output/копирование-$invalid.stdout" 2> "$output/копирование-$invalid.stderr" || rc=$?
    [[ $rc == 2 && ! -e $output/отказ-$invalid && ! -s $output/копирование-$invalid.stdout ]]
done

# Порядок задаёт только архивный граф. Оба системных сообщения остаются системными.
variant="$output/перестановка"
cp -R "$copy" "$variant"
jq '."шаги"[0]."аргументы"."граф"."результат".messages |= [.[0], .[2], .[1], .[3]]' \
    "$variant/граф-холста-$context_graph.json" > "$output/другой-граф"
other=$(shasum -a 256 "$output/другой-граф" | cut -d' ' -f1)
mv "$output/другой-граф" "$variant/граф-холста-$other.json"
jq --arg graph "$other" '."квитанцияМодели"."sha256ГрафаКонтекста"=$graph' "$copy/$record" > "$variant/$record"
rc=0
"$isolated" --скопировать-историю-fumos-unix "$variant" "$output/старый-порядок" \
    2> "$output/старый-порядок.stderr" || rc=$?
[[ $rc == 2 && ! -e $output/старый-порядок ]]
jq -cj '.messages |= [.[1], .[0], .[2]]' "$copy/$resource" > "$output/новый-вход"
changed=$(shasum -a 256 "$output/новый-вход" | cut -d' ' -f1)
mv "$output/новый-вход" "$variant/ресурс-холста-$changed"
jq --arg hash "sha256:$changed" '."квитанцияМодели"."sha256Входа"=$hash' "$variant/$record" > "$output/новая-запись"
mv "$output/новая-запись" "$variant/$record"
"$isolated" --скопировать-историю-fumos-unix "$variant" "$output/новый-порядок"
cmp "$variant/ресурс-холста-$changed" "$output/новый-порядок/ресурс-холста-$changed"

cp -R "$history" "$output/прежний-профиль"
rm "$output/прежний-профиль/$resource"
jq -cSj 'del(.messages[1])' "$history/$resource" > "$output/прежний-вход"
legacy=$(shasum -a 256 "$output/прежний-вход" | cut -d' ' -f1)
for profile in 2 1; do
    jq --arg hash "sha256:$legacy" --argjson profile "$profile" \
        '."квитанцияМодели" |= (."профиль" = $profile | ."sha256Входа" = $hash | del(."записьВнимания", ."sha256ГрафаКонтекста", ."sha256Навигации", ."путьЧтения", ."адресСцены"))' \
        "$history/$record" > "$output/прежний-профиль/$record"
    if [[ $profile == 2 ]]; then
        cp "$output/прежний-вход" "$output/прежний-профиль/ресурс-холста-$legacy"
    else
        rm "$output/прежний-профиль/ресурс-холста-$legacy"
    fi
    run_editor "$output/прежний-профиль" > "$output/прежний-профиль.stdout"
    cmp "$output/первый.stdout" "$output/прежний-профиль.stdout"
done
if [[ ${3:-} == --codex ]]; then
    rounds="$output/два-запроса"
    mkdir -m 700 "$rounds"
    "$1/Contents/MacOS/fum-text-window" --проверить-агента-fumos-unix --история "$rounds" > "$output/два-запроса.stdout"
    printf 'FUMA:UNIX:CANVAS:CODEX:OK\n' | cmp - "$output/два-запроса.stdout"
    jq -es 'length == 2 and
        all(.[]; ."квитанцияМодели"."профиль" == 5) and
        ([.[]."квитанцияМодели"."sha256Входа"] | unique | length) == 2' "$rounds"/холст-*.json >/dev/null
    for record in "$rounds"/холст-*.json; do
        digest=$(jq -er '."квитанцияМодели"."sha256Входа" | select(test("^sha256:[0-9a-f]{64}$")) | ltrimstr("sha256:")' "$record")
        printf '%s\n' "$digest" | cmp <(shasum -a 256 "$rounds/ресурс-холста-$digest" | cut -d' ' -f1) -
        request=$(jq -er '."пакет"."предложение"."запрос"' "$record")
        canvas=$(jq -er '."редакция" - 1' "$record")
        jq -e --argjson request "$request" --argjson canvas "$canvas" '
            .messages[1] | select(.role == "system") | .content | fromjson |
            ."редакцияЗапроса" == $request and ."редакцияХолста" == $canvas and
            ."форматХолста" == (if $canvas == 0 then "пусто" else "text/plain" end) and
            ."внимание"."запись" == $request and ."внешниеКаналы" == "не-подключены"
        ' "$rounds/ресурс-холста-$digest" >/dev/null
    done
    shasum -a 256 "$rounds"/холст-*.json "$rounds"/ресурс-холста-* > "$output/два-запроса.sha256"
    "$editor" --проверить-восстановление-агента-fumos-unix --история "$rounds" > "$output/повтор-двух.stdout"
    cmp "$output/два-запроса.stdout" "$output/повтор-двух.stdout"
    shasum -a 256 "$rounds"/холст-*.json "$rounds"/ресурс-холста-* | cmp - "$output/два-запроса.sha256"
fi
[[ ! -e $output/лишний-вызов ]]
printf 'FUMA:UNIX:CANVAS:MODEL-INPUT-ARCHIVE:OK\n'
