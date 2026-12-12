#!/bin/bash
set -euo pipefail
[[ $# == 2 && $1 == /*.app && $2 == /* && ! -e $2 && ! -L $2 ]] || exit 2
/usr/bin/codesign --verify --deep --strict "$1"
[[ $(/usr/bin/plutil -extract FUMACodexVersion raw "$1/Contents/Info.plist") == 0.177.1 ]] || exit 2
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
if [[ $input == *'BETA 🙂'* ]]; then
    printf 'BETA\n' >> "$root/calls"
    if mkdir "$root/first-beta" 2>/dev/null; then exec /bin/sleep 90; fi
    answer='BETA 🙂'
else
    printf 'ALPHA\n' >> "$root/calls"
    answer=ALPHA
fi
printf '%s\n' '{"type":"thread.started","thread_id":"synthetic"}' '{"type":"turn.started"}'
jq -cn --arg answer "$answer" '{type:"item.completed",item:{id:"message",type:"agent_message",phase:"final_answer",text:({suffix:$answer}|tojson)}}'
printf '%s\n' '{"type":"turn.completed","usage":{"input_tokens":10,"cached_input_tokens":0,"cache_write_input_tokens":0,"output_tokens":5,"reasoning_output_tokens":0}}'
STUB
chmod +x "$probe/codex"
plutil -replace FUMACodexExecutable -string "$probe/codex" "$app/Contents/Info.plist"
codesign --force --sign - "$app"
codesign --verify --deep --strict "$app"
mkdir "$probe/live"
/usr/bin/time -p -o "$probe/time" "$editor" --проверить-агента-fumos-unix --история "$probe/live" > "$probe/stdout" 2> "$probe/stderr"
cat "$probe/time"
printf 'ALPHA\nBETA\nBETA\n' | cmp - "$probe/calls"
printf 'FUMA:UNIX:CANVAS:CODEX:OK\n' | cmp - "$probe/stdout"
if [[ -s $probe/stderr ]]; then cat "$probe/stderr"; exit 65; fi
jq -es 'length == 2 and ([.[]["пакет"]["предложение"]["запрос"]] | .[0] < .[1])' "$probe/live"/холст-*.json
"$editor" --проверить-восстановление-агента-fumos-unix --история "$probe/live"
