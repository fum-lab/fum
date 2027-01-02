#!/bin/bash
set -euo pipefail

root=$(cd -P "$(dirname "$0")/../../../.." && pwd)

git_read() {
    GIT_OPTIONAL_LOCKS=0 GIT_NO_LAZY_FETCH=1 GIT_NO_REPLACE_OBJECTS=1 /usr/bin/git -C "$root" "$@"
}

mac=Приложения/FUMA/macOS
font=Приложения/FUMA/Операторы/Шрифт/Ресурсы
packages=Приложения/FUMA/Packages
url_graph=fuma/packages/разбор-url
font_metrics_source=Прототипы/память-структурирующих-операторов/Sources/FUMStructuringOperatorMemory/Определения/метрики-ttf.json
font_metrics_resource=fuma/packages/метрики-ttf/определение.json
resource_plans=(fuma/packages/репетиция-эфира/{источник-окна,граница-записи,стык-сцен,место-архива,порция-паузы,стык-датаграмм,стык-микрофона,готовность-кадра,граница-доставки,срез-потока,допуск-кодирования,план-подключения,выдача-пары,право-выдачи,продвижение-очереди,стыки-архива,шкала-повтора,размер-архива,кадр-по-звуку,готовность-показа,запас-показа,граница-показа}.fuma fuma/packages/клавиатурный-тренажёр/{шаг-набора,показатели-набора,образец-набора}.fuma)
resources=(
    "${resource_plans[@]}"
    fuma/packages/обратная-связь/{продолжить-журнал.json,предложить-исправления-журнала.fuma,развить-журнал.json,испытать-пример-журнала.fuma,проверить-улучшение-журнала.fuma}
    "$font"/{Synthax-Regular.ttf,LICENSE-Synthax-CC0-1.0.txt,Происхождение.json,Novem.ttf,LICENSE-Novem-CC0-1.0.txt,Происхождение-Novem.json,Canada1500-Regular.ttf,Происхождение-Canada1500.json}
    fuma/packages/раскладка-клавиатуры/{определение,команды-leap,дворак,латиница,кириллица,опция-keyboard}.json
    fuma/packages/текстовый-буфер/{переход,маршрут-клавиши,поиск-leap,поиск-компонента-leap,аккорд-переноса-строки,листы-и-холст,маршрут-command-keyboard,композиция-keyboard,метки-курсора,кадр-строки,контур-метки-вставки,вертикаль-рамки-удаления,поворот-строки,ожидание-доски,граница-предъявления,разложить-строки,видимые-строки,вписать-лист,выбор-указателем,начальное-правило-ввода,изменить-правило-ввода}.json
    fuma/packages/{контур-ttf,растр-metal,предъявление-маски-metal}/определение.json
    Приложения/FUMA/Операторы/Лингвистика/Морфология/{границы-доски.json,README.md,образец.json}
    fuma/packages/история-версий/переход.json
    fuma/packages/переход-сцены/{результат-холста,контекст-агента}.json
    fuma/packages/переход-сцены/проверить-показ-сцены.fuma
    fuma/packages/переход-сцены/граница-показа.fuma
    fuma/packages/переход-сцены/повтор-показа.fuma
    fuma/packages/переход-сцены/выбор-рисунка.fuma
    fuma/packages/переход-сцены/точка-рисунка.fuma
    fuma/packages/переход-сцены/выбор-контура.fuma
    fuma/packages/переход-сцены/привязка-контура.fuma
    fuma/packages/типизация/развернуть-правило.fuma
    fuma/packages/источники-состояния/навигация.json
    fuma/packages/обратная-связь/{состояние-чтений,продолжить-чтение}.json
    fuma/packages/текстовый-буфер/{разрез-диапазона,проверка-жестов}.json
    fuma/packages/правила-unicode/{поток-графем,таблицы,раскрытия,поток-нормализации,компоненты-keyboard}.json
    fuma/packages/перенос-диапазона-правки/определение.json
    fuma/packages/интервал-монотонных-часов/определение.json
    fuma/packages/история-версий/чтение-состояния.json
    fuma/packages/области-внимания-дисплея/определение.json
    fuma/packages/граница-записи/размер-поверхности.json
)

