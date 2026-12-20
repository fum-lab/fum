#!/bin/bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd -P)
root=$(cd "$here/../../.." && pwd -P)
launch="$root/fuma/repair-journal.sh"
command -v sha256sum >/dev/null
mkdir -p "$root/.build"
tools=$(mktemp -d "$root/.build/tools.XXXXXXXX")
for name in uuidgen shasum; do
    printf '%s\n' '#!/bin/bash' 'echo "Unexpected invocation of $0" >&2' 'exit 97' > "$tools/$name"
    chmod +x "$tools/$name"
done
first=$(PATH="$tools:$PATH" bash "$launch")
run=${first%/*}
second=$(PATH="$tools:$PATH" bash "$launch" --resume "$run")
[[ $first != "$second" ]]
cmp "$first" "$second"
check="$run/первое-улучшение"
expected=$(sha256sum < "$check/шаг.json" | cut -d' ' -f1)
[[ $expected =~ ^[0-9a-f]{64}$ && $(jq -r '."шаг"' "$check/запись.json") == "$expected" ]]
echo 'FUMA: запуск и восстановление с sha256sum прошли'
