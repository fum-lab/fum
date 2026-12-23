#!/bin/bash
set -euo pipefail
builder=$(cd -P "$(dirname "$0")/../script" && pwd)/собрать-приложение-редактора.sh
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
# Отсутствие Node воспроизводим независимо от содержимого Homebrew.
mkdir "$work/bin"
for cmd in dirname basename uname; do ln -s "$(command -v "$cmd")" "$work/bin/$cmd"; done
for arg in --проверить-среду "$work/FUMA.app"; do
    code=0
    PATH="$work/bin" FUMA_LLVM_BIN="$work/bin" /bin/bash "$builder" "$arg" > "$work/out" 2> "$work/err" || code=$?
    [[ $code == 2 && ! -s "$work/out" && ! -e "$work/FUMA.app" ]]
    grep -Fx 'Для сборки редактора нужен исполняемый файл node' "$work/err"
    if [[ $(uname -m) == arm64 ]]; then
        for cmd in jq clang llvm-objdump llvm-nm llvm-objcopy; do grep -F "$cmd" "$work/err"; done
    fi
done
mkdir "$work/FUMA.app"
code=0
PATH="$work/bin" /bin/bash "$builder" "$work/FUMA.app" 2> "$work/err" || code=$?
[[ $code == 2 && -d "$work/FUMA.app" ]]
grep -F 'Путь пакета занят' "$work/err"

# Фоновый запуск из fum-kommit ограничивает PATH системными каталогами.
if [[ -x /opt/homebrew/bin/node || -x /usr/local/bin/node ]]; then
    /usr/bin/env -i PATH=/usr/bin:/bin LC_ALL=C /bin/bash "$builder" --проверить-среду
fi

# Исполняемый файл может существовать при утрате динамической библиотеки.
printf '#!/bin/sh\nexit 134\n' > "$work/bin/node"
chmod +x "$work/bin/node"
code=0
PATH="$work/bin:$PATH" /bin/bash "$builder" --проверить-среду > "$work/out" 2> "$work/err" || code=$?
[[ $code == 2 && ! -s "$work/out" ]] || exit 1
grep -Fx 'Не удалось запустить Node.js для сборки редактора.' "$work/err"
/bin/bash "$(dirname "$0")/проверить-распаковку-редактора.sh"
