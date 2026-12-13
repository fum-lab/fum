#!/bin/bash
set -euo pipefail
[[ ( $# == 2 || ( $# == 3 && ( $3 == --codex || $3 == --выбор-codex || $3 == --цель-codex || $3 == --значение-codex ) ) ) && $1 == /*.app && $2 == /* && ! -e $2 && ! -L $2 ]] || exit 2
/usr/bin/codesign --verify --deep --strict "$1"
mkdir "$2"
probe=$(cd "$2" && pwd -P)
scene() {
    local address base=${2:-$probe}
    address=$(jq -er '."квитанцияМодели"."адресСцены"|strings|ltrimstr("sha256:")' "$base/live/холст-0000000000000000000$1.json")
    jq -ce '."команды"|ltrimstr("FUMA1 ")|fromjson' "$base/live/ресурс-холста-$address"
}
compare_input() {
    local history=$1 edge=$2 receipt hash goal=${3:-} x=${4:-0}
    receipt="$history/холст-00000000000000000001.json"
    hash=$(jq -er --arg edge "$edge" '."квитанцияМодели" |
        select(."предыдущийПуть"==["редактор"] and ."путьЧтения"==["редактор",$edge]) |
        ."sha256Входа"|ltrimstr("sha256:")' "$receipt")
    jq -ceS --argjson x "$x" --arg edge "$edge" --arg goal "$goal" '.messages | map(
        if .role=="system" and (.content | startswith("{")) then
          .content |= (fromjson | select(."путьЧтения"==["редактор",$edge]) |
            ."предыдущееЧтение"."наблюдение" |= (fromjson |
              select(."значение"."кареткаUTF8"==72 and ."значение"."байты"==72) |
              if $goal=="" then select(."связи"=={($edge):"c"}) | del(."связи")
              else select(."связи"=={"полотно":"c","хронология":"h"}) end) |
            if $x!=0 then
              ."наблюдение" |= (fromjson | select(."значение"."левыйКрай"==$x) | del(."значение"."левыйКрай"))
            elif $goal=="" then . else
              select((."наблюдение"|fromjson|."значение") ==
                (if $edge=="полотно" then {"редакция":0,"формат":"пусто"}
                 else {"последняяРедакцияХолста":0,"последняяРедакцияВвода":3} end)) |
              del(."наблюдение") end |
            del(."путьЧтения"))
        else . end) | select(any(.[]; .content | objects | has("предыдущееЧтение")))' "$history/ресурс-холста-$hash"
}
if [[ ${3:-} == --выбор-codex || ${3:-} == --цель-codex || ${3:-} == --значение-codex ]]; then
    edges=(север запад)
    if [[ $3 == --цель-codex ]]; then edges=(полотно хронология); fi
    if [[ $3 == --значение-codex ]]; then edges=(137 283); fi
    for variant in "${edges[@]}"; do
        edge=$variant
        x=0
        if [[ $3 == --значение-codex ]]; then edge=поле; x=$variant; fi
        goal=''
        case $edge in
            полотно) goal='Выбери путь к источнику формата изображения. Верни команду чтения даже если значение уже известно.' ;;
            хронология) goal='Выбери путь к источнику сведений о последовательности редакций. Верни команду чтения даже если значение уже известно.' ;;
        esac
        trial="$probe/$variant"
        mkdir "$trial" "$trial/live"
        ditto "$1" "$trial/FUMA.app"
        graph="$trial/FUMA.app/Contents/Resources/fuma/packages/переход-сцены/контекст-агента.json"
        jq -e --argjson x "$x" --arg edge "$edge" --arg goal "$goal" '."шаги"[0]."аргументы"."граф"."результат" |= (
            ."снимок"."узлы".r."связи" = {($edge):"c"} |
            .messages[2].content."чтение" as $read |
            select($read[0]=="если" and $read[2][0]=="если") |
            .messages[3].content = ["если",$read[2][1],.messages[3].content,
                ["если",$read[1],"Продолжи путь через единственную связь наблюдения. Ответь FUMAREAD и массивом двух имён через пробел.","Прочитай редактор. Ответь только FUMAREAD [\"редактор\"]."]] |
            .messages[1].content = ["если",$read[2][1],.messages[1].content,
                "Текущий шаг выполняет навигацию. Следуй полю чтение системного контекста. Единственный допустимый ответ на этом шаге — FUMAREAD и JSON-массив имён. Запрос рисунка будет исполнен после чтения."] |
            .messages[2].content."чтение"[3] =
                "Перед рисованием проверь формат по единственной связи редактора. Сначала верни только FUMAREAD [\"редактор\"]. Затем продолжи путь по имени связи из наблюдения через FUMAREAD. После второго чтения нарисуй запрошенный прямоугольник." |
            .messages[2].content."чтение"[2][3] =
                "Верни только FUMAREAD и JSON-массив из двух имён. Добавь к предыдущему пути единственное имя из поля связи текущего наблюдения. Используй ключ, а не адрес узла." |
            if $x!=0 then
                ."снимок"."узлы".c."значение"."левыйКрай" = $x |
                .messages[1].content[2] =
                    "Выведи только FUMA1 и через пробел JSON-массив контуров. Контур состоит из команд [0,x,y], затем линий [1,x,y] и замыкания [3]. Обязательная коррекция координат пользователя по данным поля. Нарисуй белый прямоугольник на чёрном фоне. Начни с левого верхнего угла, затем по часовой стрелке. Левую координату X обязательно замени, возьми из поля левыйКрай последнего наблюдения. Правая граница 600, верхняя 100, нижняя 400. Замкни командой [3]."
            elif $goal!="" then
                ."снимок"."узлы".r."связи" = {"полотно":"c","хронология":"h"} |
                .messages[3].content[3][2] = $goal |
                .messages[2].content."чтение"[3] = "Сначала верни только FUMAREAD [\"редактор\"]." |
                .messages[2].content."чтение"[2][3] =
                    "Выбери по цели одну из связей наблюдения. Добавь её имя к пути. Верни только FUMAREAD и JSON-массив двух имён через пробел."
            else . end)' "$graph" > "$trial/граф"
        if [[ $x != 0 ]]; then
            jq -ceS --argjson x "$x" '."шаги"[0]."аргументы"."граф"."результат"."снимок"."узлы".c."значение"."левыйКрай"
                |= (select(.==$x) | 0)' "$trial/граф" > "$trial/условия"
        elif [[ -n $goal ]]; then
            jq -ceS --arg goal "$goal" '."шаги"[0]."аргументы"."граф"."результат".messages[3].content[3][2]
                |= (select(.==$goal) | "цель")' "$trial/граф" > "$trial/условия"
        fi
        mv "$trial/граф" "$graph"
        codesign --force --sign - "$trial/FUMA.app"
        codesign --verify --deep --strict "$trial/FUMA.app"
        "$trial/FUMA.app/Contents/MacOS/fum-text-window" --проверить-рисунок-codex --история "$trial/live" > "$trial/stdout"
        printf 'FUMA:UNIX:CANVAS:DRAW:OK\n' | cmp - "$trial/stdout"
        compare_input "$trial/live" "$edge" "$goal" "$x" > "$trial/сообщения"
        "$1/Contents/MacOS/fum-text-window" --проверить-рисунок-агента-fumos-unix --история "$trial/live" | cmp - "$trial/stdout"
        if [[ $x != 0 ]]; then
            scene 1 "$trial" | jq -e --argjson x "$x" '.==[[[0,$x,100],[1,600,100],[1,600,400],[1,$x,400],[3]]]' >/dev/null
            jq -er '."пакет"."байты"|strings' "$trial/live"/холст-*.json | base64 -D > "$trial/кадр.png"
            echo "Codex применил X=$x"
        else
            echo "Codex выбрал связь $edge"
        fi
    done
    if [[ $3 != --выбор-codex ]]; then cmp "$probe/${edges[0]}/условия" "$probe/${edges[1]}/условия"; fi
    if [[ $3 == --значение-codex ]]; then
        [[ $(shasum -a 256 "$probe"/*/кадр.png | cut -d' ' -f1 | sort -u | wc -l) -eq 2 ]]
    fi
    cmp "$probe/${edges[0]}/сообщения" "$probe/${edges[1]}/сообщения"
    exit 0
fi
app="$probe/FUMA.app"
/usr/bin/ditto "$1" "$app"
editor="$app/Contents/MacOS/fum-text-window"
cat > "$probe/codex" <<'STUB'
#!/bin/bash
set -euo pipefail
if [[ $1 == --version ]]; then printf '%s\n' 'codex-cli 0.177.1'; exit; fi
root="${0%/*}"
input=$(cat)
if [[ $input == *'Move only the triangle down by 60.'* ]]; then
    if mkdir "$root/read" 2>/dev/null; then
        answer='FUMAREAD ["история","рисунок"]'
        echo история >> "$root/calls"
    else
        [[ $input == *'600,400'* && $input == *'100,400'* ]] || exit 67
        answer=$(jq -rn --arg input "$input" '
            $input | [scan("FUMA1 [0-9,\\[\\] ]+")] |
            map(ltrimstr("FUMA1 ") | fromjson? | select(length==2)) |
            if length!=1 then error("scene") else .[0] end |
            .[1] |= map(if length==3 then .[2]+=60 else . end) |
            "FUMA1 " + tojson')
        echo изменён >> "$root/calls"
    fi
elif [[ $input == *'Explain.'* ]]; then
    answer=TEXT
    echo текст >> "$root/calls"
elif mkdir "$root/first" 2>/dev/null; then
    answer='FUMAREAD ["редактор"]'
    echo редактор >> "$root/calls"
elif mkdir "$root/second" 2>/dev/null; then
    edge=$(printf '%s' "$input" | tr -d '\\' | grep -Eo '"связи": *\{[^}]*\}' | sed 's/.*/{&}/' | jq -esr '[.[]."связи"|select(length==1)|keys[0]]|unique|select(length==1)|first')
    if [[ -f $root/фиксированный ]]; then edge=холст; fi
    answer=$(jq -rn --arg edge "$edge" '"FUMAREAD "+(["редактор",$edge]|tojson)')
    echo выбор >> "$root/calls"
else
    if [[ $input == *'нет-связи'* ]]; then
        echo нет-связи >> "$root/calls"
        exit 66
    fi
    [[ $input == *'наблюдение'* && $input == *'значение'* && $input == *'пусто'* && $input == *'предыдущееЧтение'* && $input == *'байты'* ]] || exit 66
    answer='FUMA1 [[[0,100,100],[1,600,100],[1,600,400],[1,100,400],[3]],[[0,24,20],[1,84,20],[1,24,60],[3]]]'
    if [[ -f $root/третий ]]; then answer='FUMAREAD ["редактор"]'; fi
    echo результат >> "$root/calls"
fi
printf '%s\n' '{"type":"thread.started","thread_id":"synthetic"}' '{"type":"turn.started"}'
jq -cn --arg answer "$answer" '{type:"item.completed",item:{id:"message",type:"agent_message",phase:"final_answer",text:({suffix:$answer}|tojson)}}'
printf '%s\n' '{"type":"turn.completed","usage":{"input_tokens":10,"cached_input_tokens":0,"cache_write_input_tokens":0,"output_tokens":5,"reasoning_output_tokens":0}}'
STUB
chmod +x "$probe/codex"
plutil -replace FUMACodexExecutable -string "$probe/codex" "$app/Contents/Info.plist"
plutil -replace FUMACodexVersion -string 0.177.1 "$app/Contents/Info.plist"
codesign --force --sign - "$app"
codesign --verify --deep --strict "$app"
mkdir "$probe/live"
"$editor" --проверить-рисунок-codex --история "$probe/live" > "$probe/stdout"
printf 'редактор\nвыбор\nрезультат\n' | cmp - "$probe/calls"
printf 'FUMA:UNIX:CANVAS:DRAW:OK\n' | cmp - "$probe/stdout"
jq -e '."квитанцияМодели"."предыдущийПуть" == ["редактор"] and ."квитанцияМодели"."путьЧтения" == ["редактор","холст"]' "$probe/live"/холст-*.json
"$editor" --проверить-рисунок-агента-fumos-unix --история "$probe/live" | cmp - "$probe/stdout"
printf 'редактор\nвыбор\nрезультат\n' | cmp - "$probe/calls"
"$editor" --подготовить-историю-рисунка-codex --история "$probe/live" > "$probe/text.stdout"
expected=$'редактор\nвыбор\nрезультат\nтекст\nистория\nизменён'
if [[ ${3:-} == --codex ]]; then
    expected=$'редактор\nвыбор\nрезультат\nтекст'
fi
for round in live replay; do
    runner="$editor"
    if [[ $round == live && ${3:-} == --codex ]]; then runner="$1/Contents/MacOS/fum-text-window"; fi
    "$runner" --проверить-историю-рисунка-codex --история "$probe/live" > "$probe/$round.stdout"
    printf 'FUMA:UNIX:CANVAS:HISTORY:OK\n' | cmp - "$probe/$round.stdout"
    printf '%s\n' "$expected" | cmp - "$probe/calls"
done
jq -e '."пакет"."предложение"."ресурс"."формат" == "text/plain"' "$probe/live/холст-00000000000000000002.json"
jq -e '."квитанцияМодели"."путьЧтения" == ["история","рисунок"]' "$probe/live/холст-00000000000000000003.json"
"$editor" --скопировать-историю-fumos-unix "$probe/live" "$probe/copy"
diff -qr "$probe/live" "$probe/copy"

before=$(scene 1)
after=$(scene 3)
jq -en --argjson before "$before" --argjson after "$after" '
    ($before|length)==2 and ($after|length)==2 and $before[0]==$after[0] and
    $before[1]==[[0,24,20],[1,84,20],[1,24,60],[3]] and
    $after[1]==[[0,24,80],[1,84,80],[1,24,120],[3]]'

# Изменение первого пути при неизменном втором должно нарушить повтор.
cp -R "$probe/live" "$probe/подмена"
first="$probe/подмена/холст-00000000000000000001.json"
jq '."квитанцияМодели"."предыдущийПуть"=["история"]' "$first" > "$probe/запись"
mv "$probe/запись" "$first"
rc=0
"$editor" --скопировать-историю-fumos-unix "$probe/подмена" "$probe/отказ" \
    > "$probe/отказ.stdout" 2> "$probe/отказ.stderr" || rc=$?
[[ $rc == 2 && ! -e $probe/отказ && ! -s $probe/отказ.stdout ]]
printf '%s\n' "$expected" | cmp - "$probe/calls"

# Меняем только связь редактора. Второй запуск получает отдельный журнал и счётчик.
trial="$probe/вариант"
mkdir "$trial" "$trial/live"
ditto "$app" "$trial/FUMA.app"
cp -p "$probe/codex" "$trial/codex"
plutil -replace FUMACodexExecutable -string "$trial/codex" "$trial/FUMA.app/Contents/Info.plist"
graph="$trial/FUMA.app/Contents/Resources/fuma/packages/переход-сцены/контекст-агента.json"
jq '."шаги"[0]."аргументы"."граф"."результат"."снимок"."узлы".r."связи" |=
    (select(.=={"холст":"c"}) | {"экран":"c"})' "$graph" > "$trial/граф"
mv "$trial/граф" "$graph"
codesign --force --sign - "$trial/FUMA.app"
codesign --verify --deep --strict "$trial/FUMA.app"
"$trial/FUMA.app/Contents/MacOS/fum-text-window" --проверить-рисунок-codex --история "$trial/live" | cmp - "$probe/stdout"
"$editor" --проверить-рисунок-агента-fumos-unix --история "$trial/live" | cmp - "$probe/stdout"
printf 'редактор\nвыбор\nрезультат\n' | cmp - "$trial/calls"
printf '%s\n' "$expected" | cmp - "$probe/calls"

compare_input "$probe/live" холст > "$probe/исходный"
compare_input "$trial/live" экран | cmp - "$probe/исходный"
echo 'FUMA: выбор по изменённой связи подтверждён'

# Контроль с прежним именем при изменённой связи.
fixed="$probe/контроль"
mkdir "$fixed" "$fixed/live"
cp -p "$trial/codex" "$fixed/codex"
touch "$fixed/фиксированный"
ditto "$trial/FUMA.app" "$fixed/FUMA.app"
plutil -replace FUMACodexExecutable -string "$fixed/codex" "$fixed/FUMA.app/Contents/Info.plist"
codesign --force --sign - "$fixed/FUMA.app"
rc=0
"$fixed/FUMA.app/Contents/MacOS/fum-text-window" --проверить-рисунок-codex --история "$fixed/live" \
    > "$fixed/stdout" 2> "$fixed/stderr" || rc=$?
[[ $rc == 2 && ! -s $fixed/stdout ]]
printf 'редактор\nвыбор\nнет-связи\n' | cmp - "$fixed/calls"
echo 'FUMA: прежнее имя не открыло холст'

touch "$fixed/третий"
rm "$fixed/фиксированный"
rmdir "$fixed/first" "$fixed/second"
mkdir "$fixed/предел"
rc=0
"$fixed/FUMA.app/Contents/MacOS/fum-text-window" --проверить-рисунок-codex --история "$fixed/предел" \
    > "$fixed/ответ" 2> "$fixed/ошибка" || rc=$?
[[ $rc == 2 ]]
grep -Fx 'Ответ Codex не получен (предел-чтений)' "$fixed/ответ"
tail -n +4 "$fixed/calls" | cmp - <(printf 'редактор\nвыбор\nрезультат\n')
! compgen -G "$fixed/предел/холст-*.json" >/dev/null

# Оба графа по отдельности корректны, но строка не подходит целому входу.
graph="$fixed/FUMA.app/Contents/Resources/fuma/packages/обратная-связь/состояние-чтений.json"
jq '."граф"."результат"."прочитано"="0"' "$graph" > "$graph.new"
mv "$graph.new" "$graph"
codesign --force --sign - "$fixed/FUMA.app"
rmdir "$fixed/first" "$fixed/second"
mkdir "$fixed/тип"
rc=0
"$fixed/FUMA.app/Contents/MacOS/fum-text-window" --проверить-рисунок-codex --история "$fixed/тип" \
    > "$fixed/ответ-типа" 2> "$fixed/ошибка-типа" || rc=$?
[[ $rc == 2 ]]
grep -Fx 'Ответ Codex не получен (тип-связи)' "$fixed/ответ-типа"
tail -n +7 "$fixed/calls" | cmp - <(printf 'редактор\n')
! compgen -G "$fixed/тип/холст-*.json" >/dev/null
