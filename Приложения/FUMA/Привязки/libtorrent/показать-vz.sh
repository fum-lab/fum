#!/bin/bash
set -euo pipefail
umask 077
# Сборочные эксперименты не должны писать в рабочую память приложения.
unset FUMA_FUM_INBOX FUMA_FUM_GIT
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
graph_source() {
    local stem=$1 candidate selected=
    for candidate in "$stem.fuma" "$stem.json"; do
        if [[ -e $candidate || -L $candidate ]]; then
            [[ -f $candidate && ! -L $candidate && -z $selected ]] || {
                echo "Неоднозначный или недопустимый исходник $stem" >&2
                return 1
            }
            selected=$candidate
        fi
    done
    [[ -n $selected ]] || { echo "Нет исходника $stem" >&2; return 1; }
    printf '%s\n' "$selected"
}
graph=$(graph_source "$repo/fuma/packages/видеопереход/определение")
test -x "$probe"
modules=$(dirname "$probe")
translator="$repo/Приложения/FUMA/Операторы/Лингвистика/Транслитерация-строки/скомпилировать.sh"
bash "$translator" "$modules" "$stage/movie" "$graph" "$dir/СверкаГрафа.swift"
for ((i=0;i<12;i++)); do
    next=$(printf '{"число":12,"номер":%d}' "$i" |
        "$stage/movie/граф" "$graph" кадр)
    test "$next" = "$(((i+1)%12))"
    printf '.byte %d\n' "$next"
done > "$stage/frames.inc"
xcrun swiftc -parse-as-library -swift-version 6 -strict-concurrency=complete -warnings-as-errors "$dir/ИмпортКадров.swift" -o "$stage/import"
# Два младших бита задают формат, далее признаки заголовка и целостности.
operators="$repo/fuma/packages/обратная-связь"
compile_decision() {
    local source
    source=$(graph_source "$operators/$2")
    cp "$source" "$stage/$1.fuma"
    bash "$translator" "$modules" "$stage/$1" "$stage/$1.fuma" "$dir/СверкаГрафа.swift"
}
check_decision() {
    local actual
    actual=$("$stage/$1/граф" "$stage/$1.fuma" <<< "$3")
    [[ $actual == "$4" ]] || { echo "$2 $3: $actual, ожидалось $4" >&2; exit 1; }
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
    local name=$1 graph_name=$2 label=$3 expected=$4 count=${5:-256} i=0
    compile_decision "$name" "$graph_name"
    for ((i=0;i<count;i++)); do
        if [[ $count == 256 ]]; then printf '[%d]\n' "$i"
        else printf '[%d,%d]\n' "$((i%256))" "$((i/256))"; fi
    done > "$stage/$name.inputs"
    "$stage/$name/граф" "$stage/$name.fuma" < "$stage/$name.inputs" > "$stage/$name.fuma.values"
    for ((i=0;i<count;i++)); do echo "$((expected))"; done > "$stage/$name.expected"
    cmp "$stage/$name.expected" "$stage/$name.fuma.values"
    if [[ -z $label ]]; then return 0; fi
    echo "$label:" >> "$stage/admission.inc"
    sed 's/^/.byte /' "$stage/$name.fuma.values" >> "$stage/admission.inc"
}
# Биты 0, 1, 2 — версия, отметка единого диска, отметка прежнего журнала.
byte_table boundary граница-версии-журнала '' 'i==5 ? 7 : i==2 ? 6 : (i==1 || i==8 || i==10 || i==11) ? 3 : (i==3 || i==4) ? 1 : 0'
# Признаки входа — единый диск и уже записанная опора.
compile_decision packet пакет-записи-журнала
for ((i=0;i<1024;i++)); do
    printf '[%d,%d]\n' "$((i%256))" "$((i/256))"
done > "$stage/packet.inputs"
"$stage/packet/граф" "$stage/packet.fuma" пакет < "$stage/packet.inputs" > "$stage/packet.values"
for ((i=0;i<1024;i++)); do
    case $((i%256)) in
        1) if ((i&256)); then echo '[7,1]'; else echo '[1]'; fi ;;
        2) if ((i&512)); then echo '[2,5]'; else echo '[6,2,5]'; fi ;;
        3|4) echo "[$((i%256))]" ;;
        8|10|11) if ((i&256)); then echo "[$((i%256))]"; else echo '[]'; fi ;;
        *) echo '[]' ;;
    esac
done > "$stage/packet.expected"
cmp "$stage/packet.expected" "$stage/packet.values"
compile_decision prepared допуск-подготовки-холста
# Восстановление, тип отметки, сумма цепи, позиция в журнале.
for ((i=0;i<16;i++)); do
    data="[$((i&1)),$(((i>>1)&1)),$(((i>>2)&1)),$(((i>>3)&1))]"
    check_decision prepared допуск-подготовки-холста "$data" "$((i==0 || i==15))" '%s\n'
done > "$stage/prepared.values"
echo '.LmediaPrepared:' >> "$stage/admission.inc"
sed 's/^/.byte /' "$stage/prepared.values" >> "$stage/admission.inc"
# Строки — начало, точка, есть ребро. Столбцы — переход, линия, кривая, замыкание.
compile_decision contour переход-контура
expected=(1 0 0 0  0 2 2 0  0 2 2 3)
for ((i=0;i<12;i++)); do
    check_decision contour переход-контура "[$((i/4)),$((i%4))]" "${expected[i]}" '%s\n'
done > "$stage/contour.values"
echo '.LmediaContour:' >> "$stage/admission.inc"
sed 's/^/.byte /' "$stage/contour.values" >> "$stage/admission.inc"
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
# Вставляем только результат проверенного графа, без повторного чтения исходника.
compile_decision registers регистровый-переход-листа
"$stage/registers/граф" "$stage/registers.fuma" регистры < "$graphs/transition.s" > "$stage/transition.s"
compile_decision words допуск-слова-arm64
"$stage/words/граф" "$stage/words.fuma" ввод < "$graphs/transition.bin" > "$stage/transition.bin"
"$stage/words/граф" "$stage/words.fuma" холст < "$graphs/canvas/transition.bin" > "$stage/canvas/transition.bin"
xcrun swiftc -parse-as-library -swift-version 6 -warnings-as-errors -D FUMA_MEDIA_EDITOR "$arm/ПодготовкаШрифта.swift" -o "$stage/font"
operators="$repo/Прототипы/память-структурирующих-операторов/Sources/FUMStructuringOperatorMemory/Определения" compile_decision metrics метрики-ttf
"$stage/font" "$repo/Приложения/FUMA/Операторы/Шрифт/Ресурсы/Canada1500-Regular.ttf" "$stage/font.bin" "$stage/metrics.input"
"$stage/metrics/граф" "$stage/metrics.fuma" граф < "$stage/metrics.input" > "$stage/metrics.json"
"$stage/font" --сверить "$stage/metrics.json" "$stage/metrics.input"
cp "$graphs/seed.raw" "$app/Contents/Resources/seed.raw"
case ${FUMA_MEDIA_CRC:-auto} in
    auto) crc_flag=-DFUMA_MEDIA_CRC_AUTO ;;
    hardware) crc_flag=-DFUMA_MEDIA_CRC_REQUIRED ;;
    software) crc_flag=-DFUMA_MEDIA_CRC_SOFTWARE ;;
    *) echo 'FUMA_MEDIA_CRC допускает auto, hardware или software' >&2; exit 1 ;;
esac
timing_flag=-UFUMA_GUEST_TIMING
if [[ ${FUMA_GUEST_TIMING:-0} == 1 ]]; then
    [[ ${FUMA_BUILD_ONLY:-0} == 1 && ${FUMA_CHECK_SNAPSHOTS:-0} == 1 ]] || exit 2
    timing_flag=-DFUMA_GUEST_TIMING
fi
compile_decision repair дополнение-зеркала
# Младший бит соответствует первому сектору. Независимый эталон ищет первую дыру.
: > "$stage/repair.expected"
for ((mask=0;mask<256;mask++)); do
    printf '[%d,%d,%d,%d]\n' "$((mask&3))" "$(((mask>>2)&3))" "$(((mask>>4)&3))" "$((mask>>6))"
    first=0
    while ((mask & (1<<first))); do first=$((first+1)); done
    result=9
    if ((mask == (1<<first)-1)); then
        result=$((first%2 ? first+1 : 0))
    elif ((first%2==0 && mask == (1<<first)-1+(2<<first))); then
        result=$((first+1))
    fi
    echo "$result" >> "$stage/repair.expected"
done > "$stage/repair.inputs"
"$stage/repair/граф" "$stage/repair.fuma" < "$stage/repair.inputs" > "$stage/repair.actual"
cmp "$stage/repair.expected" "$stage/repair.actual"
compile_decision size размер-группы
: > "$stage/size.expected"
for ((ready=0;ready<=4;ready++)); do
    for ((sector=0;sector<8;sector++)); do
        printf '[%d,%d]\n' "$ready" "$sector"
        capacity=$(((8-sector)/2))
        ((capacity>0)) || capacity=1
        echo "$((ready<capacity ? ready : capacity))" >> "$stage/size.expected"
    done