arm=Приложения/FUMA/Симуляторы/ARM64
input_graphs=fuma/packages/текстовый-буфер
unix_replay_sources=(
    "$arm"/{проверить.sh,замеры-vz.sh.inc,собрать-графемы.sh,выпустить-переход-листа-a64.jq,выпустить-аккорд-a64.jq,выпустить-выбор-холста-a64.jq,выбор-холста.json}
    "$arm"/{повтор-ввода-unix.c,повтор-ввода-unix.S,аккорд-журнала.S.inc,аккорд-отчётов-vz.S.inc,выбор-журнала-холста.S.inc,разметка-холста.h}
    "$input_graphs"/{листы-и-холст.json,аккорд-переноса-строки.json}
)

sources_to_build=(
    fuma/packages/репетиция-эфира/{Package.swift,ScreenCaptureKit}
    fuma/packages/типизация/{развернуть-правило,тип-бинарной-операции,допуск-операндов,тип-ветвей}.fuma
    "${unix_replay_sources[@]}"
    "$url_graph"/{адрес.mjs,поле.json}
    "$mac/Package.swift" "$mac/Sources" "$mac/Tests" "$mac/Xcode/FUM-Text-Editor-Info.plist"
    Приложения/FUMA/Выпуски/SwiftPM/arm64-apple-macos27.3/Modules
    Прототипы/{память-структурирующих-операторов,чистый-модельный-шаг}
    "$packages"/{АрхивныйСнимокЗадачи,СнимокАгентскойЗадачи,ИсторияВерсий,КонтейнерНаблюдений,МодельГлифа}
)

путь_нужен() {
    printf 'Передайте абсолютный путь к новому пакету .app.\n' >&2
    exit 2
}

точная_ревизия() {
    if [[ ! $1 =~ ^[0-9a-f]{40}$ ]] || ! git_read cat-file -e "$1^{commit}"; then
        printf 'Нужен существующий точный OID коммита.\n' >&2
        exit 2
    fi
}

node_bin=node
if [[ $PATH == /usr/bin:/bin ]] && ! type -P node >/dev/null; then
    for candidate in /opt/homebrew/bin/node /usr/local/bin/node; do
        if [[ -f $candidate && -x $candidate ]]; then
            node_bin=$candidate
            break
        fi
    done
fi

проверить_среду() {
    local cmd resolved missing=0 llvm_bin=${FUMA_LLVM_BIN:-/opt/homebrew/opt/llvm/bin}
    local -a tools=("$node_bin")
    if [[ $(uname -m) == arm64 ]]; then
        tools+=(jq "$llvm_bin/clang" "$llvm_bin/llvm-objdump" "$llvm_bin/llvm-nm" "$llvm_bin/llvm-objcopy")
    fi
    for cmd in "${tools[@]}"; do
        if ! resolved=$(type -P "$cmd") || [[ ! -f $resolved || ! -x $resolved ]]; then
            printf 'Для сборки редактора нужен исполняемый файл %s\n' "$cmd" >&2
            missing=1
        elif [[ $cmd == "$node_bin" ]] && ! "$resolved" --version >/dev/null 2>&1; then
            printf "%s\n" "Не удалось запустить Node.js для сборки редактора." >&2
            missing=1
        fi
    done
    if ! /usr/bin/xcrun --find swift >/dev/null 2>&1 || ! /usr/bin/xcrun --sdk macosx --show-sdk-path >/dev/null 2>&1; then
        printf 'Проверьте установку Swift и SDK macOS в Xcode.\n' >&2
        missing=1
    fi
    (( missing == 0 )) || return 2
}

