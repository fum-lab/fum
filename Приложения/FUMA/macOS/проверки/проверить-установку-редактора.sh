#!/bin/bash
set -euo pipefail
checks=$(cd -P "$(dirname "$0")" && pwd)
source "$checks/отказ-установки.sh"
bash "$checks/отказ-установки.sh"
source "$checks/проверить-отказы-журнала.sh"
bash "$checks/проверить-отказы-журнала.sh" || exit 1
export GIT_OPTIONAL_LOCKS=0 GIT_NO_LAZY_FETCH=1 GIT_NO_REPLACE_OBJECTS=1
root=$(cd -P "$(dirname "$0")/../../../.." && pwd)
mac="$root/Приложения/FUMA/macOS"
[[ $# == 1 && $1 =~ ^[0-9a-f]{40}$ && $(git -C "$root" rev-parse HEAD) == "$1" ]] ||
    { echo 'Требуется точная ревизия HEAD.' >&2; exit 2; }
revision=$1
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
builder="$mac/script/собрать-приложение-редактора.sh"
packer="$mac/script/собрать-архив-редактора.sh"
archive="$work/FUMA.zip"
bash "$builder" --проверить-среду
bash "$builder" --ревизия "$revision" --для-архива "$work/FUMA.app"
bash "$packer" "$work/FUMA.app" "$revision" "$archive"
digest=$(shasum -a 256 < "$archive" | cut -d' ' -f1)
mkdir "$work/home"
recipient=(/usr/bin/env -i HOME="$work/home" PATH=/usr/bin:/bin:/usr/sbin:/sbin
    DEVELOPER_DIR="$work/no-xcode" /bin/bash "$packer" --установить-архив)
destination="$work/Новая версия"
cp "$archive" "$work/bad.zip"
printf x >> "$work/bad.zip"
code=0
"${recipient[@]}" "$work/bad.zip" "$revision" "$digest" "$destination" > "$work/out" 2> "$work/err" || code=$?
require_install_rejection "$code" "$work/out" "$destination" || exit 1
grep -q 'SHA-256' "$work/err"
installed=$("${recipient[@]}" "$archive" "$revision" "$digest" "$destination")
[[ $installed == "$destination/FUMA.app" ]] || exit 1
"$installed/Contents/MacOS/fum-text-window" --пример-журнала |
    jq -es '.==[{"вход":{"состояние":-3,"ввод":false,"результат":false,"адрес":19},
                 "до":-3,"после":-2,"ожидание":-2}]' >/dev/null
binary="$installed/Contents/MacOS/fum-text-window"
"$binary" --экспорт-журнала -17 41 > "$work/принято.json"
[[ $("$binary" --продолжить-журнал 0 4294967297 true false < "$work/принято.json") == 4294967297 ]] || exit 1
[[ $("$binary" --продолжить-журнал -99 0 false false < "$work/принято.json") == -2 ]] || exit 1
[[ $("$binary" --экспорт-журнала | "$binary" --продолжить-журнал 0 19 true false) == 19 ]] || exit 1
jq -c '.["версия"]=2' "$work/принято.json" > "$work/подмена.json"
head -c 10 "$work/принято.json" > "$work/обрыв.json"
"$binary" --пример-журнала -17 41 |
    jq -es '.==[{"вход":{"состояние":-17,"ввод":false,"результат":false,"адрес":41},
                 "до":-17,"после":-2,"ожидание":-2}]' >/dev/null
"$binary" --пример-журнала -17 0 |
    jq -es '.==[{"вход":{"состояние":-17,"ввод":false,"результат":false,"адрес":0},
                 "до":-17,"после":-2,"ожидание":-2}]' >/dev/null
check_journal_rejections "$binary" "$work" || { echo "Не подтверждён отказ редактора" >&2; exit 1; }
code=0
"$binary" --продолжить-журнал 0 19 true false < "$work/подмена.json" > "$work/ответ" 2> "$work/причина" || code=$?
[[ $code == 2 && ! -s "$work/ответ" ]] || exit 1
grep -Fxq "FUMA journal example failed [journal-version]" "$work/причина" || exit 1

echo 'FUMA: встроенное самоисправление в установленном редакторе проверено'
codesign --verify --deep --strict "$installed"
diff -qr "$work/FUMA.app" "$installed"
[[ $(cat "$installed/Contents/Resources/Ревизия-Git.txt") == "$revision" ]] || exit 1
first_log="$work/first-run.err"
code=0
bash "$checks/проверить-первый-запуск.sh" "$installed" 2> "$first_log" || code=$?
cat "$first_log" >&2
[[ $code == 0 ]] || exit "$code"
if grep -Fq sandbox_extension_issue_file_to_process "$first_log"; then
    echo 'При первом запуске редактора не удалось выдать расширение песочницы.' >&2
    exit 1
fi
diff -qr "$work/FUMA.app" "$installed"
printf 'FUMA FIRST RUN PASS %s\n' "$revision"
printf 'FUMA INSTALL PASS %s macOS %s %s\n' "$revision" "$(sw_vers -productVersion)" "$(uname -m)"
