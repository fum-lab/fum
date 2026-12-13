#!/bin/bash
set -euo pipefail
[[ $# == 2 && $1 == /*.app && $2 == /* && ! -e $2 && ! -L $2 ]] || exit 2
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
if mkdir "$root/first" 2>/dev/null; then
    answer='FUMAREAD ["редактор","холст"]'
    echo выбор >> "$root/calls"
else
    [[ $input == *'наблюдение'* && $input == *'значение'* && $input == *'пусто'* ]] || exit 66
    answer='FUMA1 [[[0,100,100],[1,600,100],[1,600,400],[1,100,400],[3]]]'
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
printf 'выбор\nрезультат\n' | cmp - "$probe/calls"
printf 'FUMA:UNIX:CANVAS:DRAW:OK\n' | cmp - "$probe/stdout"
jq -e '."квитанцияМодели"."путьЧтения" == ["редактор","холст"]' "$probe/live"/холст-*.json
"$editor" --проверить-рисунок-агента-fumos-unix --история "$probe/live" | cmp - "$probe/stdout"
printf 'выбор\nрезультат\n' | cmp - "$probe/calls"
