#!/bin/bash
set -euo pipefail
export GIT_OPTIONAL_LOCKS=0 GIT_NO_LAZY_FETCH=1 GIT_NO_REPLACE_OBJECTS=1

[[ $# == 2 && $1 == /*.app && $2 == /* ]]
here=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
root=$(cd -- "$here/../../.." && pwd -P)
app=$1
out=$2
resources="$app/Contents/Resources"
editor="$app/Contents/MacOS/fum-text-window"
revision=$(cat "$resources/Ревизия-Git.txt")
base=6594232119da34efebd2111e4e034dc6b81100a6
[[ "$revision" == "$base" ]]
/usr/bin/codesign --verify --strict "$app"

package="$root/Приложения/FUMA/Packages/ИсторияВерсий"
git -C "$root" diff --quiet "$base" -- "$package" \
  Приложения/FUMA/Packages/{КонтейнерНаблюдений,МодельГлифа} Прототипы/память-структурирующих-операторов
mkdir "$out"
xcrun swift build --package-path "$package" --jobs 1 -Xswiftc -warnings-as-errors > "$out/сборка.log" 2>&1
bin=$(xcrun swift build --package-path "$package" --show-bin-path)
xcrun swiftc -swift-version 6 -strict-concurrency=complete -warnings-as-errors -I "$bin" -I "$bin/Modules" \
  "$here/эталон-старой-истории.swift" "$bin/ИсторияВерсий.o" \
  "$bin/FUMStructuringOperatorMemory.o" "$bin/КонтейнерНаблюдений.o" "$bin/МодельГлифа.o" \
  -o "$out/эталон"
"$out/эталон" "$resources" "$out/история" > "$out/квитанция.json"

{
  sw_vers
  xcrun swift --version 2>&1
  shasum -a 256 "$editor"
  cd "$resources"
  shasum -a 256 fuma/packages/история-версий/переход.json \
    fuma/packages/текстовый-буфер/{переход,маршрут-клавиши,поиск-leap,метки-курсора}.json \
    fuma/packages/раскладка-клавиатуры/{определение,команды-leap}.json
} > "$out/исполнитель.txt"

(
  cd "$out"
  find история -type f -print | LC_ALL=C sort | /usr/bin/tar -cf история.tar -T -
  shasum -a 256 история.tar > история.sha256
  mkdir копия
  /usr/bin/tar -xf история.tar -C копия
)
copy="$out/копия/история"
manifest() {
  (cd "$1" && find . -type f -print | LC_ALL=C sort | while IFS= read -r file; do shasum -a 256 "$file"; done)
}
manifest "$out/история" > "$out/файлы.sha256"
manifest "$copy" | cmp - "$out/файлы.sha256"
"$editor" --состояние-истории "$resources" "$copy" > "$out/состояние.json"
"$editor" --проверить-повторы-версий "$resources" "$copy" > "$out/повтор.json"
manifest "$copy" | cmp - "$out/файлы.sha256"
jq -e --slurpfile receipt "$out/квитанция.json" '
  ."версия" == $receipt[0]."снимки"[-1]."запись" and ."начало" == 1 and ."конец" == 1 and
  ."графем" == 2 and ."естьСледКлавиши" and (."неполныйХвост" | not)
' "$out/состояние.json" >/dev/null
jq -e '."версий" == 3 and ."совпало" == 3 and ."расхождений" == 0 and
  ."нетПрофиляВвода" == 0 and ."ошибок" == 0' "$out/повтор.json" >/dev/null
printf 'Прочитана копия, три семантических повтора совпали.\n'
