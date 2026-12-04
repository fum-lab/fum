#!/bin/bash
set -euo pipefail

if [[ $# != 1 || $1 != /*.app ]]; then
    printf 'Передайте абсолютный путь к новому пакету .app.\n' >&2
    exit 2
fi

root=$(cd -P "$(dirname "$0")/../../../.." && pwd)
destination=$1
parent=$(cd -P "$(dirname "$destination")" && pwd)
destination="$parent/$(basename "$destination")"
if [[ -e $destination || -L $destination ]]; then
    printf 'Путь пакета занят: %s\n' "$destination" >&2
    exit 2
fi

git_read() {
    GIT_OPTIONAL_LOCKS=0 GIT_NO_LAZY_FETCH=1 GIT_NO_REPLACE_OBJECTS=1 /usr/bin/git -C "$root" "$@"
}

revision=$(git_read rev-parse --verify HEAD)
mac=Приложения/FUMA/macOS
font=Приложения/FUMA/Операторы/Шрифт/Ресурсы
packages=Приложения/FUMA/Packages
resources=(
    "$font"/{Synthax-Regular.ttf,LICENSE-Synthax-CC0-1.0.txt,Происхождение.json}
    fuma/packages/раскладка-клавиатуры/{определение,команды-leap,дворак,латиница,кириллица}.json
    fuma/packages/текстовый-буфер/{переход,маршрут-клавиши,поиск-leap,кадр-строки,начальное-правило-ввода,изменить-правило-ввода}.json
    fuma/packages/{метрики-ttf,контур-ttf,растр-metal,предъявление-маски-metal}/определение.json
    fuma/packages/история-версий/переход.json
)

work=$(/usr/bin/mktemp -d "$parent/.fum-editor-build.XXXXXXXX")
trap '/bin/rm -rf -- "$work"' EXIT
sources="$work/sources"
stage="$work/FUMA.app"
contents="$stage/Contents"
mkdir -p "$sources" "$contents/MacOS" "$contents/Resources"

git_read archive --format=tar "$revision" -- \
    "$mac/Package.swift" "$mac/Sources" "$mac/Tests" "$mac/Xcode/FUM-Text-Editor-Info.plist" \
    Приложения/FUMA/Выпуски/SwiftPM/arm64-apple-macos27.3/Modules \
    Прототипы/память-структурирующих-операторов \
    "$packages"/{АрхивныйСнимокЗадачи,СнимокАгентскойЗадачи,ИсторияВерсий,КонтейнерНаблюдений,МодельГлифа} |
    /usr/bin/tar -xf - -C "$sources"
git_read archive --format=tar "$revision" -- "${resources[@]}" |
    /usr/bin/tar -xf - -C "$contents/Resources"
for path in "${resources[@]}"; do
    [[ -f "$contents/Resources/$path" && ! -L "$contents/Resources/$path" ]]
done

build=(/usr/bin/xcrun swift build --package-path "$sources/$mac" --jobs 3)
"${build[@]}" --product fum-text-window -Xswiftc -warnings-as-errors >&2
products=$("${build[@]}" --show-bin-path)
cp "$products/fum-text-window" "$contents/MacOS/fum-text-window"
/usr/bin/ditto "$products/FUMStructuringOperatorMemory_FUMStructuringOperatorMemory.bundle" \
    "$contents/Resources/FUMStructuringOperatorMemory_FUMStructuringOperatorMemory.bundle"
cp "$sources/$mac/Xcode/FUM-Text-Editor-Info.plist" "$contents/Info.plist"
printf '%s\n' "$revision" > "$contents/Resources/Ревизия-Git.txt"

/usr/bin/plutil -lint "$contents/Info.plist" >&2
/usr/bin/codesign --force --sign - "$stage"
/usr/bin/codesign --verify --strict "$stage"
/bin/mv -n "$stage" "$destination"
if [[ -e $stage ]]; then
    printf 'Путь пакета занят: %s\n' "$destination" >&2
    exit 2
fi
printf '%s\n' "$destination"
