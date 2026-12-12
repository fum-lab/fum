#!/bin/bash
set -euo pipefail

[[ $# == 3 && $1 == /* && $2 == /* && ! -e $2 && ! -L $2 ]] || exit 2
probe=$1
output=$2
mode=$3
here=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
repo=$(cd -- "$here/../../.." && pwd -P)
unicode="$repo/fuma/packages/правила-unicode"
backends="$repo/fuma/packages/три-исполнителя"
arm="$here/ARM64/проверить.sh"
host=$(uname -s)
architecture=$(uname -m)
if [[ $architecture == aarch64 ]]; then architecture=arm64; fi
case $mode in
    полный) [[ $host == Darwin && $architecture == arm64 && -x $probe && -x ${FUMA_LLD:-} ]] || exit 2 ;;
    unix) [[ $architecture == arm64 || $architecture == x86_64 ]] || exit 2 ;;
    *) exit 2 ;;
esac
mkdir -- "$output"
revision=$(git -C "$repo" rev-parse HEAD)
(
    cd "$repo"
    shasum -a 256 Приложения/FUMA/Симуляторы/проверить-рантайм.sh \
        Приложения/FUMA/Симуляторы/ARM64/рецепты-страницы.json \
        Приложения/FUMA/Симуляторы/ARM64/{проверить-переход-листа-unix.sh,выпустить-переход-листа-a64.jq} \
        fuma/packages/текстовый-буфер/{листы-и-холст,эталоны-листов}.json \
        fuma/packages/три-исполнителя/входы.json \
        fuma/packages/правила-unicode/{выбрать-кадр-входы,нормализация-гость-входы}.json
) > "$output/входы.sha256"
{
    uname -srm
    jq --version
    node --version
    if [[ $mode == полный ]]; then
        swift --version
        "${FUMA_LLVM_BIN:-/opt/homebrew/opt/llvm/bin}/clang" --version
        "$FUMA_LLD" --version
        "${FUMA_QEMU_RISCV64:-/opt/homebrew/bin/qemu-system-riscv64}" --version
    fi
} > "$output/инструменты.txt"
: > "$output/этапы.jsonl"
overall=0

stage() {
    local name=$1 platform=$2 result=0 seconds digest
    shift 2
    /usr/bin/time -p -o "$output/$name.time" "$@" > "$output/$name.stdout" 2> "$output/$name.stderr" || result=$?
    seconds=$(awk '$1 == "real" {print $2}' "$output/$name.time")
    digest=$(shasum -a 256 < "$output/$name.stdout")
    jq -cn --arg name "$name" --arg platform "$platform" --arg sha "${digest%% *}" \
        --argjson status "$result" --argjson seconds "$seconds" '
        {"этап":$name,"платформа":$platform,"кодВыхода":$status,"секунды":$seconds,"выводSHA256":$sha}
    ' >> "$output/этапы.jsonl"
    if [[ $result != 0 ]]; then
        overall=1
        printf '%s: код %s, журнал %s\n' "$name" "$result" "$output/$name.stderr" >&2
        return 1
    fi
}

skipped() {
    jq -cn --arg name "$1" --arg platform "$2" --arg reason "$3" '
        {"этап":$name,"платформа":$platform,"пропуск":$reason}
    ' >> "$output/этапы.jsonl"
}

if [[ $host == Darwin && $architecture == arm64 ]]; then
    stage unix-sheet-transition "$host/$architecture" bash "$here/ARM64/проверить-переход-листа-unix.sh" \
        "$output/unix-sheet-transition" || :
else
    skipped unix-sheet-transition "$host/$architecture" 'Проверка машинного перехода требует macOS ARM64'
fi