done > "$stage/size.inputs"
"$stage/size/граф" "$stage/size.fuma" < "$stage/size.inputs" > "$stage/size.actual"
cmp "$stage/size.expected" "$stage/size.actual"
compile_decision group подтверждение-группы
# Режимы проверки — до FLUSH, после FLUSH, холодное восстановление.
# Значения 0 — ждать, 1..5 — длина принятого префикса плюс один, 6 — отказ.
: > "$stage/group.expected"
for ((n=1;n<=4;n++)); do
    for ((bits=0;bits<16;bits++)); do
        for ((mode=0;mode<3;mode++)); do
            printf '[%d,%d,%d]\n' "$n" "$bits" "$mode"
            prefix=0
            while ((prefix<n && (bits & (1<<prefix)))); do prefix=$((prefix+1)); done
            result=6
            if ((bits == (1<<prefix)-1)); then
                if ((mode==0)); then result=0
                elif ((mode==2 || prefix==n)); then result=$((prefix+1))
                fi
            fi
            echo "$result" >> "$stage/group.expected"
        done
    done
done > "$stage/group.inputs"
"$stage/group/граф" "$stage/group.fuma" < "$stage/group.inputs" > "$stage/group.actual"
cmp "$stage/group.expected" "$stage/group.actual"
if [[ ${FUMA_GUEST_TIMING:-0} == 1 ]]; then
    compile_decision flush доля-сброса
    printf '%s\n' '[0,10,50]' '[5,10,50]' '[89,100,90]' '[90,100,90]' '[100,100,100]' '[270000000,271000000,90]' > "$stage/flush.inputs"
    "$stage/flush/граф" "$stage/flush.fuma" < "$stage/flush.inputs" > "$stage/flush.values"
    printf '0\n1\n0\n1\n1\n1\n' | cmp - "$stage/flush.values"
fi
# Координаты в пикселях гостя. Половина строки сохраняется до перевода в байты.
compile_decision position область-каретки
for p in '0 0 0 62401' '1 1 4002 66403' '638 80 321595 383996' '638 0 1595 63996';do
 read -r x y first last <<< "$p"
 "$stage/position/граф" "$stage/position.fuma" граф <<< "[$x,$y]" |cmp - <(printf '[%s,1600,40,2,%s]' "$first" "$last")
done
printf '%s\n' '[-1,0]' '[639,0]' '[0,-1]' '[0,81]' |
 "$stage/position/граф" "$stage/position.fuma" отказ-диапазона |cmp - <(printf 'диапазон-JSON\n%.0s' 1 2 3 4)
compile_decision access допуск-записи-полосы
# Относительный диапазон [0, размер), запись в обычную память, ширина операции в байтах.
region=$("$stage/position/граф" "$stage/position.fuma" граф <<< '[638,80]')
"$stage/access/граф" "$stage/access.fuma" граф <<< "[$region,384000,1,1,255]" > "$stage/caret.input"
cmp "$stage/caret.input" <(printf '[255,2]')
"$stage/access/граф" "$stage/access.fuma" граф <<< "[$region,383997,1,1,127]" | cmp - <(printf '[127,2]')
printf '%s\n' "[$region,383996,1,1,255]" "[$region,384000,0,1,255]" "[$region,384000,1,2,255]" \
    '[[321595,1600,40,2,0],384000,1,1,255]' '[[0,1,40,2,40],384000,1,1,255]' \
    '[[-1,1600,40,2,62400],384000,1,1,255]' |
    "$stage/access/граф" "$stage/access.fuma" отказ-диапазона |
    cmp - <(printf 'диапазон-JSON\n%.0s' 1 2 3 4 5 6)
compile_decision caret вывести-полосу-arm64
# Независимый эталон A64: mov w7,255; strb +0,+1; add; subs; b.ne.
"$stage/caret/граф" "$stage/caret.fuma" граф < "$stage/caret.input" > "$stage/caret.words"
cmp "$stage/caret.words" <(printf '[1384128487,956301319,956302343,2332164096,1895826729,1426063233]')
printf '%s\n' '[-1,2]' '[256,2]' '[255,1]' '[255,3]' |
    "$stage/caret/граф" "$stage/caret.fuma" отказ-диапазона |
    cmp - <(printf 'диапазон-JSON\n%.0s' 1 2 3 4)
tr -d '[]' < "$stage/caret.words" | tr ',' '\n' | awk '{print ".inst " $1}' > "$stage/caret.inc"
assemble_editor_graphemes media "$stage" "-DFUMA_MEDIA_CARET=\"$stage/caret.inc\"" "$crc_flag" "$timing_flag" -DFUMA_MEDIA_EDITOR "-DFUMA_MEDIA_ADMISSION=\"$stage/admission.inc\"" "-DFUMA_MEDIA_TABLE=\"$stage/frames.inc\"" "-DFUMA_EDITOR_MP4=\"$video\"" \
    -DFUMA_VZ -DFUMA_VZ_PCI -DFUMA_EXPECTED_PCI=0x1042 -DFUMA_VZ_BLOCK -DFUMA_A64_INPUT_LF \
    -DFUMA_EXPECTED=11 -DFUMA_VZ_WRITE -DFUMA_A64_SHEET_JOURNAL -DFUMA_A64_HID_JOURNAL \
    -DFUMA_A64_HID_CHORD_JOURNAL -DFUMA_A64_SHEET_CHORD -DFUMA_A64_MIXED_JOURNAL \
    -DFUMA_A64_CANVAS_JOURNAL -DFUMA_VZ_GPU -DFUMA_A64_SHEET_DISPLAY -DFUMA_A64_SHEET_PIXELS \
    -DFUMA_GPU_CAPSETS=0 -DFUMA_GPU_DISPLAY_WIDTH=640 -DFUMA_GPU_RESOURCE_FORMAT=2 \
    "-DFUMA_A64_SHEET_CODE=\"$scratch/transition.s\"" "-DFUMA_GRAPH_MACHINE=\"$scratch/transition.bin\"" \
    "-DFUMA_A64_CANVAS_MACHINE=\"$scratch/canvas/transition.bin\"" "-DFUMA_A64_SHEET_FONT=\"$scratch/font.bin\""
