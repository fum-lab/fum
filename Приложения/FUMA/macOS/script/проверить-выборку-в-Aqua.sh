#!/bin/bash
set -euo pipefail

if [[ $# -lt 3 || $1 != /* || $2 != /* || $3 != /* ]]; then
    echo "Использование: $0 /путь/к/стенду /путь/к/fum-text-window /путь/к/пустому-каталогу [аргументы стенда]" >&2
    exit 64
fi
checker=$1
editor=$2
archive=$3
shift 3
root=$(cd "$(dirname "$0")/../../../.." && pwd -P)
scratch=$(mktemp -d "${TMPDIR:-/tmp}/fum-history-aqua.XXXXXXXX")
app="$scratch/Fixture.app"
contents="$app/Contents"
mkdir -p "$contents/MacOS" "$contents/Resources"
cp "$editor" "$contents/MacOS/editor"
for bundle in "$(dirname "$editor")/"*.bundle; do
    if [[ -d "$bundle" ]]; then cp -R "$bundle" "$contents/Resources/"; fi
done

cat > "$contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleExecutable</key><string>fum-history-fixture</string>
<key>CFBundleIdentifier</key><string>local.fum.history-fixture.${scratch##*.}</string>
<key>CFBundleName</key><string>FUMA History Fixture</string>
<key>CFBundlePackageType</key><string>APPL</string>
</dict></plist>
PLIST

cat > "$contents/MacOS/fum-history-fixture" <<'WRAPPER'
#!/bin/bash
set -eu
io=$1
shift
exec "$(dirname "$0")/editor" "$@" < "$io/in" > "$io/out" 2> "$io/errors"
WRAPPER

# Process в стенде намеренно очищает окружение. Путь к редактору
# передаётся закрытым файлом рядом с прокси.
printf '%s\n' "$editor" > "$scratch/исходный-редактор"
cat > "$scratch/proxy" <<'PROXY'
#!/bin/bash
set -euo pipefail
scratch=$(dirname "$0")
if [[ ${1:-} != --проверка-отладочного-mcp ]]; then
    IFS= read -r editor < "$scratch/исходный-редактор"
    exec "$editor" "$@"
fi
io=$(mktemp -d "$scratch/io.XXXXXXXX")
mkfifo "$io/in" "$io/out"
/usr/bin/open -n -W -a "$scratch/Fixture.app" --args "$io" "$@" &
launcher=$!
exec 3<&0
cat <&3 > "$io/in" &
writer=$!
cat "$io/out" &
reader=$!
trap 'kill "$writer" "$reader" "$launcher" 2>/dev/null || true' EXIT
trap 'exit 143' TERM
wait "$launcher"
wait "$reader"
PROXY

chmod 700 "$contents/MacOS/fum-history-fixture" "$scratch/proxy"
echo "Диагностика LaunchServices: $scratch" >&2
exec /usr/bin/time -p "$checker" "$root" "$scratch/proxy" "$archive" "$@"