if [[ $mode == полный ]]; then
    stage portable-image Apple-VM+QEMU bash "$backends/проверить-переносимый-образ.sh" \
        "$probe" "$output/portable-image" || :
    export FUMA_PORTABLE_IMAGE="$output/portable-image"
    if stage portable-page-recipes "$host/$architecture" bash "$backends/найти-ресурс-образа.sh" \
        "$FUMA_PORTABLE_IMAGE" рецепты-страниц; then
        FUMA_PAGE_PROFILE=$(cat "$output/portable-page-recipes.stdout")
    else
        FUMA_PAGE_PROFILE="$output/недоступный-профиль-страниц"
    fi
    export FUMA_PAGE_PROFILE
    stage unix-unicode "$host/$architecture" bash "$unicode/проверить-unix.sh" "$architecture" "$output/unix" || :
    stage unix-image "$host/$architecture" bash "$here/ARM64/проверить-образ-unix.sh" \
        "$FUMA_PORTABLE_IMAGE" "$architecture" "$output/unix-image" || :
    rosetta=false
    if /usr/bin/arch -x86_64 /usr/bin/true; then
        rosetta=true
        stage unix-unicode-rosetta Darwin/x86_64-Rosetta bash "$unicode/проверить-unix.sh" \
            x86_64 "$output/unix-rosetta" || :
        stage unix-image-rosetta Darwin/x86_64-Rosetta bash "$here/ARM64/проверить-образ-unix.sh" \
            "$FUMA_PORTABLE_IMAGE" x86_64 "$output/unix-image-rosetta" || :
    else
        skipped unix-unicode-rosetta Darwin/x86_64-Rosetta 'Rosetta недоступна на хосте'
        skipped unix-image-rosetta Darwin/x86_64-Rosetta 'Rosetta недоступна на хосте'
    fi
    mkdir "$output/vz"
    export FUMA_A64_OUTPUT="$output/vz"
    unset FUMA_A64_GRAPH_PROBE
    if stage ram Apple-VM bash "$arm" --vz-дерево-устройств --квитанция-ram; then
        cp "$output/ram.stdout" "$output/vz/ram.json"
        pages_ok=true
        for address in 4120 8280; do
            if stage "vz-$address" Apple-VM bash "$arm" --vz-подкачка-или-пересчёт \
                --окно-fumos "$output/vz/ram.json" --квитанция --адрес-результата "$address"; then
                cp "$output/vz-$address.stdout" "$output/vz/receipt-$address.json"
            else
                pages_ok=false
            fi
        done
    else
        pages_ok=false
        skipped vz-pages Apple-VM 'Нет квитанции RAM'
    fi
    if stage rv-pages QEMU-RV64 bash "$backends/RISC-V/сверить.sh" --страницы "$output/rv-pages" && $pages_ok; then
        stage page-parity Unix+Apple-VM+QEMU bash "$here/ARM64/проверить-страницу-unix.sh" "$probe" \
            --сверить-порядок "$output/rv-pages" "$output/vz" || :
        if $rosetta; then
            package="$repo/Прототипы/память-структурирующих-операторов"
            build=(swift build --package-path "$package" --arch x86_64 --scratch-path "$output/rosetta-build")
            if stage rosetta-probe Darwin/x86_64-Rosetta "${build[@]}" --jobs 4 --product FUMStructuringOperatorMemoryProbe; then
                rosetta_probe=$("${build[@]}" --show-bin-path)/FUMStructuringOperatorMemoryProbe
                stage page-parity-rosetta Rosetta+Apple-VM+QEMU \
                    /usr/bin/arch -x86_64 /bin/bash "$here/ARM64/проверить-страницу-unix.sh" \
                    "$rosetta_probe" --сверить-порядок "$output/rv-pages" "$output/vz" || :
            else
                skipped page-parity-rosetta Rosetta+Apple-VM+QEMU 'Не собрана проба x86-64'
            fi
        else
            skipped page-parity-rosetta Rosetta+Apple-VM+QEMU 'Rosetta недоступна на хосте'
        fi
    else
        skipped page-parity Unix+Apple-VM+QEMU 'Один из гостевых прогонов страниц не прошёл'
        skipped page-parity-rosetta Rosetta+Apple-VM+QEMU 'Один из гостевых прогонов страниц не прошёл'
    fi
    stage vz-unicode-journal Apple-VM bash "$arm" --vz-ucd-журнал || :
    FUMA_RV64_OUTPUT="$output" stage rv-unicode QEMU-RV64 bash "$backends/RISC-V/проверить-выбор-кадра-ucd.sh" --журнал || :
    if stage linux-rv64 Linux/RV64 bash "$here/Linux-RV64/проверить-ucd.sh" "$output/linux"; then
        if [[ -d "$output/portable-image" ]]; then
            stage linux-rv64-image Linux/RV64 bash "$here/Linux-RV64/проверить-образ.sh" \
                "$output/portable-image" "$output/linux/Image" "$output/linux-rv64-image" || :
        else
            skipped linux-rv64-image Linux/RV64 'Нет восстановленной страницы переносимого образа'
        fi
        if [[ -d "$output/rv-pages/входы-страниц" ]]; then
            stage linux-rv64-pages Linux/RV64 bash "$here/Linux-RV64/проверить-страницы.sh" \
                "$output/rv-pages" "$output/linux/Image" "$output/linux-rv64-pages" || :
        else
            skipped linux-rv64-pages Linux/RV64 'Нет общих входов страниц RV64'
        fi
    else
        skipped linux-rv64-image Linux/RV64 'Нет проверенного ядра Linux'
        skipped linux-rv64-pages Linux/RV64 'Нет проверенного ядра Linux'
    fi
    stage linux-rv64-tamper Linux/RV64 bash "$here/Linux-RV64/проверить-ucd.sh" "$output/linux-tamper" --подмена-журнала || :
    if [[ -n ${FUMA_X86_KERNEL_PATH:-} ]]; then
        if stage linux-x86_64 Linux/x86_64-QEMU bash "$here/Ubuntu-x86_64/проверить-ucd-qemu.sh" "$output/linux-x86_64"; then
            if [[ -d "$output/portable-image" ]]; then
                stage linux-x86_64-image Linux/x86_64-QEMU bash "$here/Linux-RV64/проверить-образ.sh" \
                    "$output/portable-image" "$output/linux-x86_64/linux" "$output/linux-x86_64-image" x86_64 || :
            else
                skipped linux-x86_64-image Linux/x86_64-QEMU 'Нет восстановленной страницы переносимого образа'
            fi
            if [[ -d "$output/rv-pages/входы-страниц" ]]; then
                stage linux-x86_64-pages Linux/x86_64-QEMU bash "$here/Linux-RV64/проверить-страницы.sh" \
                    "$output/rv-pages" "$output/linux-x86_64/linux" "$output/linux-x86_64-pages" x86_64 || :
            else
                skipped linux-x86_64-pages Linux/x86_64-QEMU 'Нет общих входов страниц RV64'
            fi
        else
            skipped linux-x86_64-image Linux/x86_64-QEMU 'Нет проверенного ядра Linux'
            skipped linux-x86_64-pages Linux/x86_64-QEMU 'Нет проверенного ядра Linux'
        fi
        stage linux-x86_64-tamper Linux/x86_64-QEMU bash "$here/Ubuntu-x86_64/проверить-ucd-qemu.sh" \
            "$output/linux-x86_64-tamper" --подмена-журнала || :
    else
        skipped linux-x86_64 Linux/x86_64 'Укажите ядро FUMA_X86_KERNEL_PATH или запустите режим unix на целевом Linux'
        skipped linux-x86_64-tamper Linux/x86_64 'Укажите ядро FUMA_X86_KERNEL_PATH'
        skipped linux-x86_64-pages Linux/x86_64 'Укажите ядро FUMA_X86_KERNEL_PATH'
        skipped linux-x86_64-image Linux/x86_64 'Укажите ядро FUMA_X86_KERNEL_PATH'
    fi
else
    stage unix-unicode "$host/$architecture" bash "$unicode/проверить-unix.sh" "$architecture" "$output/unix" || :
fi
jq -s --arg revision "$revision" --arg mode "$mode" --arg host "$host/$architecture" '
    {"схема":"fum.приёмка-рантайма.1","коммит":$revision,"режим":$mode,"хост":$host,"этапы":.}
' "$output/этапы.jsonl" > "$output/квитанция.json"
jq -r '."этапы"[] | [."этап", ."платформа", (."пропуск" // (."кодВыхода" | tostring))] | @tsv' "$output/квитанция.json"
exit "$overall"