# В этом образе _start лежит по адресу 0. Хост Apple Silicon читает слова little-endian.
caret_offset=$("$llvm/llvm-nm" -n "$stage/media.elf" | awk '
    $2 == "T" && $3 == "_start" && $1 ~ /^0+$/ { start++ }
    $2 == "t" && $3 == "fuma_coverage_caret" { begin++; addr=$1 }
    $2 == "t" && $3 == "fuma_coverage_caret_end" { finish++; last=$1 }
    END {
        if (start != 1 || begin != 1 || finish != 1) exit 1
        print addr, last
    }')
read -r first last <<< "$caret_offset"
offset=$((16#$first))
(( offset > 0 && offset % 4 == 0 && 16#$last - offset == 24 )) || exit 1
check_caret() {
    local actual
    actual=$(LC_ALL=C od -An -v -tu4 -j "$offset" -N 24 "$1" | awk '
        { for (i=1; i<=NF; i++) { printf "%s%s", sep, $i; sep="," } }') || return 1
    [[ "[$actual]" == "$(cat "$stage/caret.words")" ]]
}
check_caret "$stage/media.Image" || { echo 'Образ расходится с выпуском полосы FUMA' >&2; exit 1; }
# Возврат STRH вместо первой STRB должен прервать проверку до запуска ВМ.
head -c "$((offset+24))" "$stage/media.Image" > "$stage/caret.bad"
check_caret "$stage/caret.bad" || exit 1
printf '\007\000\000\171' | dd of="$stage/caret.bad" bs=1 seek="$((offset+4))" conv=notrunc 2>/dev/null
if check_caret "$stage/caret.bad"; then echo 'Пропущена подмена STRH' >&2; exit 1; fi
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
for policy in size group repair; do
    echo "// Сгенерировано из $policy.fuma" >> "$table"
    echo "let ${policy}Policy: [Int] = [" >> "$table"
    sed 's/$/,/' "$stage/$policy.actual" >> "$table"
    echo ']' >> "$table"
done
echo 'let выдачаРедактора: [UInt64] = [' >> "$table"
for ((i=0;i<8;i++)); do
    data="[$((i&1)),$(((i>>1)&1)),$(((i>>2)&1))]"
    check_decision reserve резерв-редактора "$data" "$((i==0 ? 0 : 67108864))" '    %s,\n' >> "$table"
done
echo ']' >> "$table"
echo 'let следующаяПозицияВвода: [UInt8] = [' >> "$table"
sed 's/$/,/' "$stage/page.fuma.values" >> "$table"
echo ']' >> "$table"
echo '// Сгенерировано из граница-версии-журнала.fuma.' >> "$table"
echo 'let пакетыЖурнала: [[UInt8]] = [' >> "$table"
sed -n '1,12p;257,268p;513,524p;769,780p' "$stage/packet.values" | sed 's/$/,/' >> "$table"
echo ']' >> "$table"
echo 'let границаВерсииЖурнала: [UInt8] = [' >> "$table"
sed 's/$/,/' "$stage/boundary.fuma.values" >> "$table"
echo ']' >> "$table"
echo '// Сгенерировано из допуск-подготовки-холста.fuma.' >> "$table"
echo 'let допускПодготовкиХолста: [UInt8] = [' >> "$table"
sed 's/$/,/' "$stage/prepared.values" >> "$table"
echo ']' >> "$table"
echo '// Сгенерировано из переход-контура.fuma.' >> "$table"
echo 'let переходКонтура: [UInt8] = [' >> "$table"
sed 's/$/,/' "$stage/contour.values" >> "$table"
echo ']' >> "$table"
compile_decision authority полномочие-вызова-холста
echo '// Сгенерировано из полномочие-вызова-холста.fuma.' >> "$table"
echo 'let полномочиеВызоваХолста: [UInt8] = [' >> "$table"
for ((i=0;i<16;i++)); do
    data="[$((i&1)),$(((i>>1)&1)),$(((i>>2)&1)),$(((i>>3)&1))]"
    check_decision authority полномочие-вызова-холста "$data" "$((i==14))" '    %s,\n' >> "$table"
done
echo ']' >> "$table"
compile_decision followup контекст-уточнения
echo '// Сгенерировано из контекст-уточнения.fuma.' >> "$table"
echo 'let контекстУточнения: [UInt8] = [' >> "$table"
for ((i=0;i<16;i++)); do
    data="[$((i&1)),$(((i>>1)&1)),$(((i>>2)&1)),$(((i>>3)&1))]"
    check_decision followup контекст-уточнения "$data" "$((i==15))" '    %s,\n' >> "$table"
done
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
compile_decision split граница-листа
echo '// Сгенерировано из граница-листа.fuma.' >> "$table"
echo 'let границаЛиста: [Int] = [' >> "$table"
expected=(4 1 2 1 3 1 2 1)
for ((i=0;i<8;i++)); do
    data="[$((i&1)),$(((i>>1)&1)),$(((i>>2)&1))]"
    check_decision split граница-листа "$data" "${expected[i]}" '    %s,\n' >> "$table"
done
echo ']' >> "$table"
compile_decision rebind переподключение-холста
echo '// Сгенерировано из переподключение-холста.fuma.' >> "$table"
echo 'let переподключениеХолста: [UInt8] = [' >> "$table"
for ((i=0;i<8;i++)); do
    data="[$((i&1)),$(((i>>1)&1)),$(((i>>2)&1))]"
    check_decision rebind переподключение-холста "$data" "$((i==7))" '    %s,\n' >> "$table"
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
# В обычной сборке проверяем цикл в отдельном каталоге до упаковки.
# Для сравнительной сборки без цикла требуется явное отключение.
case ${FUMA_APP_CYCLE-1} in
    0) [[ -z ${FUMA_CYCLE_DIR:-} ]] || { echo 'Задан каталог отключённого цикла' >&2; exit 2; } ;;
    1)
        if [[ -z ${FUMA_CYCLE_DIR:-} ]]; then
            mkdir "$stage/подготовка"
            operators="$repo/fuma/packages/текстовый-буфер" compile_decision line кадр-строки
            "$stage/font" --строка "$stage/metrics.json" "$stage/metrics.input" > "$stage/line.input"
            "$stage/line/граф" "$stage/line.fuma" граф < "$stage/line.input" > "$stage/line.answer"
            plutil -extract позиции json -o - "$stage/line.answer" | tr -d '[:space:]' |
                cmp - <(printf '[180,198,212,220,235,251,262,269,278,296,317,343,365,372]')
            "$stage/font" --маски "$stage/metrics.input" "$stage/line.answer"
            compile_decision blend наложить-строку-маски
            printf '%s\n' '[4,0,[[1,2],[8,0],[0,255]]]' '[1602,39,[[255,0],[2,3]]]' |
             "$stage/blend/граф" "$stage/blend.fuma" графы | cmp - <(printf '%s\n' '[0,[2,8,255]]' '[63998,[255,3]]')
            printf '%s\n' '[3,0,[[1,2]]]' '[1603,39,[[1,2],[2,3]]]' '[4,40,[[0,0]]]' '[4,0,[[256,1]]]' '[4,0,[[1,-1]]]' |
             "$stage/blend/граф" "$stage/blend.fuma" отказ-диапазона |cmp - <(printf 'диапазон-JSON\n%.0s' 1 2 3 4 5)
            "$stage/blend/граф" "$stage/blend.fuma" графы < "$stage/line.answer.inputs" > "$stage/blend.answers"
            cmp "$stage/blend.answers" "$stage/line.answer.answers"
            FUMA_METRICS_STAGE="$stage" bash "$arm/проверить-цикл-выпуска.sh" "$stage/подготовка" >&2
            sets=("$stage/подготовка"/cycle.????????)
            [[ ${#sets[@]} == 1 ]] || { echo 'Неоднозначный каталог цикла' >&2; exit 1; }
            FUMA_CYCLE_DIR=${sets[0]}
        fi
        [[ -d $FUMA_CYCLE_DIR && ! -L $FUMA_CYCLE_DIR ]] || { echo 'Нет каталога цикла' >&2; exit 1; }
        for item in решение-диска.Image правила-диска.Image meter-start.raw meter-six.raw next-reference.raw; do
            path_cycle="$FUMA_CYCLE_DIR/$item"
            [[ -f $path_cycle && -s $path_cycle && ! -L $path_cycle ]] || { echo "Не найден ресурс цикла $item" >&2; exit 1; }
        done
        ;;
    *) echo 'FUMA_APP_CYCLE допускает 0 или 1' >&2; exit 2 ;;
esac
cycle_flags=()
if [[ -n ${FUMA_CYCLE_DIR:-} ]]; then
    cycle="$FUMA_CYCLE_DIR"
    compile_decision reconcile согласовать-диск-с-историей
    # Ноль означает отсутствие истории или диска, состояния 1–3 соответствуют SUB5–SUB7.
    expected=(2 2 0 0 4 1 3 0 4 0 1 3 4 0 0 1)
    echo 'let согласованиеДиска: [UInt8] = [' > "$stage/Согласование.swift"
    for ((i=0;i<16;i++)); do
        check_decision reconcile согласовать-диск-с-историей "[$((i/4)),$((i%4))]" "${expected[i]}" '    %s,\n' >> "$stage/Согласование.swift"
    done
    echo ']' >> "$stage/Согласование.swift"
    compile_decision replayPolicy итог-повтора
    plutil -extract шаги.0.аргументы.граф json -o "$stage/итог.json" "$stage/replayPolicy.fuma"
    [[ $(wc -c < "$stage/итог.json") -le 1007 ]] || exit 1
    # Вид проверки, код гостя, ожидаемый код, равенство дисков.
    for ((i=0;i<64;i++)); do
        kind=$((i/32))
        actual_code=$((i/8%4))
        wanted=$((i/2%4))
        same=$((i%2))
        value=0
        if ((actual_code == wanted)); then
            if ((kind == 1 && actual_code == 2)); then value=1; fi
            if ((kind == 0 && (actual_code == 1 || (actual_code == 2 && same)))); then value=1; fi
        fi
        check_decision replayPolicy итог-повтора "[$kind,$actual_code,$wanted,$same]" "$value" '%s\n' >> "$stage/итог.expected"
    done
    printf 'let правилоПовтора = [UInt8]([' >> "$stage/Согласование.swift"
    od -An -v -tu1 "$stage/итог.json" | awk '{for(i=1;i<=NF;i++) printf "%s,", $i}' >> "$stage/Согласование.swift"
    echo '])' >> "$stage/Согласование.swift"
    compile_decision graphSource источник-графа-приёма
    compile_decision codeSource источник-кода-цикла
    # Новый шаг и повтор. Столбцы — нет образа, проверен, повреждён.
    expected=(0 1 0 0 2 0)
    echo 'let источникКодаЦикла: [UInt8] = [' >> "$stage/Согласование.swift"
    for ((i=0;i<6;i++)); do
        check_decision codeSource источник-кода-цикла "[$((i/3)),$((i%3))]" "${expected[i]}" '    %s,\n' >> "$stage/Согласование.swift"
    done
    echo ']' >> "$stage/Согласование.swift"
    # Строки — принятый, подготовленный, начальный. Столбцы — нет, проверен, повреждён.
    expected=(3 1 0 3 2 0 0 1 0)
    echo 'let источникГрафаПриёма: [UInt8] = [' >> "$stage/Согласование.swift"
    for ((i=0;i<9;i++)); do
        check_decision graphSource источник-графа-приёма "[$((i/3)),$((i%3))]" "${expected[i]}" '    %s,\n' >> "$stage/Согласование.swift"
    done
    echo ']' >> "$stage/Согласование.swift"
    compile_decision receipt приём-квитанции
    # Строки SUB5–SUB7, столбцы отсутствует, совпадает, повреждена.
    expected=(1 0 0 1 0 0 2 1 0)
    echo '// Сгенерировано из приём-квитанции.fuma' >> "$stage/Согласование.swift"
    echo 'let приёмКвитанции: [UInt8] = [' >> "$stage/Согласование.swift"
    for ((i=0;i<9;i++)); do
        check_decision receipt приём-квитанции "[$((1+i/3)),$((i%3))]" "${expected[i]}" '    %s,\n' >> "$stage/Согласование.swift"
    done
    echo ']' >> "$stage/Согласование.swift"
    compile_decision release принять-диск-гостя
    # Строки SUB5–SUB7, столбцы неизвестный снимок и SUB5–SUB7.
    expected=(0 0 1 0 0 0 0 1 0 0 0 2)
    echo '// Сгенерировано из принять-диск-гостя.fuma' >> "$stage/Согласование.swift"
    echo 'let приёмДискаГостя: [UInt8] = [' >> "$stage/Согласование.swift"
    for ((i=0;i<12;i++)); do
        check_decision release принять-диск-гостя "[$((1+i/4)),$((i%4))]" "${expected[i]}" '    %s,\n' >> "$stage/Согласование.swift"
    done
    echo ']' >> "$stage/Согласование.swift"
    resources="$app/Contents/Resources"
    replay_boots=3
    if [[ -s "$cycle/пара-графов.Image" && ! -L "$cycle/пара-графов.Image" ]]; then
        cp "$cycle/пара-графов.Image" "$resources/Решение.Image"
        replay_boots=2
    else
        cp "$cycle/решение-диска.Image" "$resources/Решение.Image"
    fi
    plutil -extract шаги.0.аргументы.граф json -o "$resources/Приём.fuma" "$stage/release.fuma"
    plutil -extract шаги.0.аргументы.граф json -o "$resources/Источник.fuma" "$stage/graphSource.fuma"
    cp "$cycle/правила-диска.Image" "$resources/Цикл.Image"
    cp "$cycle/meter-start.raw" "$resources/Цикл.raw"
    disk_bytes=$(wc -c < "$cycle/meter-start.raw")
    (( disk_bytes >= 1048576 && disk_bytes % 4096 == 0 )) || exit 1
    for disk in meter-start meter-six next-reference; do
        [[ $(wc -c < "$cycle/$disk.raw") -eq $disk_bytes ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
        shasum -a 256 "$cycle/$disk.raw" | cut -d ' ' -f1
    done > "$resources/Цикл.sha256"
    cmake -S "$repo/Зависимости/libgit2" -B "$stage/git-build" -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=OFF -DBUILD_TESTS=OFF -DBUILD_CLI=OFF -DUSE_SSH=OFF -DUSE_HTTPS=OFF -DUSE_NTLMCLIENT=OFF -DUSE_GSSAPI=OFF -DREGEX_BACKEND=builtin -DUSE_BUNDLED_ZLIB=ON -DUSE_HTTP_PARSER=builtin > "$stage/git-config.log"
    cmake --build "$stage/git-build" --parallel 3 > "$stage/git-build.log"
    cycle_flags=("$stage/Согласование.swift" -liconv -I "$dir/../libgit2/CGit2" -I "$repo/Зависимости/libgit2/include" -L "$stage/git-build" "$dir/ПамятьЦикла.swift" -D FUMA_CYCLE_DIAGNOSTICS -D FUMA_APP_CYCLE "$dir/ЦиклВыпуска.swift")
    if [[ $replay_boots == 2 ]]; then cycle_flags+=(-D FUMA_PAIRED_REPLAY); fi
fi
xcrun swiftc -O -parse-as-library -swift-version 6 -strict-concurrency=complete -warnings-as-errors \
    ${cycle_flags[@]+"${cycle_flags[@]}"} -D FUMA_MEDIA_WINDOW "${contract[@]}" "$table" "$arm/../VZ/Машина.swift" "$dir/КомпозицияMetal.swift" "$dir/ДискРедактора.swift" "$dir/ВидеоFUMOS.swift" -o "$app/Contents/MacOS/FUMA"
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
if [[ -n ${FUMA_CYCLE_DIR:-} ]]; then
    for expected in meter-six next-reference next-reference; do
        "$app/Contents/MacOS/FUMA" --проверить-цикл "$stage/цикл"
        cmp "$stage/цикл/цикл.raw" "$cycle/$expected.raw"
    done
    history_dir="$stage/цикл/память.git"
    # Повтор из отдельной истории, без ресурсов текущего выпуска.
    replay_app="$stage/История.app"
    cp -R "$app" "$replay_app"
    for item in Цикл.Image Решение.Image Приём.fuma Источник.fuma Цикл.raw Цикл.sha256; do
        rm "$replay_app/Contents/Resources/$item"
    done
    codesign --force --sign - --entitlements "$arm/../vz.plist" "$replay_app"
    codesign --verify --strict "$replay_app"
    git -C "$history_dir" show-ref > "$stage/refs-before"
    git -C "$history_dir" for-each-ref --format='%(refname)' refs/fumos/cycle-verdict/v1 > "$stage/verdicts"
    [[ $(wc -l < "$stage/verdicts") -eq 3 ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
    while read -r verdict; do
        "$replay_app/Contents/MacOS/FUMA" --повторить-решение "$history_dir" "${verdict##*/}" > "$stage/verdict.out"
        grep -qx 'FUMA:REPLAY:ACCEPT' "$stage/verdict.out"
    done < "$stage/verdicts"
    git -C "$history_dir" show-ref | cmp - "$stage/refs-before"
    cmp "$stage/цикл/цикл.raw" "$cycle/next-reference.raw"
    # Вершина совпадает с SUB7, но нет двух обязательных предков.
    orphan="$stage/без-предков"
    mkdir "$orphan"
    cp -R "$history_dir" "$orphan/память.git"
    orphan_db="$orphan/память.git"
    root_tree=$(git -C "$orphan_db" rev-parse 'HEAD^{tree}')
    orphan_tip=$(git -C "$orphan_db" -c user.name=FUMOS -c user.email=fumos@localhost commit-tree "$root_tree" -m orphan)
    git -C "$orphan_db" update-ref refs/heads/fumos "$orphan_tip"
    if "$app/Contents/MacOS/FUMA" --проверить-цикл "$orphan" > "$orphan/out" 2> "$orphan/err"; then exit 1; fi
    grep -q '^FUMA:CYCLE:ERROR история$' "$orphan/err"
    [[ ! -e "$orphan/принято.sha256" && ! -e "$orphan/цикл.raw" && ! -s "$orphan/out" ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
    cmp "$stage/цикл/принято.sha256" "$resources/Цикл.sha256"
    retry="$stage/без-квитанции"
    mkdir "$retry"
    cp -R "$history_dir" "$retry/память.git"
    cp "$cycle/next-reference.raw" "$retry/цикл.raw"
    "$app/Contents/MacOS/FUMA" --проверить-цикл "$retry" > "$retry/out"
    grep -q '^FUMA:CYCLE:RECOVERED:' "$retry/out"
    if grep -q 'FUMA:VZ:' "$retry/out"; then exit 1; fi
    cmp "$retry/принято.sha256" "$resources/Цикл.sha256"
    [[ $(git -C "$retry/память.git" rev-parse HEAD) == "$(git -C "$history_dir" rev-parse HEAD)" ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
    # Гость пишет SUB6, но тестовая сборка ожидает SUB7.
    probe_app="$stage/Проверка.app"
    cp -R "$app" "$probe_app"
    hashes="$probe_app/Contents/Resources/Цикл.sha256"
    sed -n '1p;3p' "$hashes" > "$stage/версии"
    sed -n '2p' "$hashes" >> "$stage/версии"
    cp "$stage/версии" "$hashes"
    codesign --force --sign - --entitlements "$arm/../vz.plist" "$probe_app"
    rejected_guest="$stage/отказ-гостя"
    if "$probe_app/Contents/MacOS/FUMA" --проверить-цикл "$rejected_guest" > "$stage/гость.out" 2> "$stage/гость.err"; then exit 1; fi
    grep -q '^FUMA:CYCLE:ERROR результат$' "$stage/гость.err"
    [[ $(grep -c '^FUMA:VZ:PSCI:OFF' "$stage/гость.out") == 2 ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
    cmp "$rejected_guest/цикл.raw" "$cycle/meter-start.raw"
    [[ $(git -C "$rejected_guest/память.git" rev-list --count HEAD) == 1 ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
    "$app/Contents/MacOS/FUMA" --проверить-цикл "$rejected_guest"
    cmp "$rejected_guest/цикл.raw" "$cycle/meter-six.raw"
    [[ $(git -C "$rejected_guest/память.git" rev-list --count HEAD) == 2 ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
    # При неизменных хешах один лишь отказ гостевого графа запрещает публикацию.
    cp "$resources/Цикл.sha256" "$probe_app/Contents/Resources/Цикл.sha256"
    plutil -replace результат -integer 0 "$probe_app/Contents/Resources/Приём.fuma"
    plutil -convert json "$probe_app/Contents/Resources/Приём.fuma"
    codesign --force --sign - --entitlements "$arm/../vz.plist" "$probe_app"
    if "$probe_app/Contents/MacOS/FUMA" --проверить-цикл "$stage/вето" > "$stage/вето.out" 2> "$stage/вето.err"; then exit 1; fi
    grep -q '^FUMA:CYCLE:ERROR результат$' "$stage/вето.err"
    [[ $(grep -c '^FUMA:VZ:PSCI:OFF' "$stage/вето.out") == 2 ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
    cmp "$stage/вето/цикл.raw" "$cycle/meter-start.raw"
    [[ $(git -C "$stage/вето/память.git" rev-list --count HEAD) == 1 ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
    # Пока VM работает с копией, второй писатель не может занять тот же каталог.
    shared_cycle="$stage/один-писатель"
    "$app/Contents/MacOS/FUMA" --проверить-цикл "$shared_cycle" > "$stage/первый.out" &
    first_pid=$!
    for ((attempt=0;attempt<500;attempt++)); do
        if compgen -G "$shared_cycle/.гость-*.raw" > /dev/null; then break; fi
        kill -0 "$first_pid" 2>/dev/null || break
        sleep 0.01
    done
    second_status=0
    if compgen -G "$shared_cycle/.гость-*.raw" > /dev/null; then
        "$app/Contents/MacOS/FUMA" --проверить-цикл "$shared_cycle" > "$stage/второй.out" 2> "$stage/второй.err" || second_status=$?
    fi
    wait "$first_pid"
    [[ $second_status == 1 && ! -s "$stage/второй.out" ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
    grep -q '^FUMA:CYCLE:ERROR занят$' "$stage/второй.err"
    cmp "$shared_cycle/цикл.raw" "$cycle/meter-six.raw"
    [[ $(git -C "$shared_cycle/память.git" rev-list --count HEAD) == 2 ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
    cut_dir="$stage/обрыв-записи"
    mkdir "$cut_dir"
    cp -R "$history_dir" "$cut_dir/память.git"
    if (ulimit -f 128 && trap "" XFSZ && "$app/Contents/MacOS/FUMA" --проверить-цикл "$cut_dir") > "$cut_dir/out" 2> "$cut_dir/err"; then exit 1; fi
    grep -q '^FUMA:CYCLE:ERROR' "$cut_dir/err"
    [[ ! -e "$cut_dir/цикл.raw" && ! -s "$cut_dir/out" ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
    if compgen -G "$cut_dir/.цикл-*" > /dev/null; then exit 1; fi
    "$app/Contents/MacOS/FUMA" --проверить-цикл "$cut_dir" > "$cut_dir/retry"
    grep -q '^FUMA:CYCLE:RESTORED:' "$cut_dir/retry"
    cmp "$cut_dir/цикл.raw" "$cycle/next-reference.raw"
    [[ $(git -C "$cut_dir/память.git" rev-parse HEAD) == "$(git -C "$history_dir" rev-parse HEAD)" ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
    # Утрачен только диск. История и счётчик запусков гостя не меняются.
    for pair in '2 meter-start' '1 meter-six' '0 next-reference'; do
        lost="$stage/утрата-${pair% *}"
        mkdir "$lost"
        prior=$(git -C "$history_dir" rev-parse "HEAD~${pair% *}")
        git -C "$lost" init -q --bare --initial-branch=fumos память.git
        git -C "$lost/память.git" fetch -q --no-tags --no-write-fetch-head "$history_dir" "${prior}:refs/heads/fumos"
        "$app/Contents/MacOS/FUMA" --проверить-цикл "$lost" > "$lost/out"
        grep -q '^FUMA:CYCLE:RESTORED:' "$lost/out"
        if grep -q 'FUMA:VZ:' "$lost/out"; then exit 1; fi
        cmp "$lost/цикл.raw" "$cycle/${pair#* }.raw"
        [[ $(git -C "$lost/память.git" rev-parse HEAD) == "$prior" ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
    done
    # Диск уже записан, последняя запись в Git ещё отсутствует.
    for index in 1 2; do
        interrupted="$stage/обрыв-$index"
        mkdir "$interrupted"
        prior=$(git -C "$history_dir" rev-parse "HEAD~$((3-index))")
        git -C "$interrupted" init -q --bare --initial-branch=fumos память.git
        git -C "$interrupted/память.git" fetch -q --no-tags --no-write-fetch-head "$history_dir" "${prior}:refs/heads/fumos"
        if [[ $index == 1 ]]; then expected=meter-six; else expected=next-reference; fi
        cp "$cycle/$expected.raw" "$interrupted/цикл.raw"
        "$app/Contents/MacOS/FUMA" --проверить-цикл "$interrupted" > "$interrupted/выход"
        grep -q '^FUMA:CYCLE:RECOVERED:' "$interrupted/выход"
        if grep -q 'FUMA:VZ:' "$interrupted/выход"; then exit 1; fi
        [[ $(git -C "$interrupted/память.git" rev-parse HEAD^) == "$prior" ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
        git -C "$interrupted/память.git" cat-file blob HEAD:cycle.raw | cmp - "$cycle/$expected.raw"
        cmp "$interrupted/цикл.raw" "$cycle/$expected.raw"
    done
    # При отказе нельзя создавать даже пустую историю.
    for state in пропуск без-истории; do
        rejected="$stage/$state"
        mkdir "$rejected"
        if [[ $state == пропуск ]]; then
            prior=$(git -C "$history_dir" rev-parse HEAD~2)
            git -C "$rejected" init -q --bare --initial-branch=fumos память.git
            git -C "$rejected/память.git" fetch -q --no-tags --no-write-fetch-head "$history_dir" "${prior}:refs/heads/fumos"
        fi
        cp "$cycle/next-reference.raw" "$rejected/цикл.raw"
        if "$app/Contents/MacOS/FUMA" --проверить-цикл "$rejected" > "$rejected/out" 2> "$rejected/err"; then exit 1; fi
        grep -q '^FUMA:CYCLE:ERROR история$' "$rejected/err"
        [[ ! -s "$rejected/out" ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
        cmp "$rejected/цикл.raw" "$cycle/next-reference.raw"
        if [[ $state == пропуск ]]; then
            [[ $(git -C "$rejected/память.git" rev-parse HEAD) == "$prior" ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
        else
            [[ ! -e "$rejected/память.git" ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
        fi
    done
    mkdir "$stage/расхождение"
    cp -R "$history_dir" "$stage/расхождение/память.git"
    cp "$cycle/meter-start.raw" "$stage/расхождение/цикл.raw"
    if "$app/Contents/MacOS/FUMA" --проверить-цикл "$stage/расхождение" > "$stage/расхождение.out" 2> "$stage/расхождение.err"; then exit 1; fi
    grep -q '^FUMA:CYCLE:ERROR история$' "$stage/расхождение.err"
    [[ ! -s "$stage/расхождение.out" ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
    cmp "$stage/расхождение/цикл.raw" "$cycle/meter-start.raw"
    [[ $(git -C "$stage/расхождение/память.git" rev-parse HEAD) == "$(git -C "$history_dir" rev-parse HEAD)" ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
    mkdir "$stage/отказ"
    cp "$cycle/meter-start.raw" "$stage/отказ/цикл.raw"
    printf X | dd of="$stage/отказ/цикл.raw" bs=1 seek=0 conv=notrunc 2>/dev/null
    cp "$stage/отказ/цикл.raw" "$stage/отказ-эталон.raw"
    if "$app/Contents/MacOS/FUMA" --проверить-цикл "$stage/отказ" > "$stage/отказ.out" 2> "$stage/отказ.err"; then exit 1; fi
    grep -q '^FUMA:CYCLE:ERROR диск$' "$stage/отказ.err"
    [[ ! -s "$stage/отказ.out" ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
    cmp "$stage/отказ-эталон.raw" "$stage/отказ/цикл.raw"
    invalid="$stage/неизвестный-снимок"
    mkdir "$invalid"
    git -C "$invalid" init -q --bare --initial-branch=fumos память.git
    db="$invalid/память.git"
    blob=$(git -C "$db" hash-object -w "$stage/отказ-эталон.raw")
    tree=$(printf '100644 blob %s\tcycle.raw\n' "$blob" | git -C "$db" mktree)
    tip=$(git -C "$db" -c user.name=FUMOS -c user.email=fumos@localhost commit-tree "$tree" -m test)
    git -C "$db" update-ref refs/heads/fumos "$tip"
    if "$app/Contents/MacOS/FUMA" --проверить-цикл "$invalid" > "$invalid/out" 2> "$invalid/err"; then exit 1; fi
    grep -q '^FUMA:CYCLE:ERROR история$' "$invalid/err"
    [[ ! -s "$invalid/out" && ! -e "$invalid/цикл.raw" ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
    [[ $(git -C "$db" rev-parse HEAD) == "$tip" ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
    [[ ! -e "$stage/вето/принято.sha256" && ! -e "$stage/обрыв-1/принято.sha256" ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
    cmp "$stage/обрыв-2/принято.sha256" "$resources/Цикл.sha256"
    cmp "$stage/утрата-0/принято.sha256" "$resources/Цикл.sha256"
    cp "$stage/версии" "$retry/принято.sha256"
    if "$app/Contents/MacOS/FUMA" --проверить-цикл "$retry" > "$retry/bad" 2> "$retry/error"; then exit 1; fi
    grep -q '^FUMA:CYCLE:ERROR история$' "$retry/error"
    [[ ! -s "$retry/bad" ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
    cmp "$retry/принято.sha256" "$stage/версии"
    # Приём в выделенный каталог FUM. Не изменять индекс, ветку или уже принятый файл.
    inbox="$stage/приём-FUM"
    mkdir "$inbox"
    receive() {
        FUMA_FUM_INBOX="$inbox" "$app/Contents/MacOS/FUMA" --проверить-цикл "$1"
    }
    receive "$stage/передача" > "$stage/первый-шаг"
    [[ ! -e "$inbox/цикл.sha256" ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
    receive "$stage/передача" > "$stage/второй-шаг"
    cmp "$inbox/цикл.sha256" "$resources/Цикл.sha256"
    identity=$(stat -f '%i:%m' "$inbox/цикл.sha256")
    saved_tip=$(git -C "$history_dir" rev-parse HEAD)
    receive "$stage/цикл" > "$stage/повтор-передачи"
    [[ $(stat -f '%i:%m' "$inbox/цикл.sha256") == "$identity" ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
    mv "$inbox/цикл.sha256" "$stage/первая-квитанция"
    receive "$stage/цикл" > "$stage/повтор-приёма"
    grep -q '^FUMA:CYCLE:RECOVERED:' "$stage/повтор-приёма"
    if grep -q 'FUMA:VZ:' "$stage/повтор-приёма"; then exit 1; fi
    cmp "$inbox/цикл.sha256" "$stage/первая-квитанция"
    cp "$stage/версии" "$inbox/цикл.sha256"
    if receive "$stage/цикл" > "$stage/конфликт.out" 2> "$stage/конфликт.err"; then exit 1; fi
    grep -q '^FUMA:CYCLE:ERROR история$' "$stage/конфликт.err"
    [[ ! -s "$stage/конфликт.out" ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
    cmp "$inbox/цикл.sha256" "$stage/версии"
    [[ $(git -C "$history_dir" rev-parse HEAD) == "$saved_tip" ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
    # В общей Git-памяти хранится только квитанция, без родителей из частной базы.
    receiver="$stage/общая.git"
    git -C "$stage" init --bare -q --initial-branch=main общая.git
    receipt_ref="refs/fum/receipts/$(shasum -a 256 "$resources/Цикл.sha256" | cut -d' ' -f1)"
    receive_git() {
        FUMA_FUM_GIT="$receiver" "$app/Contents/MacOS/FUMA" --проверить-цикл "$1"
    }
    receive_git "$stage/выдача" > "$stage/выдача-1"
    [[ -z $(git -C "$receiver" for-each-ref) ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
    receive_git "$stage/выдача" > "$stage/выдача-2"
    receipt_oid=$(git -C "$receiver" rev-parse --verify "$receipt_ref")
    [[ $(git -C "$receiver" rev-list --count "$receipt_oid") == 1 ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
    [[ $(git -C "$receiver" ls-tree --name-only "$receipt_oid") == cycle.sha256 ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
    git -C "$receiver" cat-file blob "${receipt_oid}:cycle.sha256" | cmp - "$resources/Цикл.sha256"
    receive_git "$stage/цикл" > "$stage/выдача-повтор"
    [[ $(git -C "$receiver" for-each-ref --format='%(objectname) %(refname)') == "$receipt_oid $receipt_ref" ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
    [[ $(git -C "$receiver" symbolic-ref HEAD) == refs/heads/main ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
    [[ $(git -C "$receiver" cat-file --batch-all-objects --batch-check | wc -l) -eq 3 ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
    git -C "$receiver" fsck --strict
    receiver="$stage/конфликт.git"
    git -C "$stage" init --bare -q конфликт.git
    wrong_blob=$(git -C "$receiver" hash-object -w "$stage/версии")
    wrong_tree=$(printf '100644 blob %s\tcycle.sha256\n' "$wrong_blob" | git -C "$receiver" mktree)
    wrong_tip=$(git -C "$receiver" -c user.name=FUMOS -c user.email=fumos@localhost commit-tree "$wrong_tree" -m conflict)
    git -C "$receiver" update-ref "$receipt_ref" "$wrong_tip"
    if receive_git "$stage/цикл" > "$stage/git.out" 2> "$stage/git.err"; then exit 1; fi
    grep -q '^FUMA:CYCLE:ERROR история$' "$stage/git.err"
    [[ ! -s "$stage/git.out" && $(git -C "$receiver" rev-parse "$receipt_ref") == "$wrong_tip" ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
    # Получатель недоступен после локальной фиксации. Доставить квитанцию и восстановить граф без повтора шага.
    receiver="$stage/поздняя.git"
    cp -R "$stage/обрыв-1" "$stage/поздняя-доставка"
    if receive_git "$stage/поздняя-доставка" > "$stage/нет-памяти.out" 2> "$stage/нет-памяти.err"; then exit 1; fi
    grep -q '^FUMA:CYCLE:ERROR' "$stage/нет-памяти.err"
    [[ ! -e "$receiver" ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
    cmp "$stage/поздняя-доставка/принято.sha256" "$resources/Цикл.sha256"
    local_tip=$(git -C "$stage/поздняя-доставка/память.git" rev-parse HEAD)
    git -C "$stage" init --bare -q поздняя.git
    git -C "$stage/поздняя-доставка/память.git" for-each-ref refs/fumos/cycle-event refs/fumos/cycle-verdict > "$stage/до-доставки"
    receive_git "$stage/поздняя-доставка" > "$stage/доставка.out"
    grep -q '^FUMA:CYCLE:RECOVERED:' "$stage/доставка.out"
    # При недоступном получателе осталась подготовленная ссылка. Проверяем только её восстановление.
    final_disk=$(shasum -a 256 "$cycle/next-reference.raw" | cut -d' ' -f1)
    final_graph=$(shasum -a 256 "$resources/Приём.fuma" | cut -d' ' -f1)
    grep -Fxq "FUMA:SOURCE:RESTORE:$final_disk:$final_graph" "$stage/доставка.out"
    [[ $(grep -c '^FUMA:VZ:PSCI:OFF' "$stage/доставка.out") == 1 ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
    if grep -Eq '^FUMA:(EVENT|VERDICT):' "$stage/доставка.out"; then exit 1; fi
    git -C "$stage/поздняя-доставка/память.git" for-each-ref refs/fumos/cycle-event refs/fumos/cycle-verdict | cmp - "$stage/до-доставки"
    cmp "$stage/поздняя-доставка/цикл.raw" "$cycle/next-reference.raw"
    [[ $(git -C "$stage/поздняя-доставка/память.git" rev-parse HEAD) == "$local_tip" ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
    git -C "$receiver" cat-file blob "${receipt_ref}:cycle.sha256" | cmp - "$resources/Цикл.sha256"
    # При обычном запуске база квитанций живёт рядом с частной историей.
    default_db="$stage/цикл/квитанции.git"
    [[ ! -e "$stage/обрыв-1/квитанции.git" && ! -e "$stage/вето/квитанции.git" ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
    git -C "$default_db" fsck --strict
    [[ $(git -C "$default_db" cat-file --batch-all-objects --batch-check | wc -l) -eq 3 ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
    default_oid=$(git -C "$default_db" rev-parse --verify "$receipt_ref")
    git -C "$default_db" cat-file blob "${default_oid}:cycle.sha256" | cmp - "$resources/Цикл.sha256"
    [[ $(git -C "$default_db" for-each-ref --format='%(refname)') == "$receipt_ref" ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
    git -C "$stage/утрата-0/квитанции.git" cat-file blob "${receipt_ref}:cycle.sha256" | cmp - "$resources/Цикл.sha256"
    [[ ! -e "$stage/выдача/квитанции.git" ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
    # Утрата только приёмника. Восстановление не должно повторить гостевой шаг.
    missing="$stage/без-приёмника"
    mkdir "$missing"
    cp -R "$history_dir" "$missing/память.git"
    cp "$stage/цикл/"{цикл.raw,принято.sha256} "$missing/"
    "$app/Contents/MacOS/FUMA" --проверить-цикл "$missing" > "$missing/out"
    grep -q '^FUMA:CYCLE:RECOVERED:' "$missing/out"
    if grep -q 'FUMA:VZ:' "$missing/out"; then exit 1; fi
    git -C "$missing/квитанции.git" cat-file blob "${receipt_ref}:cycle.sha256" | cmp - "$resources/Цикл.sha256"
    [[ $(git -C "$missing/память.git" rev-parse HEAD) == "$saved_tip" ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
    # Существующий посторонний каталог не инициализируется.
    occupied="$stage/занятый-приёмник"
    mkdir -p "$occupied/квитанции.git"
    cp -R "$history_dir" "$occupied/память.git"
    cp "$cycle/next-reference.raw" "$occupied/цикл.raw"
    echo intact > "$occupied/квитанции.git/marker"
    if "$app/Contents/MacOS/FUMA" --проверить-цикл "$occupied" > "$occupied/out" 2> "$occupied/err"; then exit 1; fi
    [[ ! -s "$occupied/out" && ! -e "$occupied/квитанции.git/HEAD" ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
    grep -qx intact "$occupied/квитанции.git/marker"
    verify_cycle="$dir/сверить-историю-цикла.sh"
    reject_receipt() {
        local output
        if output=$(bash "$verify_cycle" "$1" "$cycle" "$2" 2>> "$stage/отказы-сверки.log"); then exit 1; fi
        [[ -z $output ]] || exit 1
    }
    reject_receipt "$stage/вето" "$resources/Цикл.sha256"
    reject_receipt "$stage/расхождение" "$resources/Цикл.sha256"
    reject_receipt "$stage/цикл" "$stage/версии"
    bash "$verify_cycle" "$stage/цикл" "$cycle" "$resources/Цикл.sha256" > "$stage/цикл.sha256"
    cmp "$stage/цикл.sha256" "$stage/цикл/принято.sha256"
    if [[ ${FUMA_CHECK_WINDOW:-0} == 1 ]]; then
        "$app/Contents/MacOS/FUMA" --проверить-источник-графа > "$stage/источники.log"
        printf '%s\n' 3 1 0 3 2 0 0 1 0 > "$stage/источники.expected"
        sed -n 's/^FUMA:SOURCE://p' "$stage/источники.log" | cmp - "$stage/источники.expected"
        [[ $(grep -c '^FUMA:VZ:PSCI:OFF' "$stage/источники.log") == 9 ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
        window_dir="$stage/окно"
        mkdir "$window_dir"
        window_app="$window_dir/Проба.app"
        cp -R "$app" "$window_app"
        info="$window_app/Contents/Info.plist"
        plutil -replace CFBundleIdentifier -string org.fum-lab.fuma.vz.window-test "$info"
        plutil -insert LSUIElement -bool YES "$info"
        if plutil -extract FUMACodexExecutable raw "$info" >/dev/null 2>&1; then
            plutil -remove FUMACodexExecutable "$info"
            plutil -remove FUMACodexVersion "$info"
        fi
        codesign --force --sign - --entitlements "$arm/../vz.plist" "$window_app"
        codesign --verify --strict "$window_app"
        state="$window_dir/данные/FUMA/ЦиклВыпуска"
        for step in 1 2; do
            "$window_app/Contents/MacOS/FUMA" --проверить-окно > "$window_dir/$step.log"
            grep -qx 'FUMA:WINDOW:METAL:CYCLE:STOP' "$window_dir/$step.log"
            cmp "$state/цикл.raw" "$cycle/next-reference.raw"
            [[ $(git -C "$state/память.git" rev-list --count HEAD) == 3 ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
            if [[ $step == 1 ]]; then
                [[ $(grep -c '^FUMA:CYCLE:' "$window_dir/1.log") == 2 ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
                git -C "$state/память.git" cat-file blob HEAD~1:cycle.raw | cmp - "$cycle/meter-six.raw"
                git -C "$state/квитанции.git" cat-file blob "${receipt_ref}:cycle.sha256" | cmp - "$resources/Цикл.sha256"
                first_tip=$(git -C "$state/память.git" rev-parse HEAD)
            else
                if grep -Eq '^FUMA:(CYCLE|VZ):' "$window_dir/2.log"; then exit 1; fi
                [[ $(git -C "$state/память.git" rev-parse HEAD) == "$first_tip" ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
            fi
        done
        # Перезапуск после утраты диска на SUB6. Должен исполниться только переход к SUB7.
        mv "$state" "$window_dir/завершённый"
        mkdir "$state"
        partial=$(git -C "$window_dir/завершённый/память.git" rev-parse HEAD~1)
        git -C "$state" init --bare -q --initial-branch=fumos память.git
        git -C "$state/память.git" fetch -q --no-tags --no-write-fetch-head "$window_dir/завершённый/память.git" "${partial}:refs/heads/fumos"
        "$window_app/Contents/MacOS/FUMA" --проверить-окно > "$window_dir/3.log"
        grep -qx 'FUMA:WINDOW:METAL:CYCLE:STOP' "$window_dir/3.log"
        grep -q '^FUMA:CYCLE:RESTORED:' "$window_dir/3.log"
        [[ $(grep -c '^FUMA:CYCLE:' "$window_dir/3.log") == 2 ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
        [[ $(git -C "$state/память.git" rev-parse HEAD~1) == "$partial" ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
        cmp "$state/цикл.raw" "$cycle/next-reference.raw"
        git -C "$state/квитанции.git" cat-file blob "${receipt_ref}:cycle.sha256" | cmp - "$resources/Цикл.sha256"
        test -s "$window_dir/данные/org.fum-lab.fuma.vz.video/live.fumdisk"
        fault_dir="$stage/регрессия"
        mkdir "$fault_dir"
        fault_app="$fault_dir/Отказ.app"
        cp -R "$window_app" "$fault_app"
        graph_path="$fault_app/Contents/Resources/Приём.fuma"
        # SUB6 ошибочно объявлена устойчивой. Для пары SUB6 → SUB7 гость вернёт 2 вместо 1.
        plutil -replace результат.1.2 -integer 2 "$graph_path"
        if [[ $(plutil -extract результат.1 raw "$graph_path") == 4 ]]; then
            plutil -remove результат.1.3 "$graph_path"
        fi
        [[ $(plutil -extract результат.1 raw "$graph_path") == 3 ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
        [[ $(plutil -extract результат.1.2 raw "$graph_path") == 2 ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
        plutil -convert json "$graph_path"
        cp "$stage/release.fuma" "$fault_dir/проверка.fuma"
        plutil -replace шаги.0.аргументы.граф -json "$(cat "$graph_path")" "$fault_dir/проверка.fuma"
        plutil -convert json "$fault_dir/проверка.fuma"
        printf '%s\n' '[1,2]' '[2,3]' > "$fault_dir/пары"
        if "$stage/release/граф" "$fault_dir/проверка.fuma" < "$fault_dir/пары" > "$fault_dir/ответ" 2> "$fault_dir/сверка"; then exit 1; fi
        grep -qx 'Расхождение исполнителей на строке 2' "$fault_dir/сверка"
        [[ $(cat "$fault_dir/ответ") == 1 ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
        codesign --force --sign - --entitlements "$arm/../vz.plist" "$fault_app"
        fault_state="$fault_dir/данные/FUMA/ЦиклВыпуска"
        status_fault=0
        "$fault_app/Contents/MacOS/FUMA" --проверить-окно > "$fault_dir/out" 2> "$fault_dir/err" || status_fault=$?
        [[ $status_fault == 1 ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
        cmp "$fault_state/цикл.raw" "$cycle/meter-six.raw"
        [[ $(git -C "$fault_state/память.git" rev-list --count HEAD) == 2 ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
        [[ ! -e "$fault_state/принято.sha256" && ! -e "$fault_state/квитанции.git" ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
        grep -qx 'FUMA:WINDOW:METAL:REJECTED:STOP' "$fault_dir/out"
        grep -qx 'FUMA:CYCLE:ERROR результат' "$fault_dir/err"
        [[ $(grep -c '^FUMA:CYCLE:' "$fault_dir/out") == 1 ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
        accepted_tip=$(git -C "$fault_state/память.git" rev-parse HEAD)
        # Читаем фактический граф и ответ гостя из неизменяемой записи решения.
        journal="$fault_state/память.git"
        transition="refs/fumos/decisions/$(shasum -a 256 "$cycle/meter-six.raw" | cut -d' ' -f1)/$(shasum -a 256 "$cycle/next-reference.raw" | cut -d' ' -f1)/1"
        read_decision() {
            local record="$1" expected="$2" length
            git -C "$journal" cat-file blob "$record" > "$fault_dir/ответ.raw"
            [[ $(wc -c < "$fault_dir/ответ.raw") -eq 4096 ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
            [[ ${record##*/} == "$(shasum -a 256 "$fault_dir/ответ.raw" | cut -d' ' -f1)" ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
            length=$(od -An -N4 -tu4 "$fault_dir/ответ.raw" | tr -d ' ')
            (( length > 0 && length <= 1011 ))
            dd if="$fault_dir/ответ.raw" bs=1 skip=8 count="$length" 2>/dev/null > "$fault_dir/из-памяти.fuma"
            cmp "$fault_dir/из-памяти.fuma" "$expected"
            [[ $(dd if="$fault_dir/ответ.raw" bs=1 skip=1032 count=1 2>/dev/null) == "$3" ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
        }
        rejected=$(git -C "$journal" for-each-ref --format='%(refname)' "$transition")
        read_decision "$rejected" "$graph_path" 2
        graph_path="$fault_dir/из-памяти.fuma"
        # Кандидат строится из отклонённого графа и наблюдения гостя.
        input=$(dd if="$fault_dir/ответ.raw" bs=1 skip=$((8 + $(wc -c < "$graph_path"))) count=5 2>/dev/null)
        [[ $input == '[2,3]' ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
        result=$(dd if="$fault_dir/ответ.raw" bs=1 skip=1032 count=1 2>/dev/null)
        observation="${input%]},$result,${transition##*/}]"
        grep -Fxq "FUMA:CHECK:$observation" "$fault_dir/out"
        [[ $observation == '[2,3,2,1]' ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
        compile_decision repairAcceptance исправить-приём
        repair_graph() {
            printf '[%s,%s]\n' "$(cat "$1")" "$2" | "$stage/repairAcceptance/граф" "$stage/repairAcceptance.fuma" граф
        }
        candidate="$fault_dir/кандидат.fuma"
        repair_graph "$graph_path" "$observation" > "$candidate"
        repair_graph "$candidate" "$observation" | cmp - "$candidate"
        repair_graph "$graph_path" '[2,3,1,1]' > "$fault_dir/без-отказа"
        repair_graph "$graph_path" '[2,3,0,1]' | cmp - "$fault_dir/без-отказа"
        if cmp -s "$candidate" "$fault_dir/без-отказа"; then exit 1; fi
        definition="$fault_dir/принять.fuma"
        cp "$fault_dir/проверка.fuma" "$definition"
        plutil -replace шаги.0.аргументы.граф -json "$(cat "$candidate")" "$definition"
        plutil -convert json "$definition"
        bash "$translator" "$modules" "$fault_dir/перевод" "$definition" "$dir/СверкаГрафа.swift"
        for row in 1 2 3; do
            for col in 0 1 2 3; do printf '[%d,%d]\n' "$row" "$col"; done
        done > "$fault_dir/область"
        printf '%s\n' 0 0 1 0 0 0 0 1 0 0 0 2 > "$fault_dir/ожидания"
        for runner in "$stage/release/граф" "$fault_dir/перевод/граф"; do
            "$runner" "$definition" < "$fault_dir/область" | cmp - "$fault_dir/ожидания"
        done
        cp -R "$fault_app" "$fault_dir/Повтор.app"
        cp "$candidate" "$fault_dir/Повтор.app/Contents/Resources/Приём.fuma"
        codesign --force --sign - --entitlements "$arm/../vz.plist" "$fault_dir/Повтор.app"
        "$fault_dir/Повтор.app/Contents/MacOS/FUMA" --проверить-окно > "$fault_dir/retry"
        grep -qx 'FUMA:WINDOW:METAL:CYCLE:STOP' "$fault_dir/retry"
        [[ $(grep -c '^FUMA:CYCLE:' "$fault_dir/retry") == 1 ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
        [[ $(git -C "$fault_state/память.git" rev-parse HEAD~1) == "$accepted_tip" ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
        cmp "$fault_state/цикл.raw" "$cycle/next-reference.raw"
        git -C "$fault_state/квитанции.git" cat-file blob "${receipt_ref}:cycle.sha256" | cmp - "$resources/Цикл.sha256"
        repaired=$(git -C "$journal" for-each-ref --format='%(refname)' "$transition" | grep -Fxv "$rejected")
        read_decision "$repaired" "$candidate" 1
        # После исправления восстанавливаем SUB7 только из памяти Git.
        final_tip=$(git -C "$fault_state/память.git" rev-parse HEAD)
        receipt_tip=$(git -C "$fault_state/квитанции.git" rev-parse "$receipt_ref")
        final_hash=$(shasum -a 256 "$cycle/next-reference.raw" | cut -d' ' -f1)
        mv "$fault_state/цикл.raw" "$fault_dir/перед-восстановлением.raw"
        "$fault_dir/Повтор.app/Contents/MacOS/FUMA" --проверить-окно > "$fault_dir/холодный"
        grep -qx 'FUMA:WINDOW:METAL:CYCLE:STOP' "$fault_dir/холодный"
        grep -qx "FUMA:CYCLE:RESTORED:$final_hash" "$fault_dir/холодный"
        [[ $(grep -c '^FUMA:CYCLE:' "$fault_dir/холодный") == 1 ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
        if grep -q '^FUMA:VZ:' "$fault_dir/холодный"; then exit 1; fi
        cmp "$fault_state/цикл.raw" "$cycle/next-reference.raw"
        [[ $(git -C "$fault_state/память.git" rev-parse HEAD) == "$final_tip" ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
        [[ $(git -C "$fault_state/квитанции.git" rev-parse "$receipt_ref") == "$receipt_tip" ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
        read_decision "$rejected" "$fault_app/Contents/Resources/Приём.fuma" 2
        read_decision "$repaired" "$candidate" 1
        # В подписанном комплекте остаётся только отпечаток принятого графа.
        replay="$fault_dir/ИзПамяти.app"
        cp -R "$fault_dir/Повтор.app" "$replay"
        plutil -replace CFBundleIdentifier -string org.fum-lab.fuma.vz.cycle-test "$replay/Contents/Info.plist"
        graph_hash=$(shasum -a 256 "$candidate" | cut -d' ' -f1)
        graph_ref="refs/fumos/accepted/$final_hash/$graph_hash"
        git -C "$journal" cat-file blob "$graph_ref" | cmp - "$candidate"
        mv "$replay/Contents/Resources/Приём.fuma" "$fault_dir/вне-комплекта.fuma"
        printf '%s' "$graph_hash" > "$replay/Contents/Resources/accepted-graph.sha256"
        codesign --force --sign - --entitlements "$arm/../vz.plist" "$replay"
        "$replay/Contents/MacOS/FUMA" --проверить-цикл "$fault_state" > "$fault_dir/продолжение"
        grep -Fxq "FUMA:CYCLE:$final_hash:$final_hash" "$fault_dir/продолжение"
        [[ $(git -C "$journal" rev-parse HEAD) == "$final_tip" ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
        cmp "$fault_state/цикл.raw" "$cycle/next-reference.raw"
        # Отдельная копия моделирует обрыв после публикации диска до ссылки графа.
        cut="$fault_dir/разрыв"
        cp -R "$fault_state" "$cut"
        store_git="$cut/память.git"
        oid=$(git -C "$store_git" rev-parse "$graph_ref")
        git -C "$store_git" update-ref -d "$graph_ref" "$oid"
        veto="$fault_dir/ОтказИсточника.app"
        cp -R "$replay" "$veto"
        source_path="$veto/Contents/Resources/Источник.fuma"
        plutil -replace результат -integer 1 "$source_path"
        plutil -convert json "$source_path"
        codesign --force --sign - --entitlements "$arm/../vz.plist" "$veto"
        if "$veto/Contents/MacOS/FUMA" --проверить-цикл "$cut" > "$cut/veto.out" 2> "$cut/veto.err"; then exit 1; fi
        grep -qx 'FUMA:CYCLE:ERROR результат' "$cut/veto.err"
        [[ $(grep -c '^FUMA:VZ:PSCI:OFF' "$cut/veto.out") == 1 ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
        if git -C "$store_git" show-ref --verify --quiet "$graph_ref"; then exit 1; fi
        [[ $(git -C "$store_git" rev-parse HEAD) == "$final_tip" ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
        mv "$cut/цикл.raw" "$cut/исходный.raw"
        "$replay/Contents/MacOS/FUMA" --проверить-цикл "$cut" > "$cut/log"
        grep -Fxq "FUMA:CYCLE:RESTORED:$final_hash" "$cut/log"
        [[ $(grep -c '^FUMA:VZ:PSCI:OFF' "$cut/log") == 1 ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
        grep -Fxq "FUMA:SOURCE:RESTORE:$final_hash:$graph_hash" "$cut/log"
        [[ $(grep -c '^FUMA:CYCLE:' "$cut/log") == 1 ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
        cmp "$cut/цикл.raw" "$cycle/next-reference.raw"
        [[ $(git -C "$store_git" rev-parse HEAD) == "$final_tip" ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
        [[ $(git -C "$store_git" rev-parse --verify "$graph_ref") == "$oid" ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
        [[ $(git -C "$cut/квитанции.git" rev-parse "$receipt_ref") == "$receipt_tip" ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
        # Повреждённая подготовка не должна становиться принятой ссылкой.
        prepared="refs/fumos/prepared/$final_hash/$graph_hash"
        git -C "$store_git" update-ref -d "$graph_ref" "$oid"
        git -C "$store_git" update-ref "$prepared" "$(git -C "$store_git" rev-parse "$rejected")" "$oid"
        if "$replay/Contents/MacOS/FUMA" --проверить-цикл "$cut" > "$cut/bad.out" 2> "$cut/bad.err"; then exit 1; fi
        grep -qx 'FUMA:CYCLE:ERROR история' "$cut/bad.err"
        if grep -q '^FUMA:VZ:' "$cut/bad.out" || git -C "$store_git" show-ref --verify --quiet "$graph_ref"; then exit 1; fi
        git -C "$store_git" update-ref "$prepared" "$oid" "$(git -C "$store_git" rev-parse "$rejected")"
        "$replay/Contents/MacOS/FUMA" --проверить-цикл "$cut" > "$cut/warm"
        grep -Fxq "FUMA:CYCLE:$final_hash:$final_hash" "$cut/warm"
        [[ $(git -C "$store_git" rev-parse --verify "$graph_ref") == "$oid" ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
        [[ $(git -C "$store_git" rev-parse HEAD) == "$final_tip" ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
        # Подмена объекта в отдельной копии не должна разрешить исполнение графа.
        cp -R "$fault_state" "$fault_dir/подмена"
        bad="$fault_dir/подмена/память.git"
        git -C "$bad" update-ref "$graph_ref" "$(git -C "$bad" rev-parse "$rejected")"
        if "$replay/Contents/MacOS/FUMA" --проверить-цикл "$fault_dir/подмена" > "$fault_dir/ошибка.out" 2> "$fault_dir/ошибка.err"; then exit 1; fi
        if grep -q '^FUMA:VZ:' "$fault_dir/ошибка.out"; then exit 1; fi
        grep -qx 'FUMA:CYCLE:ERROR история' "$fault_dir/ошибка.err"
        [[ $(git -C "$bad" rev-parse HEAD) == "$final_tip" ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
        bash "$dir/проверить-историю-окна.sh" "$stage" "$replay_boots"
    fi
fi
if [[ ${FUMA_CHECK_SNAPSHOTS:-0} == 1 ]]; then
    if [[ -n ${FUMA_CYCLE_DIR:-} ]]; then
        bench="$stage/Ввод.app"
        cp -R "$app" "$bench"
        xcrun swiftc -O -parse-as-library -swift-version 6 -strict-concurrency=complete -warnings-as-errors \
            "${cycle_flags[@]}" -D FUMA_DISK_PROFILE -D FUMA_MEDIA_WINDOW "${contract[@]}" "$table" "$arm/../VZ/Машина.swift" \
            "$dir/КомпозицияMetal.swift" "$dir/ДискРедактора.swift" "$dir/ПроверкаСнимков.swift" -o "$bench/Contents/MacOS/FUMA"
        codesign --force --sign - --entitlements "$arm/../vz.plist" "$bench"
        mkdir "$stage/замер"
        "$bench/Contents/MacOS/FUMA" --замер-цикла "$stage/замер" "$app/Contents"
        cmp "$stage/замер/цикл/цикл.raw" "$cycle/meter-six.raw"
    fi
    mkdir "$stage/snapshots"
    cp "$app/Contents/Resources/seed.raw" "$stage/snapshots/live.raw"
    xcrun swiftc -O -parse-as-library -swift-version 6 -strict-concurrency=complete -warnings-as-errors \
        -D FUMA_DISK_PROFILE -D FUMA_MEDIA_WINDOW "${contract[@]}" "$table" "$arm/../VZ/Машина.swift" "$dir/КомпозицияMetal.swift" "$dir/ДискРедактора.swift" \
        "$dir/ПроверкаСнимков.swift" -o "$stage/check"
    codesign --sign - --entitlements "$arm/../vz.plist" "$stage/check"
    "$stage/check" --край-vm "$stage/snapshots" "$app/Contents"
    "$stage/check" "$stage/snapshots" "$app/Contents"
    if [[ ${FUMA_GUEST_TIMING:-0} == 1 ]]; then
        "$stage/flush/граф" "$stage/flush.fuma" < "$stage/snapshots/flush.inputs" > "$stage/flush.actual"
        cmp "$stage/snapshots/flush.expected" "$stage/flush.actual"
        half=0 high=0 count=0
        while read -r a && read -r b; do
            half=$((half+a)); high=$((high+b)); count=$((count+1))
        done < "$stage/flush.actual"
        [[ $count == 577 ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
        echo "Доля FLUSH по FUMA из $count, от 50% $half, от 90% $high"
    fi
fi
if [[ ${FUMA_INSTALL_LAUNCHERS:-auto} == 1 || ( ${FUMA_INSTALL_LAUNCHERS:-auto} == auto && ${FUMA_BUILD_ONLY:-0} != 1 ) ]]; then
    FUMA_VM_APP="$app" bash "$repo/Приложения/FUMA/macOS/script/значки-ярлыков.sh" --установить >&2
fi
echo "$app"
if [[ ${FUMA_BUILD_ONLY:-0} != 1 ]]; then open "$app"; fi
