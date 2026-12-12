#!/bin/bash
set -euo pipefail

[[ $# == 2 && $1 == /*.app && $2 == /* && ! -e $2 && ! -L $2 ]] || exit 2
/usr/bin/codesign --verify --deep --strict "$1"
mkdir "$2"
output=$(cd "$2" && pwd -P)
app="$output/FUMA.app"
history="$output/история"
stub="$output/codex"
mkdir "$history"
/usr/bin/ditto "$1" "$app"
cat > "$stub" <<'STUB'
#!/bin/bash
set -euo pipefail
if [[ $1 == --version ]]; then
    printf '%s\n' 'codex-cli 0.174.0'
    exit
fi
input=$(/bin/cat)
if [[ $input != *BETA* ]]; then
    [[ $input == *ALPHA* ]] || exit 2
    printf '%s\n' "$$" > "${0%/*}/история/codex-started"
    exec /bin/sleep 15
fi
printf '%s\n' \
    '{"type":"thread.started","thread_id":"synthetic-thread"}' \
    '{"type":"turn.started"}' \
    '{"type":"item.completed","item":{"id":"message","type":"agent_message","text":"{\"suffix\":\"BETA 🙂\"}"}}' \
    '{"type":"turn.completed","usage":{"input_tokens":10,"cached_input_tokens":0,"cache_write_input_tokens":0,"output_tokens":5,"reasoning_output_tokens":0}}'
STUB
chmod +x "$stub"
/usr/bin/plutil -replace FUMACodexExecutable -string "$stub" "$app/Contents/Info.plist"
if /usr/bin/plutil -extract FUMACodexVersion raw "$app/Contents/Info.plist" >/dev/null 2>&1; then
    /usr/bin/plutil -replace FUMACodexVersion -string 0.174.0 "$app/Contents/Info.plist"
fi
/usr/bin/codesign --force --sign - "$app"
/usr/bin/codesign --verify --deep --strict "$app"
/usr/bin/time -p "$app/Contents/MacOS/fum-text-window" --проверить-замену-запроса-codex --история "$history"
pid=$(cat "$history/codex-started")
[[ $pid =~ ^[0-9]+$ && $pid -gt 1 ]] || exit 1
if kill -0 "$pid" 2>/dev/null; then exit 1; fi
jq -es 'length == 1 and (.[0]["пакет"]["предложение"]["запрос"] == 2)
  and (.[0]["квитанцияМодели"]["sha256Входа"] | test("^sha256:[a-f0-9]{64}$"))' "$history"/холст-*.json