if [[ ${1-} == --проверить-среду ]]; then
    [[ $# == 1 ]] || exit 2
    проверить_среду
    exit 0
fi

if [[ ${1-} == --сравнить-входы ]]; then
    [[ $# == 3 ]] || exit 2
    точная_ревизия "$2"
    точная_ревизия "$3"
    git_read diff --quiet --no-ext-diff "$2" "$3" -- \
        "${sources_to_build[@]}" "${resources[@]}" "$font_metrics_resource" "$mac/script/собрать-приложение-редактора.sh" .gitattributes
    exit
fi

if [[ ${1-} == --ревизия ]]; then
    [[ $# -ge 3 ]] || путь_нужен
    точная_ревизия "$2"
    revision=$2
    shift 2
else
    revision=$(git_read rev-parse --verify HEAD)
fi
cache=
if [[ ${1-} == --каталог-сборки ]]; then
    [[ ${2-} == /* && -d $2 ]] || {
        printf 'Нужен существующий абсолютный каталог для кэша сборки.\n' >&2
        exit 2
    }
    cache=$(cd -P "$2" && pwd)
    if [[ $cache == "$root" || $cache == "$root/"* ]]; then
        local_cache="$mac/.build/кэш-сборки-редактора"
        if [[ $cache != "$root/$local_cache" ]] ||
           ! git_read check-ignore -q -- "$local_cache" ||
           [[ -n $(git_read ls-files -- "$local_cache/") ]]; then
            printf 'Каталог кэша должен быть вне отслеживаемых путей Git.\n' >&2
            exit 2
        fi
    fi
    shift 2
fi
archive=false
if [[ ${1-} == --для-архива ]]; then
    archive=true
    shift
fi
unix_default=false
if [[ ${1-} == --основной-unix || ${1-} == --unix-default ]]; then
    [[ $(uname -m) == arm64 ]] || { printf 'Основной Unix-режим требует macOS ARM64.\n' >&2; exit 2; }
    unix_default=true
    shift
fi
codex=
model_catalog=
if [[ ${1-} == --агент-codex ]]; then
    [[ $# -ge 4 && $unix_default == true && $2 == /* && -x $2 && $3 == /* && -f $3 ]] || путь_нужен
    codex=$2
    model_catalog=$3
    shift 3
fi
change_worktree=
if [[ ${1-} == --дерево-изменений || ${1-} == --change-worktree ]]; then
    [[ $# == 3 && -n $codex && $2 == /* && -d $2 ]] || путь_нужен
    change_worktree=$(cd -P "$2" && pwd)
    shift 2
fi
[[ $# == 1 && $1 == /*.app ]] || путь_нужен
if $archive && [[ -n $codex ]]; then
    printf '%s\n' 'Архив не должен содержать локальный профиль Codex.' >&2
    exit 2
fi
destination=$1
parent=$(cd -P "$(dirname "$destination")" && pwd)
destination="$parent/$(basename "$destination")"
if [[ -e $destination || -L $destination ]]; then
    printf 'Путь пакета занят: %s\n' "$destination" >&2
    exit 2
fi

проверить_среду
# Резерв для фоновой сборки рядом с установленным пакетом и кэшем SwiftPM.
if [[ $cache == "$root/$mac/.build/кэш-сборки-редактора" ]]; then
    available=$(/bin/df -Pk "$cache" | /usr/bin/awk "NR == 2 { print \$4 }")
    if [[ ! $available =~ ^[0-9]+$ ]] || (( available < 524288 )); then
        printf "Для фоновой сборки редактора нужно не менее 512 МиБ свободного места. Доступно %s КиБ.\n" "$available" >&2
        exit 2
    fi
fi
work=$(/usr/bin/mktemp -d "$parent/.fum-editor-build.XXXXXXXX")
cleanup() {
    /bin/rm -rf -- "$work"
}
trap cleanup EXIT
sources="$work/sources"
stage="$work/FUMA.app"
contents="$stage/Contents"
mkdir -p "$sources" "$contents/MacOS" "$contents/Resources"

extract_revision() {
    local directory=$1
    shift
    # tar может завершиться до последнего блока заполнения Git. Дочитываем
    # канал до EOF только после успешной распаковки, сохраняя pipefail.
    git_read archive --format=tar "$revision" -- "$@" | {
        /usr/bin/tar -xf - -C "$directory" && /bin/cat >/dev/null
    }
}
extract_revision "$sources" "${sources_to_build[@]}"
extract_revision "$contents/Resources" "${resources[@]}"
for plan in "${resource_plans[@]}"; do
    graph=${plan##*/}
    (cd "$contents/Resources" && "$root/.build/debug/fum-konstruktor" развернуть-исходник "$plan" --без-вм) > "$contents/Resources/${graph%.fuma}.json"
done
if [[ -f "$sources/$font_metrics_source" ]]; then
    mkdir -p "$contents/Resources/$(dirname "$font_metrics_resource")"
    cp "$sources/$font_metrics_source" "$contents/Resources/$font_metrics_resource"
else
    extract_revision "$contents/Resources" "$font_metrics_resource"
fi
[[ -f "$contents/Resources/$font_metrics_resource" && ! -L "$contents/Resources/$font_metrics_resource" ]]
for path in "${resources[@]}"; do
    [[ -f "$contents/Resources/$path" && ! -L "$contents/Resources/$path" ]]
done

url_resource="$contents/Resources/$url_graph"
mkdir -p "$url_resource"
"$node_bin" "$sources/$url_graph/адрес.mjs" > "$url_resource/адрес.json"

build_sources=$sources
scratch=$sources/$mac/.build
if [[ -n $cache ]]; then
    # macOS держит блокировку до закрытия последней копии дескриптора.
    # Освобождение не зависит от очистки временного каталога в EXIT.
    exec 9<"$cache"
    if ! /usr/bin/lockf -t 0 9 || [[ -e "$cache/.fum-editor-build-lock" || -L "$cache/.fum-editor-build-lock" ]]; then
        printf 'Не удалось занять каталог кэша сборки: %s\n' "$cache" >&2
        exit 2
    fi
    build_sources="$cache/исходники-редактора"
    scratch="$cache/swiftpm-редактор"
    [[ ! -L $build_sources && ! -L $scratch ]] || exit 2
    mkdir -p "$build_sources" "$scratch"
    # Сравниваем байты, поскольку git archive меняет дату всех путей вместе.
    # Без -t rsync сохраняет отметки времени неизменившихся файлов.
    /usr/bin/rsync -rlpc --delete -- "$sources/" "$build_sources/"
fi
# Сверяем ресурс SwiftPM с выпуском из того же архивного снимка.
for rule in тип-бинарной-операции допуск-операндов тип-ветвей; do
    (cd "$sources" && "$root/.build/debug/fum-konstruktor" сверить-ресурс "fuma/packages/типизация/$rule.fuma" \
        "Прототипы/память-структурирующих-операторов/Sources/FUMStructuringOperatorMemoryProbe/$rule.fuma")
done
build=(/usr/bin/xcrun swift build --package-path "$build_sources/$mac" --scratch-path "$scratch" --jobs 3)
if $archive; then
    build+=(-c release -debug-info-format none -Xswiftc -file-prefix-map -Xswiftc "$build_sources=/FUMA")
fi
"${build[@]}" --product fum-text-window -Xswiftc -warnings-as-errors >&2
products=$("${build[@]}" --show-bin-path)
cp "$products/fum-text-window" "$contents/MacOS/fum-text-window"
if [[ $(uname -m) == arm64 ]]; then
    minimum=$(/usr/bin/plutil -extract LSMinimumSystemVersion raw "$sources/$mac/Xcode/FUM-Text-Editor-Info.plist")
    MACOSX_DEPLOYMENT_TARGET="$minimum" FUMA_A64_GRAPH_FORMS= FUMA_A64_OUTPUT="$work/unix-replay" \
        /bin/bash "$sources/$arm/проверить.sh" --собрать-повтор-ввода-unix \
        "$contents/MacOS/fum-replay-input"
    /usr/bin/codesign --force --sign - "$contents/MacOS/fum-replay-input"
fi
/usr/bin/ditto "$products/FUMStructuringOperatorMemory_FUMStructuringOperatorMemory.bundle" \
    "$contents/Resources/FUMStructuringOperatorMemory_FUMStructuringOperatorMemory.bundle"
cp "$sources/$mac/Xcode/FUM-Text-Editor-Info.plist" "$contents/Info.plist"
if $unix_default; then
    /usr/bin/plutil -insert FUMADefaultEditorRuntime -string unix "$contents/Info.plist"
fi
if [[ -n $codex ]]; then
    cp "$model_catalog" "$contents/Resources/Профиль-Codex.json"
    codex_version=$(/usr/bin/xcrun swift run --package-path "$sources/Прототипы/чистый-модельный-шаг" \
        --scratch-path "$work/profile-build" --jobs 3 FUMModelStepProbe codex-profile \
        "$codex" "$contents/Resources/Профиль-Codex.json")
    /usr/bin/plutil -insert FUMACodexExecutable -string "$codex" "$contents/Info.plist"
    /usr/bin/plutil -insert FUMACodexVersion -string "$codex_version" "$contents/Info.plist"
    if [[ -n $change_worktree ]]; then
        /usr/bin/plutil -insert FUMAChangeWorktree -string "$change_worktree" "$contents/Info.plist"
    fi
fi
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
