#!/bin/bash
set -euo pipefail
umask 077
dir=$(cd "$(dirname "$0")" && pwd -P)
arm="$dir/../../Симуляторы/ARM64"
repo=$(cd "$dir/../../../.." && pwd -P)
model="$repo/Прототипы/чистый-модельный-шаг/Sources/FUMPureModelStep"
contract=("$model/ModelStepContract.swift" "$model/CodexCLIContinuation.swift" "$model/LMStudioModelOnlyAdapter.swift" "$repo/Приложения/FUMA/macOS/Sources/FUMTextWindow/ИнструкцияХолста.swift")
out=${1:?Каталог проверки libtorrent}
llvm=${FUMA_LLVM_BIN:-/opt/homebrew/opt/llvm/bin}
video="$out/download/squirrel_202601/Squirrel.mp4"
echo "4ae193dddad20d32c5181bed7f71a64d68b46eb2  $video" | shasum -c -
stage=$(mktemp -d "$out/show.XXXXXXXX")
app="$stage/FUMA.app"
mkdir -p "$app/Contents/"{MacOS,Resources}
probe=${FUMA_A64_GRAPH_PROBE:-"$repo/Прототипы/память-структурирующих-операторов/.build/debug/FUMStructuringOperatorMemoryProbe"}
graph="$repo/fuma/packages/видеопереход/определение.json"
test -x "$probe"
for ((i=0;i<12;i++)); do
    next=$(printf '{"число":12,"номер":%d}' "$i" |
        "$probe" исполнить --определение "$graph" --вход текст |
        jq -er '."результат"."значение"|fromjson|."следующий"')
    test "$next" = "$(((i+1)%12))"
    printf '.byte %d\n' "$next"
done > "$stage/frames.inc"
xcrun swiftc -parse-as-library -swift-version 6 -strict-concurrency=complete -warnings-as-errors "$dir/ИмпортКадров.swift" -o "$stage/import"
# Два младших бита задают формат, далее признаки заголовка и целостности.
modules=$(dirname "$probe")
operators="$repo/fuma/packages/обратная-связь"
compile_decision() {
    bash "$repo/Приложения/FUMA/Операторы/Лингвистика/Транслитерация-строки/скомпилировать.sh" \
        "$modules" "$stage/$1" "$operators/$2.json"
}
check_decision() {
    local actual compiled
    actual=$("$probe" исполнить --определение "$operators/$2.json" --вход текст <<< "$3" | jq -er '."результат"."значение"')
    compiled=$(jq -cn --arg data "$3" '[$data]' | "$stage/$1/граф" | jq -er '.[0]')
    [[ $actual == "$compiled" && $actual == "$4" ]] || { echo "$2 $3: $actual / $compiled, ожидалось $4" >&2; exit 1; }
    printf "$5" "$actual"
}
compile_decision admission допуск-снимка-редактора
compile_decision recovery продолжение-поиска-снимка
expected=(0 0 0 0 0 0 0 0 0 0 0 0 1 1 2 0)
for ((i=0;i<16;i++)); do
    data="[$((i&3)),$(((i>>2)&1)),$(((i>>3)&1))]"
    check_decision admission допуск-снимка-редактора "$data" "${expected[i]}" '.byte %d\n'
done > "$stage/admission.inc"
echo '.LmediaRecovery:' >> "$stage/admission.inc"
expected=(0 2 1 1)
for ((i=0;i<4;i++)); do
    check_decision recovery продолжение-поиска-снимка "[$((i&1)),$(((i>>1)&1))]" "${expected[i]}" '.byte %d\n'
