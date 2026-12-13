#!/bin/bash
set -euo pipefail
[[ ( $# == 2 || ( $# == 3 && $3 == --codex ) ) && $1 == /*.app && $2 == /* && ! -e $2 && ! -L $2 ]] || exit 2
/usr/bin/codesign --verify --deep --strict "$1"
mkdir "$2"
probe=$(cd "$2" && pwd -P)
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
    answer=$(jq -rn --arg edge "$edge" '"FUMAREAD "+(["редактор",$edge]|tojson)')
    echo выбор >> "$root/calls"
else
    [[ $input == *'наблюдение'* && $input == *'значение'* && $input == *'пусто'* && $input == *'предыдущееЧтение'* && $input == *'байты'* ]] || exit 66
    answer='FUMA1 [[[0,100,100],[1,600,100],[1,600,400],[1,100,400],[3]],[[0,24,20],[1,84,20],[1,24,60],[3]]]'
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

scene() {
    local address
    address=$(jq -er '."квитанцияМодели"."адресСцены"|strings|ltrimstr("sha256:")' "$probe/live/холст-0000000000000000000$1.json")
    jq -ce '."команды"|ltrimstr("FUMA1 ")|fromjson' "$probe/live/ресурс-холста-$address"
}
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