done >> "$stage/admission.inc"
byte_table() {
    local name=$1 graph_name=$2 label=$3 expected=$4 count=${5:-256} i=0 data
    compile_decision "$name" "$graph_name"
    jq -cn --argjson count "$count" 'range($count) | if $count == 256 then [.] else [.%256, (./256|floor)] end' > "$stage/$name.inputs"
    jq -Rsc 'split("\n")[:-1]' "$stage/$name.inputs" | "$stage/$name/граф" | jq -er '.[]' > "$stage/$name.swift.values"
    while IFS= read -r data; do
        echo "$((expected))"
        i=$((i+1))
        "$probe" исполнить --определение "$operators/$graph_name.json" --вход текст <<< "$data" |
            jq -er '."результат"."значение"' >> "$stage/$name.fuma.values"
    done < "$stage/$name.inputs" > "$stage/$name.expected"
    test "$i" = "$count"
    cmp "$stage/$name.expected" "$stage/$name.swift.values"
    cmp "$stage/$name.expected" "$stage/$name.fuma.values"
    echo "$label:" >> "$stage/admission.inc"
    sed 's/^/.byte /' "$stage/$name.fuma.values" >> "$stage/admission.inc"
}
compile_decision mirror согласование-копий-листа
echo '.LmediaMirror:' >> "$stage/admission.inc"
expected=(1 0 1 1)
for ((i=0;i<4;i++)); do
    check_decision mirror согласование-копий-листа "[$((i&1)),$(((i>>1)&1))]" "${expected[i]}" '.byte %d\n'
done >> "$stage/admission.inc"
byte_table enter действие-возврата .LmediaReturnAction 'i%256==0 ? 1 : (i%256==1 ? 2+i/256 : 0)' 512
byte_table tick такт-видеоперехода .LmediaTick 'i==0 ? 2 : (i==1 ? 1 : 0)'
byte_table page позиция-страницы-ввода .LmediaInputNext '(i+1)%256'
byte_table frame допуск-кадра-снимка .LmediaFrameAdmission 'i<12'
byte_table resume продолжить-кадр-снимка .LmediaResumeFrame 'i<256 ? 0 : i-256' 512
{
    echo '.balign 8'
    echo '.LmediaMovieDigest:'
    shasum -a 256 "$video" | awk '{for(i=1;i<=64;i+=2) print ".byte 0x" substr($1,i,2)}'
} >> "$stage/admission.inc"
scratch=$stage
output=$stage
source_dir="$arm"
llvm_bin="$llvm"
eval "$(sed -n '/^build_editor_ucd() {/,/^}/p; /^assemble_editor_graphemes() {/,/^}/p' "$arm/проверить.sh")"
graphs=${FUMA_EDITOR_GRAPHS:?Каталог графов живого сеанса}
mkdir "$stage/canvas"
cp "$graphs/"{transition.s,transition.bin} "$stage/"
xcrun swiftc -parse-as-library -swift-version 6 -warnings-as-errors -D FUMA_MEDIA_EDITOR "$arm/ПодготовкаШрифта.swift" -o "$stage/font"
"$stage/font" "$repo/Приложения/FUMA/Операторы/Шрифт/Ресурсы/Canada1500-Regular.ttf" "$stage/font.bin"
cp "$graphs/canvas/transition.bin" "$stage/canvas/"
cp "$graphs/seed.raw" "$app/Contents/Resources/seed.raw"
case ${FUMA_MEDIA_CRC:-auto} in
    auto) crc_flag=-DFUMA_MEDIA_CRC_AUTO ;;
    hardware) crc_flag=-DFUMA_MEDIA_CRC_REQUIRED ;;
    software) crc_flag=-DFUMA_MEDIA_CRC_SOFTWARE ;;
    *) echo 'FUMA_MEDIA_CRC допускает auto, hardware или software' >&2; exit 1 ;;
esac
assemble_editor_graphemes media "$stage" "$crc_flag" -DFUMA_MEDIA_EDITOR "-DFUMA_MEDIA_ADMISSION=\"$stage/admission.inc\"" "-DFUMA_MEDIA_TABLE=\"$stage/frames.inc\"" "-DFUMA_EDITOR_MP4=\"$video\"" \
    -DFUMA_VZ -DFUMA_VZ_PCI -DFUMA_EXPECTED_PCI=0x1042 -DFUMA_VZ_BLOCK -DFUMA_A64_INPUT_LF \
    -DFUMA_EXPECTED=11 -DFUMA_VZ_WRITE -DFUMA_A64_SHEET_JOURNAL -DFUMA_A64_HID_JOURNAL \
    -DFUMA_A64_HID_CHORD_JOURNAL -DFUMA_A64_SHEET_CHORD -DFUMA_A64_MIXED_JOURNAL \
    -DFUMA_A64_CANVAS_JOURNAL -DFUMA_VZ_GPU -DFUMA_A64_SHEET_DISPLAY -DFUMA_A64_SHEET_PIXELS \
    -DFUMA_GPU_CAPSETS=0 -DFUMA_GPU_DISPLAY_WIDTH=640 -DFUMA_GPU_RESOURCE_FORMAT=2 \
    "-DFUMA_A64_SHEET_CODE=\"$scratch/transition.s\"" "-DFUMA_GRAPH_MACHINE=\"$scratch/transition.bin\"" \
    "-DFUMA_A64_CANVAS_MACHINE=\"$scratch/canvas/transition.bin\"" "-DFUMA_A64_SHEET_FONT=\"$scratch/font.bin\""
cp "$stage/media.Image" "$app/Contents/Resources/FUMOS.Image"
if [[ ${FUMA_COMPARE_VIDEO:-0} == 1 ]]; then
    "$stage/import" "$video" "$stage/reference.raw"
    "$stage/import" "$video" "$stage/hardware.raw" --hardware
    cmp "$stage/reference.raw" "$stage/hardware.raw"
fi
cp "$stage/import" "$app/Contents/MacOS/import"
compile_decision reserve резерв-редактора
# Все восемь входов решения FUMA вычисляются при сборке.
table="$stage/Резерв.swift"
echo '// Сгенерировано из резерв-редактора.json. Не редактировать.' > "$table"
echo 'let выдачаРедактора: [UInt64] = [' >> "$table"
for ((i=0;i<8;i++)); do
    data="[$((i&1)),$(((i>>1)&1)),$(((i>>2)&1))]"
    check_decision reserve резерв-редактора "$data" "$((i==0 ? 0 : 67108864))" '    %s,\n' >> "$table"
done
echo ']' >> "$table"
echo 'let следующаяПозицияВвода: [UInt8] = [' >> "$table"
sed 's/$/,/' "$stage/page.swift.values" >> "$table"
echo ']' >> "$table"
compile_decision call переход-вызова-холста
echo '// Сгенерировано из переход-вызова-холста.json.' >> "$table"
echo 'let переходВызоваХолста: [UInt8] = [' >> "$table"
for ((i=0;i<8;i++)); do
    data="[$((i&1)),$(((i>>1)&1)),$(((i>>2)&1))]"
    check_decision call переход-вызова-холста "$data" "$((i==0 ? 1 : i==5 ? 2 : 0))" '    %s,\n' >> "$table"
done
echo ']' >> "$table"
compile_decision history история-внешнего-вызова
echo '// Сгенерировано из история-внешнего-вызова.json.' >> "$table"
echo 'let историяВнешнегоВызова: [UInt8] = [' >> "$table"
expected=(0 1 4 4  1 4 2 4  2 4 4 3  3 4 4 4)
for ((i=0;i<16;i++)); do
    data="[$((i/4)),$((i%4))]"
    check_decision history история-внешнего-вызова "$data" "${expected[i]}" '    %s,\n' >> "$table"
done
echo ']' >> "$table"
compile_decision sheet выбор-ввода-холста
echo '// Сгенерировано из выбор-ввода-холста.json.' >> "$table"
echo 'let выборВводаХолста: [UInt8] = [' >> "$table"
expected=(0 0 0 0 0 1 2 0 0 0 0 0 0 3 2 0)
for ((i=0;i<16;i++)); do
    data="[$((i&3)),$(((i>>2)&1)),$(((i>>3)&1))]"
    check_decision sheet выбор-ввода-холста "$data" "${expected[i]}" '    %s,\n' >> "$table"
done
echo ']' >> "$table"
compile_decision intent расчётная-граница-ввода
echo 'let расчётГраницыВвода: [UInt8] = [' >> "$table"
for ((i=0;i<32;i++)); do
    data="[$((i&1)),$(((i>>1)&1)),$(((i>>2)&1)),$(((i>>3)&1)),$(((i>>4)&1))]"
    check_decision intent расчётная-граница-ввода "$data" "$((i == 6))" '    %s,\n' >> "$table"
done
echo ']' >> "$table"
compile_decision input восстановить-ввод
echo '// Сгенерировано из восстановить-ввод.json.' >> "$table"
echo 'let решениеВвода: [UInt8] = [' >> "$table"
expected=(0 0 0 2 1 1 0 0)
for ((i=0;i<8;i++)); do
    data="[$((i&1)),$(((i>>1)&1)),$(((i>>2)&1))]"
    check_decision input восстановить-ввод "$data" "${expected[i]}" '    %s,\n' >> "$table"
done
echo ']' >> "$table"
xcrun swiftc -parse-as-library -swift-version 6 -strict-concurrency=complete -warnings-as-errors \
    -D FUMA_MEDIA_WINDOW "${contract[@]}" "$table" "$arm/../VZ/Машина.swift" "$dir/КомпозицияMetal.swift" "$dir/ДискРедактора.swift" "$dir/ВидеоFUMOS.swift" -o "$app/Contents/MacOS/FUMA"
plutil -create xml1 "$app/Contents/Info.plist"
plutil -insert CFBundleExecutable -string FUMA "$app/Contents/Info.plist"
plutil -insert CFBundleName -string FUMA "$app/Contents/Info.plist"
plutil -insert CFBundlePackageType -string APPL "$app/Contents/Info.plist"
plutil -insert CFBundleIdentifier -string org.fum-lab.fuma.vz.video "$app/Contents/Info.plist"
if [[ -n ${FUMA_CODEX_EXECUTABLE:-} || -n ${FUMA_CODEX_CATALOG:-} ]]; then
    cli=${FUMA_CODEX_EXECUTABLE:?Нужен путь к Codex CLI}
    catalog=${FUMA_CODEX_CATALOG:?Нужен профиль Codex}
    [[ $cli == /* && -x $cli && $catalog == /* && -f $catalog ]] || exit 2
    cp "$catalog" "$app/Contents/Resources/Профиль-Codex.json"
    version=$(xcrun swift run --package-path "$repo/Прототипы/чистый-модельный-шаг" \
        --scratch-path "$stage/profile-build" --jobs 3 FUMModelStepProbe codex-profile \
        "$cli" "$app/Contents/Resources/Профиль-Codex.json")
    plutil -insert FUMACodexExecutable -string "$cli" "$app/Contents/Info.plist"
    plutil -insert FUMACodexVersion -string "$version" "$app/Contents/Info.plist"
fi
codesign --force --sign - --entitlements "$arm/../vz.plist" "$app"
codesign --verify --strict "$app"
if [[ ${FUMA_CHECK_SNAPSHOTS:-0} == 1 ]]; then
    mkdir "$stage/snapshots"
    cp "$app/Contents/Resources/seed.raw" "$stage/snapshots/live.raw"
    xcrun swiftc -parse-as-library -swift-version 6 -strict-concurrency=complete -warnings-as-errors \
        -D FUMA_MEDIA_WINDOW "${contract[@]}" "$table" "$arm/../VZ/Машина.swift" "$dir/КомпозицияMetal.swift" "$dir/ДискРедактора.swift" \
        "$dir/ПроверкаСнимков.swift" -o "$stage/check"
    codesign --sign - --entitlements "$arm/../vz.plist" "$stage/check"
    "$stage/check" "$stage/snapshots" "$app/Contents"
fi
echo "$app"
if [[ ${FUMA_BUILD_ONLY:-0} != 1 ]]; then open "$app"; fi
