#!/bin/bash
# Печатает инвентарь ARM64 со свежим профилем Apple VM и машинными словами графов FUMA.
set -euo pipefail
[[ $# -ge 1 && -d $1 && ( $# == 1 || ( $# == 2 && $2 == --исполнение ) ) ]] ||
    { echo "Укажите каталог выпуска AARCHMRS и при необходимости --исполнение" >&2; exit 2; }
source_dir=$1
p=Приложения/FUMA/Симуляторы/ARM64
source "$p/замеры-vz.sh.inc"
# Проверяем загрузку модуля до сборок и запуска гостевых сценариев.
jq -n --slurpfile actual /dev/null --slurpfile catalog /dev/null \
    -f "$p/сверить-переключения-el1.jq" >/dev/null
bash "$p/проверить-общий-обработчик-svc.sh"
if [[ -n ${FUMA_A64_TIMINGS:-} ]]; then
    [[ "$FUMA_A64_TIMINGS" == /* ]] || { echo "Для FUMA_A64_TIMINGS нужен абсолютный путь" >&2; exit 2; }
    (set -o noclobber; printf 'этап\tсценарий\tартефакт\tсекунды\tuser\tsys\n' > "$FUMA_A64_TIMINGS")
    export FUMA_A64_TIMINGS
fi
build=$(mktemp -d)
trap 'rm -r "$build"' EXIT
export FUMA_QEMU_ARM64=/usr/bin/false
jq -e --slurpfile generated "$p/ресурсы-sail-a64.json" '
    if ($generated | length) != 1
        or $generated[0]."схема" != ."схема"
        or $generated[0]."источник" != ."источник"
        or ($generated[0]."группы" | type) != "array"
    then error("Ресурсы Sail относятся к другому выпуску ARM64")
    else ."группы" += $generated[0]."группы" end
' "$p/ресурсы-форм-a64.json" > "$build/ресурсы-форм.json"


# Дочерние пробы используют одну свежую сборку только в границах этого прогона.
export FUMA_A64_OUTPUT="$build/гость"
unset FUMA_A64_GRAPH_PROBE
bash "$p/проверить.sh" --подготовить-vz
export FUMA_A64_GRAPH_PROBE="$FUMA_A64_OUTPUT/FUMStructuringOperatorMemoryProbe"

fuma_a64_timed инвентарь AARCHMRS формы bash "$p/инвентарь-aarchmrs.sh" "$source_dir" --формы > "$build/формы.json"
bash "$p/сверить-кодирование-целых.sh" "$build/формы.json" >&2
fuma_a64_timed инвентарь AARCHMRS признаки bash "$p/инвентарь-aarchmrs.sh" "$source_dir" --признаки > "$build/признаки.json"
fuma_a64_timed инвентарь AARCHMRS регистры bash "$p/инвентарь-aarchmrs.sh" "$source_dir" --регистры > "$build/регистры.json"
jq -ne -L "$p" --slurpfile registers "$build/регистры.json" \
    -f "$p/породить-условные-отказы-el0.jq" > "$build/условные-отказы-el0.json"
bash "$p/проверить.sh" --vz-процессор-расширенный --дополнительные-id > "$build/снимок.json"
image_base_id=$(shasum -a 256 < "$FUMA_A64_OUTPUT/vz-cpu.Image" | cut -d' ' -f1)
disk_base_id=$(shasum -a 256 < "$FUMA_A64_OUTPUT/vz-cpu-1.bin" | cut -d' ' -f1)
"${FUMA_LLVM_BIN:-/opt/homebrew/opt/llvm/bin}/llvm-objdump" -d "$FUMA_A64_OUTPUT/vz-cpu.o" |
    awk '$3 == "mrs" && $5 ~ /^(ID_AA64|MIDR_EL1$)/ {print $5, $2}' |
    LC_ALL=C sort -u > "$build/базовые-id.tsv"
jq -Rn '[inputs | split(" ") | {"регистр":.[0],"слово":.[1]}]' < "$build/базовые-id.tsv" |
    jq -e --slurpfile expected "$p/базовые-регистры-id.json" '. == $expected[0]' >/dev/null
bash "$p/проверить.sh" --vz-процессор-расширенный --полный-снимок-id > "$build/снимок-id.json"
image_id=$(shasum -a 256 < "$FUMA_A64_OUTPUT/vz-cpu.Image" | cut -d' ' -f1)
disk_id=$(shasum -a 256 < "$FUMA_A64_OUTPUT/vz-cpu-1.bin" | cut -d' ' -f1)
bash "$p/проверить.sh" --vz-процессор-расширенный --снимок-системных-регистров-el1 > "$build/снимок-системных.json"
image_system=$(shasum -a 256 < "$FUMA_A64_OUTPUT/vz-cpu.Image" | cut -d' ' -f1)
disk_system=$(shasum -a 256 < "$FUMA_A64_OUTPUT/vz-cpu-1.bin" | cut -d' ' -f1)
bash "$p/декодировать-профиль.sh" "$source_dir/Registers.json" "$build/снимок.json" > "$build/профиль.json"
bash "$p/проверить.sh" --vz-процессор-расширенный --управляющие-и-ctr > "$build/управляющие.json"
bash "$p/декодировать-профиль.sh" "$source_dir/Registers.json" "$build/управляющие.json" > "$build/профиль-управляющих.json"
fuma_a64_timed графы FUMA четыре-исполнителя bash fuma/packages/три-исполнителя/ARM64/сверить.sh --формы "$build/формы.json" > "$build/графы.json"
jq -e '[."машинныйКод"."формыПоСловам"[]."слово"]' "$build/графы.json" > "$build/слова.json"

bash "$p/проверить.sh" --vz-дерево-устройств --квитанция-gic > "$build/gic.json"
profile_args=(--slurpfile profile "$build/профиль.json" --slurpfile rules "$build/признаки.json"
    --slurpfile gic "$build/gic.json")
jq -e "${profile_args[@]}" -f "$p/сверить-профиль-a64.jq" "$build/формы.json" > "$build/условия.json"
# Подмена только Rn исключает алиас BFC, сохраняя основную форму BFM.
jq -e '. + ["33180fe3","b3581fe3","33180c23","b3581c23","331863e3"] | unique' \
    "$build/слова.json" > "$build/слова-с-контролем.json"
jq -e "${profile_args[@]}" --slurpfile instructionWords "$build/слова-с-контролем.json" \
    -f "$p/сверить-профиль-a64.jq" "$build/формы.json" > "$build/условия-слов.json"
jq -e '."слова" | length > 0 and
    all(.[]; any(."формы"[]; ."тип" == "Instruction.Instruction" and ."условие" == true))' \
    "$build/условия-слов.json" >/dev/null
jq -e '
    ."признаки".FEAT_ASMv8p2 as $feature
    | INDEX(."слова"[]; ."слово") as $words
    | all(["33180fe3","b3581fe3","33180c23","b3581c23","331863e3"][];
        . as $word
        | [$words[$word]."формы"[] | select(."путь"[-1]=="BFC")] as $alias
        | [$words[$word]."формы"[] | select(."тип"=="Instruction.Instruction")] as $base
        | ($word | IN("33180fe3","b3581fe3","331863e3")) as $zero
        | ($base | length) == 1 and $base[0]."условие" == true
          and ($base[0]."путь"[-1] | startswith("BFM_"))
          and ($alias | length) == 1
          and $alias[0]."предпочтениеАлиаса" == ($word != "331863e3")
          and $alias[0]."условие" == (if $zero then $feature else false end)
          and (if $zero and $feature == null then
              $alias[0]."неизвестныеУсловия" == [{"вид":"признак","имя":"FEAT_ASMv8p2"}]
              else true end))
' "$build/условия-слов.json" >/dev/null

: > "$build/таймер.json"
: > "$build/crc32.json"
: > "$build/crc-el0.json"
: > "$build/extr-el0.json"
: > "$build/ordered-memory-el0.json"
: > "$build/lor-el0.json"
: > "$build/flagm-el0.json"
: > "$build/pauth-data-el0.json"
: > "$build/атомики.json"
: > "$build/ldadd.json"
: > "$build/rcpc2.json"
: > "$build/exclusive-pair.json"
: > "$build/exclusive.json"
: > "$build/swp.json"
: > "$build/ldadd-формы.json"
: > "$build/lse-преобразования.json"
: > "$build/lse-записи.json"
: > "$build/system-aliases-el1.json"
: > "$build/at-permissions.json"
: > "$build/pstate-immediate-el1.json"
: > "$build/pstate-immediate-el0.json"
: > "$build/cntfrq-write.json"
: > "$build/sp-el0.json"
: > "$build/tval-enable.json"
: > "$build/ic-publish-el1.json"
: > "$build/page-remap-el1.json"
: > "$build/gic-initial-sre-el1.json"
: > "$build/gic-priority-el1.json"
: > "$build/gic-apr-el1.json"
: > "$build/debug-bank-el1.json"
: > "$build/debug-all-slots-el1.json"
: > "$build/debug-slots-el1.json"
: > "$build/debug-running-el1.json"
: > "$build/debug-channel-el1.json"
: > "$build/debug-oslock-el1.json"
: > "$build/debug-event-el1.json"
: > "$build/gic-group0-empty-el1.json"
: > "$build/gic-group-enable-el1.json"
: > "$build/gic-bpr-el1.json"
: > "$build/gic-sgi-el1.json"
: > "$build/gic-order0-el1.json"
: > "$build/gic-order-el1.json"
: > "$build/actlr-nmi-el1.json"
: > "$build/el2-register-rejections.json"
: > "$build/at-rejections.json"
: > "$build/tlbi-rejections.json"
: > "$build/banked-rejections.json"
: > "$build/rvbar-el1.json"
: > "$build/расхождения-ras-el1.json"
: > "$build/переключения-el1.json"
: > "$build/system-writes-el1.json"
: > "$build/system-bits-el1.json"
: > "$build/pauth-регистры-el1.json"
: > "$build/общие-регистры-el1.json"
: > "$build/dbgclaim-el1.json"
: > "$build/записи-отладки-el1.json"
: > "$build/таймерное-состояние-el1.json"
: > "$build/dczid-dit-el0.json"
: > "$build/прямые-undefined-mrs-el0.json"
: > "$build/условные-квитанции-el0.json"
: > "$build/переход-листа.json"
: > "$build/сеанс-virtio.json"
: > "$build/прямые-undefined-msr-el0.json"
: > "$build/прямые-undefined-sys-el0.json"
: > "$build/прямые-перехваты-el0.json"
: > "$build/расхождение-rmr-el1.json"
: > "$build/disr-el1.json"
: > "$build/lor-регистры-el1.json"
: > "$build/state-writes-el1.json"
: > "$build/addressed-tlbi-el1.json"
: > "$build/range-tlbi-el1.json"
: > "$build/asid-tlbi-el1.json"
: > "$build/dc-el1.json"
: > "$build/fp16-el1.json"
: > "$build/семантическая-трасса.json"
: > "$build/семантическая-трасса-три.json"
: > "$build/кэш-страницы.json"
: > "$build/smc-el1.json"
: > "$build/debug-instructions-el1.json"
: > "$build/actlr-el1-el0.json"
: > "$build/actlr-write-el1-el0.json"
: > "$build/cas.json"
: > "$build/casp.json"
: > "$build/cas-contention.json"
: > "$build/lse-message.json"
: > "$build/fp16.json"
: > "$build/bfm.json"
: > "$build/bfc.json"
: > "$build/chkfeat.json"
: > "$build/word-el0.json"
: > "$build/logic-el0.json"
: > "$build/unary-el0.json"
: > "$build/carry-el0.json"
: > "$build/stack-el0.json"
: > "$build/add-shift-el0.json"
: > "$build/bitfield-el0.json"
: > "$build/conditional-el0.json"
: > "$build/muldiv-el0.json"
: > "$build/memory-el0.json"
: > "$build/indexed-memory-el0.json"
: > "$build/offset-memory-el0.json"
: > "$build/pair-memory-el0.json"
: > "$build/literal-unpriv-el0.json"
: > "$build/unpriv-permission-el1.json"
: > "$build/cssc-el0.json"
: > "$build/branches-el0.json"
: > "$build/register-branches-el0.json"
: > "$build/pc-addresses-el0.json"
: > "$build/variable-shifts-el0.json"
: > "$build/pac-branches-el0.json"
: > "$build/exception-return-rejection-el0.json"
: > "$build/exception-returns-el1.json"
: > "$build/pauth-lr-rejection-el0.json"
: > "$build/tev-rejection-el0.json"
: > "$build/hbc-rejection-el0.json"
: > "$build/daif.json"
: > "$build/counters.json"
: > "$build/physical-timer-el0.json"
: > "$build/virtual-timer-el0.json"
: > "$build/fp-registers-el0.json"
: > "$build/float2int-el0.json"
: > "$build/simd-logical-el0.json"
: > "$build/simd-arithmetic-el0.json"
: > "$build/simd-compare-el0.json"
: > "$build/simd-shift-el0.json"
: > "$build/simd-product-el0.json"
: > "$build/simd-pair-el0.json"
: > "$build/simd-permute-el0.json"
: > "$build/simd-table-el0.json"
: > "$build/simd-unary-el0.json"
: > "$build/simd-width-el0.json"
: > "$build/simd-signed-el0.json"
: > "$build/simd-accumulate-el0.json"
: > "$build/simd-reduce-el0.json"
: > "$build/simd-fp-reduce-el0.json"
: > "$build/scalar-binary-fp-el0.json"
: > "$build/scalar-unary-fp-el0.json"
: > "$build/scalar-fused-fp-el0.json"
: > "$build/scalar-conditional-fp-el0.json"
: > "$build/scalar-scaled-fp-el0.json"
: > "$build/simd-register-memory-el0.json"
: > "$build/simd-structure-memory-el0.json"
: > "$build/simd-single-memory-el0.json"
: > "$build/simd-immediate-el0.json"
: > "$build/simd-insert-el0.json"
: > "$build/simd-scalar-shift-el0.json"
: > "$build/simd-scalar-pair-el0.json"
: > "$build/simd-scalar-saturation-el0.json"
: > "$build/simd-scalar-fmov-el0.json"
: > "$build/simd-scalar-dup-el0.json"
: > "$build/simd-scalar-same-fp16-el0.json"
: > "$build/simd-vector-same2-el0.json"
: > "$build/bitfield-aliases-el0.json"
: > "$build/wide-moves-and-ror-el0.json"
: > "$build/register-shifts-el0.json"
: > "$build/vector-unary-fp16-el0.json"
: > "$build/vector-binary-fp16-el0.json"
: > "$build/aes-el0.json"
: > "$build/vector-binary-fp32-el0.json"
: > "$build/vector-unary-simd-el0.json"
: > "$build/nzcv-el0.json"
: > "$build/vector-immediate-shifts-el0.json"
: > "$build/mul-aliases-el0.json"
: > "$build/operand-bitfield-aliases-el0.json"
: > "$build/integer-aliases-el0.json"
: > "$build/logical-aliases-el0.json"
: > "$build/addsub-aliases-el0.json"
: > "$build/scalar-saturating-shifts-el0.json"
: > "$build/simd-lane-post-el0.json"
: > "$build/simd-structures-post-el0.json"
: > "$build/simd-byte-regoff-el0.json"
: > "$build/barrier-aliases-el0.json"
: > "$build/wfi-el1.json"
: > "$build/condsel-aliases-el0.json"
: > "$build/esb-hint-el0.json"
: > "$build/sys-rejections-el0.json"
: > "$build/exception-rejections-el0.json"
: > "$build/pauth-hints-el0.json"
: > "$build/barriers-and-hints-el0.json"
: > "$build/exceptions-el0.json"
: > "$build/scalar-unary-simd-el0.json"
: > "$build/scalar-binary-simd-el0.json"
: > "$build/scalar-unary-fp16-el0.json"
: > "$build/sha-rounds-el0.json"
: > "$build/sha512-el0.json"
: > "$build/sha3-bits-el0.json"
: > "$build/sha-schedule-el0.json"
: > "$build/simd-diff-el0.json"
: > "$build/simd-element-el0.json"
: > "$build/simd-scalar-element-el0.json"
: > "$build/simd-fp-element-el0.json"
: > "$build/simd-mixed-element-el0.json"
: > "$build/simd-pair-memory-el0.json"
: > "$build/remaining-memory-el0.json"
: > "$build/cache-el0.json"
: > "$build/rctx-el0.json"
: > "$build/cache-maintenance-el0.json"
: > "$build/cache-pou-el0.json"
: > "$build/thread-registers-el0.json"
: > "$build/tpidrro-rejection-el0.json"
: > "$build/привилегии.jsonl"
: > "$build/проверенные-привилегии.jsonl"
sve_check=не-запрошена
require_block=false
if [[ ${2:-} == --исполнение ]]; then
    FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" \
        --vz-форма-из-семантики --два-перехода --квитанция > "$build/семантическая-трасса.json"
    FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" \
        --vz-форма-из-семантики --три-перехода --квитанция > "$build/семантическая-трасса-три.json"
    bash "$p/проверить.sh" --vz-дерево-устройств --квитанция-ram > "$build/карта-ram.json"
    bash "$p/проверить.sh" --vz-подкачка-или-пересчёт --окно-fumos "$build/карта-ram.json" \
        --квитанция > "$build/кэш-страницы.json"
    if jq -e '."регистры".ID_AA64PFR0_EL1."слово"[-4:-2]=="00"' "$build/профиль.json" >/dev/null; then
        FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" \
            --vz-smc-el1 --квитанция > "$build/smc-el1.json"
        FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-переключение-векторов-el1 --квитанция > "$build/переключения-el1.json"
        FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-переключение-ttbr0-el1 --квитанция >> "$build/переключения-el1.json"
        FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-переключение-ttbr1-el1 --квитанция >> "$build/переключения-el1.json"
        bash "$p/проверить.sh" --vz-fpen-el1 --квитанция >> "$build/переключения-el1.json"
        FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" \
            --vz-отказы-команд-отладки-el1 --квитанция > "$build/debug-instructions-el1.json"
    fi
    sve_check=неприменима
    FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-привилегии --квитанция >> "$build/привилегии.jsonl"
    if jq -e '."признаки".FEAT_SVE == false' "$build/условия.json" >/dev/null; then
        FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-sve-недоступен --квитанция >> "$build/привилегии.jsonl"
        sve_check=подтверждена
    fi
    jq -ce -L "$p" --arg sve "$sve_check" --slurpfile checks "$build/привилегии.jsonl" \
        -f "$p/сверить-привилегии-vz.jq" "$build/формы.json" > "$build/проверенные-привилегии.jsonl"
    if jq -e 'any(."регистры".ID_AA64ISAR0_EL1."поля"[];
            ."имя" == "CRC32" and ."части" == [{"смещение":16,"ширина":4,"биты":"0001"}])' \
        "$build/профиль.json" >/dev/null; then
        FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-crc32 --квитанция > "$build/crc32-снимок.json"
        jq -ce -L "$p" --slurpfile receipt "$build/crc32-снимок.json" \
            -f "$p/сверить-crc32-vz.jq" "$build/формы.json" > "$build/crc32.json"
        FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-crc-el0 --квитанция > "$build/crc-el0.json"
    fi
    FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-extr-el0 --квитанция > "$build/extr-el0.json"
    FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-упорядоченная-память-el0 --квитанция > "$build/ordered-memory-el0.json"
    if jq -e '[."формы"[] | select(."тип" == "Instruction.Instruction" and
                                  (."путь"[-1] | test("^(LDLAR|STLLR).*_ldstord$")))]
              | length == 8 and all(."условие" == true)' "$build/условия.json" >/dev/null; then
        FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-lor-el0 --квитанция > "$build/lor-el0.json"
    fi
    if jq -e '."признаки".FEAT_FlagM == true' "$build/условия.json" >/dev/null; then
        FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-flagm-el0 --квитанция > "$build/flagm-el0.json"
    fi
    if jq -e '."признаки".FEAT_GICv3 == true' "$build/условия.json" >/dev/null; then
        FUMA_A64_GRAPH_FORMS="$build/формы.json" \
            bash "$p/проверить.sh" --журнал-таймера --захват-только-vz --квитанция > "$build/таймер.json"
        jq -e '."прямаяКодировка" == true' "$build/таймер.json" >/dev/null
    fi
    FUMA_A64_GRAPH_FORMS="$build/формы.json" \
        bash "$p/проверить.sh" --vz-атомики-ram --квитанция > "$build/атомики-снимок.json"
    FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-exclusive-ram --квитанция > "$build/exclusive.json"
    FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-exclusive-pair-ram --квитанция > "$build/exclusive-pair.json"
    if jq -e '."признаки".FEAT_LRCPC2 == true' "$build/условия.json" >/dev/null; then
        FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-rcpc2-ram --квитанция > "$build/rcpc2.json"
    fi
    if jq -e '."признаки".FEAT_LSE == true' "$build/условия.json" >/dev/null; then
        FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-ldadd-ram --квитанция > "$build/ldadd.json"
        FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-ldadd-формы-ram --квитанция > "$build/ldadd-формы.json"
        if jq -e '."регистры".ID_AA64PFR0_EL1."слово"[-4:-2]=="00"' "$build/профиль.json" >/dev/null; then
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-чтение-actlr-el1-el0 --квитанция > "$build/actlr-el1-el0.json"
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-отказы-регистров-el2-на-el1 --квитанция > "$build/el2-register-rejections.json"
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-отказы-трансляции-el1 --квитанция > "$build/at-rejections.json"
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-отказы-tlbi-el1 --квитанция > "$build/tlbi-rejections.json"
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-отказы-банков-el1 --квитанция > "$build/banked-rejections.json"
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-расхождение-rvbar-el1 --квитанция > "$build/rvbar-el1.json"
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-расхождения-ras-el1 --квитанция > "$build/расхождения-ras-el1.json"
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-записи-системных-регистров-el1 --квитанция > "$build/system-writes-el1.json"
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-биты-системных-регистров-el1 --квитанция > "$build/system-bits-el1.json"
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-записи-состояния-el1 --квитанция > "$build/state-writes-el1.json"
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-запись-actlr-el1-el0 --квитанция > "$build/actlr-write-el1-el0.json"
        fi
        if jq -e '."регистры".ID_AA64PFR0_EL1."слово"[-4:-2]=="00" and
            ."регистры".ID_AA64PFR1_EL1."слово"[-10:-9]=="0"' "$build/профиль.json" >/dev/null &&
            jq -e '."признаки" | .FEAT_GICv3_NMI == false and .FEAT_GCIE_LEGACY == false' "$build/условия.json" >/dev/null; then
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-отказы-actlr-nmi-el1 --квитанция > "$build/actlr-nmi-el1.json"
        fi
        bash "$p/проверить.sh" --vz-переназначение-страницы-el1 --квитанция > "$build/page-remap-el1.json"
        if jq -e '."признаки" | .FEAT_DPB == true and .FEAT_DPB2 == true' "$build/условия.json" >/dev/null; then
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-обслуживание-кэша-el1 --квитанция > "$build/dc-el1.json"
        fi
        if jq -e '."признаки".FEAT_TLBIOS == true' "$build/условия.json" >/dev/null; then
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-адресные-tlbi-el1 --квитанция > "$build/addressed-tlbi-el1.json"
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-tlbi-asid-el1 --квитанция > "$build/asid-tlbi-el1.json"
            if jq -e '."признаки".FEAT_TLBIRANGE == true' "$build/условия.json" >/dev/null; then
                FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-диапазонные-tlbi-el1 --квитанция > "$build/range-tlbi-el1.json"
            fi
        fi
        bash "$p/проверить.sh" --vz-начальный-sre-el1 --квитанция > "$build/gic-initial-sre-el1.json"
        bash "$p/проверить.sh" --vz-приоритет-gic-el1 --квитанция > "$build/gic-priority-el1.json"
        bash "$p/проверить.sh" --vz-активные-приоритеты-gic-el1 --квитанция > "$build/gic-apr-el1.json"
        bash "$p/проверить.sh" --vz-границы-отладки-el1 --квитанция > "$build/debug-bank-el1.json"
        if jq -e '."регистры".ID_AA64DFR0_EL1."слово" | strings | length == 16 and .[10:11] == "3" and .[12:13] == "5"' "$build/профиль.json" >/dev/null; then
            bash "$p/проверить.sh" --vz-все-слоты-отладки-el1 --квитанция > "$build/debug-all-slots-el1.json"
        bash "$p/проверить.sh" --vz-граница-слотов-отладки-el1 --квитанция > "$build/debug-slots-el1.json"
        fi
        bash "$p/проверить.sh" --vz-отказы-dlr-dspsr-el1 --квитанция > "$build/debug-running-el1.json"
        bash "$p/проверить.sh" --vz-канал-отладки-el1 --квитанция > "$build/debug-channel-el1.json"
        bash "$p/проверить.sh" --vz-блокировка-отладки-el1 --квитанция > "$build/debug-oslock-el1.json"
        bash "$p/проверить.sh" --vz-события-отладки-el1 --квитанция > "$build/debug-event-el1.json"
        bash "$p/проверить.sh" --vz-пустая-группа0-gic-el1 --квитанция > "$build/gic-group0-empty-el1.json"
        bash "$p/проверить.sh" --vz-разрешение-групп-gic-el1 --квитанция > "$build/gic-group-enable-el1.json"
        bash "$p/проверить.sh" --vz-бинарная-точка-gic-el1 --квитанция > "$build/gic-bpr-el1.json"
        bash "$p/проверить.sh" --vz-sgi-gic-el1 --квитанция > "$build/gic-sgi-el1.json"
        bash "$p/проверить.sh" --vz-арбитраж-группы0-gic-el1 --квитанция > "$build/gic-order0-el1.json"
        bash "$p/проверить.sh" --vz-арбитраж-gic-el1 --квитанция > "$build/gic-order-el1.json"
        bash "$p/проверить.sh" --vz-публикация-кода-ic-el1 --квитанция > "$build/ic-publish-el1.json"
        bash "$p/проверить.sh" --vz-чтение-tval-el1 --квитанция > "$build/tval-enable.json"
        bash "$p/проверить.sh" --vz-доступ-sp-el0 --квитанция > "$build/sp-el0.json"
        bash "$p/проверить.sh" --vz-запрет-записи-частоты --квитанция > "$build/cntfrq-write.json"
        if jq -e '."признаки" | .FEAT_DIT == true and .FEAT_PAN == true and .FEAT_UAO == true' "$build/условия.json" >/dev/null; then
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-записи-pstate-el1 --квитанция > "$build/pstate-immediate-el1.json"
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-записи-pstate-el0 --квитанция > "$build/pstate-immediate-el0.json"
        fi
        FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-системные-псевдонимы-el1 --квитанция > "$build/system-aliases-el1.json"
        if jq -e '."признаки".FEAT_PAN2 == true' "$build/условия.json" >/dev/null; then
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-права-трансляции-el1 --квитанция > "$build/at-permissions.json"
        fi
        FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-lse-псевдонимы-записи-ram --квитанция > "$build/lse-записи.json"
        FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-lse-преобразования-ram --квитанция > "$build/lse-преобразования.json"
        FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-swp-ram --квитанция > "$build/swp.json"
        FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-cas-ram --квитанция > "$build/cas.json"
        FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-casp-ram --квитанция > "$build/casp.json"
        FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-обмен-lse --квитанция > "$build/lse-message.json"
        FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-конкуренция-cas --квитанция > "$build/cas-contention.json"
    fi
    jq -ce -L "$p" --slurpfile receipt "$build/атомики-снимок.json" \
        -f "$p/кодировать-атомики-vz.jq" "$build/формы.json" > "$build/атомики.json"
    FUMA_A64_GRAPH_FORMS="$build/формы.json" \
        bash "$p/проверить.sh" --vz-fp16-отказы > "$build/fp16-снимок.jsonl"
    jq -ce -L "$p" --slurpfile receipts "$build/fp16-снимок.jsonl" \
        -f "$p/кодировать-fp16-vz.jq" "$build/формы.json" > "$build/fp16.json"
    if jq -e 'all(.[]; ."уровеньОтказа" == 0)' "$build/fp16.json" >/dev/null; then
        FUMA_A64_GRAPH_FORMS="$build/формы.json" \
            bash "$p/проверить.sh" --vz-fp16-отказы-el1 > "$build/fp16-el1-снимок.jsonl"
        jq -ce -L "$p" --argjson level 1 --slurpfile receipts "$build/fp16-el1-снимок.jsonl" \
            -f "$p/кодировать-fp16-vz.jq" "$build/формы.json" > "$build/fp16-el1.json"
    fi
    FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-bfm --квитанция > "$build/bfm.json"
    FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-bfc-el0 --квитанция > "$build/bfc.json"
    FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-chkfeat-el0 --квитанция > "$build/chkfeat.json"
    FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-32-битные-формы-el0 --квитанция > "$build/word-el0.json"
    FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-логические-формы-el0 --квитанция > "$build/logic-el0.json"
    FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-однооперандные-формы-el0 --квитанция > "$build/unary-el0.json"
    FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-формы-с-переносом-el0 --квитанция > "$build/carry-el0.json"
    FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-формы-со-стеком-el0 --квитанция > "$build/stack-el0.json"
    FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-арифметика-со-сдвигом-el0 --квитанция > "$build/add-shift-el0.json"
    FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-битовые-поля-el0 --квитанция > "$build/bitfield-el0.json"
    FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-условные-формы-el0 --квитанция > "$build/conditional-el0.json"
    FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-умножение-и-деление-el0 --квитанция > "$build/muldiv-el0.json"
    FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-память-el0 --квитанция > "$build/memory-el0.json"
    FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-индексация-el0 --квитанция > "$build/indexed-memory-el0.json"
    FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-смещения-el0 --квитанция > "$build/offset-memory-el0.json"
    FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-пары-el0 --квитанция > "$build/pair-memory-el0.json"
    FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-литералы-и-ldtr-el0 --квитанция > "$build/literal-unpriv-el0.json"
    FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-ldtr-права-el1 --квитанция > "$build/unpriv-permission-el1.json"
    FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-переходы-el0 --квитанция > "$build/branches-el0.json"
    FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-регистровые-переходы-el0 --квитанция > "$build/register-branches-el0.json"
    FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-адреса-pc-el0 --квитанция > "$build/pc-addresses-el0.json"
    FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-переменные-сдвиги-el0 --квитанция > "$build/variable-shifts-el0.json"
    if jq -e '."признаки" | .FEAT_PAuth == true and .FEAT_LRCPC == true' "$build/условия.json" >/dev/null; then
        FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-оставшаяся-память-el0 --квитанция > "$build/remaining-memory-el0.json"
    fi
    FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-общие-регистры-el1 --квитанция > "$build/общие-регистры-el1.json"
    FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-запись-disr-el1 --квитанция > "$build/disr-el1.json"
    bash "$p/проверить.sh" --vz-dbgclaim-el1 --квитанция > "$build/dbgclaim-el1.json"
    bash "$p/проверить.sh" --vz-записи-отладки-el1 --квитанция > "$build/записи-отладки-el1.json"
    bash "$p/проверить.sh" --vz-таймерное-состояние-el1 --квитанция > "$build/таймерное-состояние-el1.json"
    bash "$p/проверить.sh" --vz-прямые-undefined-mrs-el0 --квитанция > "$build/прямые-undefined-mrs-el0.json"
    bash "$p/проверить.sh" --vz-прямые-undefined-msr-el0 --квитанция > "$build/прямые-undefined-msr-el0.json"
    bash "$p/проверить.sh" --vz-прямые-undefined-sys-el0 --квитанция > "$build/прямые-undefined-sys-el0.json"
    bash "$p/проверить.sh" --vz-прямые-перехваты-el0 --квитанция > "$build/прямые-перехваты-el0.json"
    jq -r 'keys[]' "$build/условные-отказы-el0.json" |
        while IFS= read -r scenario; do
            FUMA_A64_CONDITIONAL_CASES="$build/условные-отказы-el0.json" \
                bash "$p/проверить.sh" "--vz-$scenario" --квитанция |
                jq -ce --arg scenario "$scenario" '{($scenario):.}' || exit
        done | jq -se 'add' > "$build/условные-квитанции-el0.json"
    if jq -e '."признаки".FEAT_DIT == true' "$build/условия.json" >/dev/null; then
        bash "$p/проверить.sh" --vz-dczid-dit-el0 --квитанция > "$build/dczid-dit-el0.json"
    fi
    FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-расхождение-rmr-el1 --квитанция > "$build/расхождение-rmr-el1.json"
    if jq -e '.LORID_EL1 == "0000000000000000"' "$build/снимок-системных.json" >/dev/null; then
        bash "$p/проверить.sh" --vz-lor-регистры-el1 --квитанция > "$build/lor-регистры-el1.json"
    fi
    if jq -e '."признаки".FEAT_PAuth == true' "$build/условия.json" >/dev/null; then
        FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-регистры-pauth-el1 --квитанция > "$build/pauth-регистры-el1.json"
        FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-pauth-данные-el0 --квитанция > "$build/pauth-data-el0.json"
        FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-pac-переходы-el0 --квитанция > "$build/pac-branches-el0.json"
        FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-возвраты-исключений-el0 --квитанция > "$build/exception-return-rejection-el0.json"
        FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-возвраты-исключений-el1 --квитанция > "$build/exception-returns-el1.json"
    fi
    if jq -e '."признаки".FEAT_PAuth_LR == false' "$build/условия.json" >/dev/null; then
        FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-pauth-lr-отказы-el0 --квитанция > "$build/pauth-lr-rejection-el0.json"
    fi
    if jq -e '."признаки".FEAT_TEV == false' "$build/условия.json" >/dev/null; then
        FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-tev-отказ-el0 --квитанция > "$build/tev-rejection-el0.json"
    fi
    if jq -e '."признаки".FEAT_HBC == false' "$build/условия.json" >/dev/null; then
        FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-hbc-отказ-el0 --квитанция > "$build/hbc-rejection-el0.json"
    fi
    if jq -e '."признаки".FEAT_CSSC == false' "$build/условия.json" >/dev/null; then
        FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-cssc-отказы-el0 --квитанция > "$build/cssc-el0.json"
    fi
    if jq -e --slurpfile live "$build/снимок.json" '
        $live[0].ID_AA64PFR0_EL1[-3:-2] == "0" and
        any(."регистры".SCTLR_EL1."поля"[]; ."имя" == "UMA" and ."части"[0]."биты" == "0")
    ' "$build/профиль-управляющих.json" >/dev/null; then
        FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-daif-el0 --квитанция > "$build/daif.json"
    fi
    if jq -e --slurpfile live "$build/снимок.json" '
        $live[0].ID_AA64PFR0_EL1[-3:-2] == "0" and
        ([."регистры".CNTKCTL_EL1."поля"[]
          | select(."имя" | IN("EL0PCTEN","EL0VCTEN"))
          | select(."части"[0]."биты" == "0") | ."имя"] | sort) == ["EL0PCTEN","EL0VCTEN"]
    ' "$build/профиль-управляющих.json" >/dev/null; then
        bash "$p/проверить.sh" --vz-счётчики-el0 --квитанция > "$build/counters.json"
    fi
    while read -r field scenario receipt; do
        if jq -e --arg field "$field" --slurpfile live "$build/снимок.json" '
            $live[0].ID_AA64PFR0_EL1[-3:-2] == "0" and
            any(."регистры".CNTKCTL_EL1."поля"[]; ."имя" == $field and ."части"[0]."биты" == "0")
        ' "$build/профиль-управляющих.json" >/dev/null; then
            bash "$p/проверить.sh" "$scenario" --квитанция > "$build/$receipt"
        fi
    done <<'TIMERS'
EL0PTEN --vz-физический-таймер-el0 physical-timer-el0.json
EL0VTEN --vz-виртуальный-таймер-el0 virtual-timer-el0.json
TIMERS
    if jq -e --slurpfile live "$build/снимок.json" '
        $live[0].ID_AA64PFR0_EL1[-3:-2] == "0" and
        any(."регистры".CPACR_EL1."поля"[]; ."имя" == "FPEN" and ."части"[0]."биты" == "11")
    ' "$build/профиль-управляющих.json" >/dev/null; then
        bash "$p/проверить.sh" --vz-fp-регистры-el0 --квитанция > "$build/fp-registers-el0.json"
        if jq -e '[."формы"[] | select(."тип"=="Instruction.Instruction" and
            ."путь"[0:3]==["A64","simd_dp","asimdsame"] and
            (."путь"[-1]|test("^(AND|BIC|ORR|ORN|EOR|BSL|BIT|BIF)_asimdsame_only$")) and
            ."условие"==true)] | length==8' "$build/условия.json" >/dev/null; then
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-логика-simd-el0 --квитанция > "$build/simd-logical-el0.json"
        fi
        if jq -e '[."формы"[] | select(."тип"=="Instruction.Instruction" and
            ."путь"[0:3]==["A64","simd_dp","asimdsame"] and
            (."путь"[-1]|test("^(ADD|SUB|SQADD|SQSUB|UQADD|UQSUB)_asimdsame_only$")) and
            ."условие"==true)] | length==6' "$build/условия.json" >/dev/null; then
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-арифметика-simd-el0 --квитанция > "$build/simd-arithmetic-el0.json"
        fi
        if jq -e '[."формы"[] | select(."тип"=="Instruction.Instruction" and
            ."путь"[0:3]==["A64","simd_dp","asimdsame"] and
            (."путь"[-1]|test("^(SMAX|SMIN|UMAX|UMIN|CMGT|CMGE|CMHI|CMHS|CMEQ|CMTST)_asimdsame_only$")) and
            ."условие"==true)] | length==10' "$build/условия.json" >/dev/null; then
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-сравнения-simd-el0 --квитанция > "$build/simd-compare-el0.json"
        fi
        if jq -e '[."формы"[] | select(."тип"=="Instruction.Instruction" and
            ."путь"[0:3]==["A64","simd_dp","asimdsame"] and
            (."путь"[-1]|test("^[SU]Q?R?SHL_asimdsame_only$")) and
            ."условие"==true)] | length==8' "$build/условия.json" >/dev/null; then
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-сдвиги-simd-el0 --квитанция > "$build/simd-shift-el0.json"
        fi
        if jq -e '[."формы"[] | select(."тип"=="Instruction.Instruction" and
            ."путь"[0:3]==["A64","simd_dp","asimdsame"] and
            (."путь"[-1]|test("^(MUL|MLA|MLS|PMUL|SABD|UABD|SABA|UABA|SQDMULH|SQRDMULH)_asimdsame_only$")) and
            ."условие"==true)] | length==10' "$build/условия.json" >/dev/null; then
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-произведения-simd-el0 --квитанция > "$build/simd-product-el0.json"
        fi
        if jq -e '[."формы"[] | select(."тип"=="Instruction.Instruction" and
            ."путь"[0:3]==["A64","simd_dp","asimdsame"] and
            (."путь"[-1]|test("^(SHADD|SRHADD|SHSUB|UHADD|URHADD|UHSUB|ADDP|SMAXP|SMINP|UMAXP|UMINP)_asimdsame_only$")) and
            ."условие"==true)] | length==11' "$build/условия.json" >/dev/null; then
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-попарные-simd-el0 --квитанция > "$build/simd-pair-el0.json"
        fi
        if jq -e '[."формы"[] | select(."тип"=="Instruction.Instruction" and
            ((."путь"[0:3]==["A64","simd_dp","asimdperm"] and (."путь"[-1]|test("^(UZP1|UZP2|TRN1|TRN2|ZIP1|ZIP2)_asimdperm_only$")))
             or ."путь"==["A64","simd_dp","asimdext","EXT_asimdext_only"]) and
            ."условие"==true)] | length==7' "$build/условия.json" >/dev/null; then
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-перестановки-simd-el0 --квитанция > "$build/simd-permute-el0.json"
        fi
        if jq -e '[."формы"[] | select(."тип"=="Instruction.Instruction" and
            ."путь"[0:3]==["A64","simd_dp","asimdtbl"] and
            ."условие"==true)] | length==8' "$build/условия.json" >/dev/null; then
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-таблицы-simd-el0 --квитанция > "$build/simd-table-el0.json"
        fi
        if jq -e '[."формы"[] | select(."тип"=="Instruction.Instruction" and
            ."путь"[0:3]==["A64","simd_dp","asimdmisc"] and
            (."путь"[-1]|test("^(REV16|REV32|REV64|CNT|RBIT|NOT|CLS|CLZ)_asimdmisc_R$")) and
            ."условие"==true)] | length==8' "$build/условия.json" >/dev/null; then
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-унарные-simd-el0 --квитанция > "$build/simd-unary-el0.json"
        fi
        if jq -e '[."формы"[] | select(."тип"=="Instruction.Instruction" and
            ."путь"[0:3]==["A64","simd_dp","asimdmisc"] and
            (."путь"[-1]|test("^(XTN|SQXTN|SQXTUN|UQXTN|SHLL)_asimdmisc_[NS]$")) and
            ."условие"==true)] | length==5' "$build/условия.json" >/dev/null; then
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-ширина-simd-el0 --квитанция > "$build/simd-width-el0.json"
        fi
        if jq -e '[."формы"[] | select(."тип"=="Instruction.Instruction" and
            ."путь"[0:3]==["A64","simd_dp","asimdmisc"] and
            (."путь"[-1]|test("^(ABS|NEG|SQABS|SQNEG|CMGT|CMGE|CMEQ|CMLE|CMLT)_asimdmisc_[RZ]$")) and
            ."условие"==true)] | length==9' "$build/условия.json" >/dev/null; then
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-знаковые-simd-el0 --квитанция > "$build/simd-signed-el0.json"
        fi
        if jq -e '[."формы"[] | select(."тип"=="Instruction.Instruction" and
            ."путь"[0:3]==["A64","simd_dp","asimdmisc"] and
            (."путь"[-1]|test("^(SADDLP|UADDLP|SADALP|UADALP|SUQADD|USQADD)_asimdmisc_[PR]$")) and
            ."условие"==true)] | length==6' "$build/условия.json" >/dev/null; then
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-накопление-simd-el0 --квитанция > "$build/simd-accumulate-el0.json"
        fi
        if jq -e '[."формы"[] | select(."тип"=="Instruction.Instruction" and
            ."путь"[0:3]==["A64","simd_dp","asimdall"] and
            (."путь"[-1]|test("^(ADDV|SADDLV|UADDLV|SMAXV|SMINV|UMAXV|UMINV)_asimdall_only$")) and
            ."условие"==true)] | length==7' "$build/условия.json" >/dev/null; then
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-свёртки-simd-el0 --квитанция > "$build/simd-reduce-el0.json"
        fi
        if jq -e '[."формы"[] | select(."тип"=="Instruction.Instruction" and
            ."путь"[0:3]==["A64","simd_dp","asimdall"] and
            (."путь"[-1]|test("^F(MIN|MAX)(NM)?V_asimdall_only_(H|SD)$")) and ."условие"==true)] | length==8' "$build/условия.json" >/dev/null; then
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-вещественные-свёртки-simd-el0 --квитанция > "$build/simd-fp-reduce-el0.json"
        fi
        if jq -e '[."формы"[] | select(."тип"=="Instruction.Instruction" and
            ."путь"[0:3]==["A64","simd_dp","floatdp2"] and
            (."путь"[-1]|test("^F(MUL|DIV|ADD|SUB|MAX|MIN|MAXNM|MINNM|NMUL)_[HSD]_floatdp2$")) and ."условие"==true)] | length==27' "$build/условия.json" >/dev/null; then
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-скалярная-арифметика-fp-el0 --квитанция > "$build/scalar-binary-fp-el0.json"
        fi
        if jq -e '[."формы"[] | select(."тип"=="Instruction.Instruction" and
            ."путь"[0:3]==["A64","simd_dp","floatdp1"] and ."условие"==true)] | length==47' "$build/условия.json" >/dev/null; then
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-однооперандные-fp-el0 --квитанция > "$build/scalar-unary-fp-el0.json"
        fi
        if jq -e '[."формы"[] | select(."тип"=="Instruction.Instruction" and
            ."путь"[0:3]==["A64","simd_dp","floatdp3"] and ."условие"==true)] | length==12' "$build/условия.json" >/dev/null; then
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-слитая-арифметика-fp-el0 --квитанция > "$build/scalar-fused-fp-el0.json"
        fi
        if jq -e '[."формы"[] | select(."тип"=="Instruction.Instruction" and
            ."путь"[0:2]==["A64","simd_dp"] and (."путь"[2]|IN("floatcmp","floatccmp","floatsel"))
            and ."условие"==true)] | length==21' "$build/условия.json" >/dev/null; then
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-условные-fp-el0 --квитанция > "$build/scalar-conditional-fp-el0.json"
        fi
        if jq -e '[."формы"[] | select(."тип"=="Instruction.Instruction" and
            ."путь"[0:3]==["A64","simd_dp","float2fix"] and ."условие"==true)] | length==24' "$build/условия.json" >/dev/null; then
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-масштабированные-fp-el0 --квитанция > "$build/scalar-scaled-fp-el0.json"
        fi
        if jq -e '[."формы"[] | select(."тип"=="Instruction.Instruction" and
            ."путь"[0:2]==["A64","ldst"] and (."путь"[-1]|test("^((LDR|STR)_[BHQSD]_ldst_(pos|immpre|immpost)|(LDUR|STUR)_[BHQSD]_ldst_unscaled|(LDR|STR)_(BL|[HQSD])_ldst_regoff)$"))
            and ."условие"==true)] | length==50' "$build/условия.json" >/dev/null; then
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-память-simd-el0 --квитанция > "$build/simd-register-memory-el0.json"
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-структурная-память-simd-el0 --квитанция > "$build/simd-structure-memory-el0.json"
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-поэлементная-память-simd-el0 --квитанция > "$build/simd-single-memory-el0.json"
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-непосредственные-simd-el0 --квитанция > "$build/simd-immediate-el0.json"
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-переносы-simd-el0 --квитанция > "$build/simd-insert-el0.json"
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-скалярные-сдвиги-simd-el0 --квитанция > "$build/simd-scalar-shift-el0.json"
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-скалярные-попарные-simd-el0 --квитанция > "$build/simd-scalar-pair-el0.json"
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-скалярное-насыщение-simd-el0 --квитанция > "$build/simd-scalar-saturation-el0.json"
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-скалярный-fmov-el0 --квитанция > "$build/simd-scalar-fmov-el0.json"
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-скалярный-dup-el0 --квитанция > "$build/simd-scalar-dup-el0.json"
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-скалярные-операции-fp16-el0 --квитанция > "$build/simd-scalar-same-fp16-el0.json"
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-расширенная-векторная-арифметика-el0 --квитанция > "$build/simd-vector-same2-el0.json"
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-алиасы-битовых-полей-el0 --квитанция > "$build/bitfield-aliases-el0.json"
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-широкие-переносы-и-ror-el0 --квитанция > "$build/wide-moves-and-ror-el0.json"
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-регистровые-сдвиги-el0 --квитанция > "$build/register-shifts-el0.json"
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-векторные-унарные-fp16-el0 --квитанция > "$build/vector-unary-fp16-el0.json"
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-векторные-двухоперандные-fp16-el0 --квитанция > "$build/vector-binary-fp16-el0.json"
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-aes-el0 --квитанция > "$build/aes-el0.json"
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-векторные-двухоперандные-fp32-el0 --квитанция > "$build/vector-binary-fp32-el0.json"
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-векторные-унарные-simd-el0 --квитанция > "$build/vector-unary-simd-el0.json"
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-nzcv-el0 --квитанция > "$build/nzcv-el0.json"
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-непосредственные-и-расширенные-псевдонимы-el0 --квитанция > "$build/addsub-aliases-el0.json"
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-логические-псевдонимы-el0 --квитанция > "$build/logical-aliases-el0.json"
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-арифметические-псевдонимы-el0 --квитанция > "$build/integer-aliases-el0.json"
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-операндные-псевдонимы-битовых-полей-el0 --квитанция > "$build/operand-bitfield-aliases-el0.json"
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-псевдонимы-умножения-el0 --квитанция > "$build/mul-aliases-el0.json"
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-непосредственные-сдвиги-векторов-el0 --квитанция > "$build/vector-immediate-shifts-el0.json"
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-скалярные-сдвиги-с-насыщением-el0 --квитанция > "$build/scalar-saturating-shifts-el0.json"
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-элементы-simd-с-постиндексацией-el0 --квитанция > "$build/simd-lane-post-el0.json"
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-структуры-simd-с-постиндексацией-el0 --квитанция > "$build/simd-structures-post-el0.json"
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-регистровое-смещение-байта-simd-el0 --квитанция > "$build/simd-byte-regoff-el0.json"
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-псевдонимы-барьеров-el0 --квитанция > "$build/barrier-aliases-el0.json"
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-wfi-el1 --квитанция > "$build/wfi-el1.json"
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-условные-псевдонимы-el0 --квитанция > "$build/condsel-aliases-el0.json"
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-esb-и-hint-el0 --квитанция > "$build/esb-hint-el0.json"
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-отказы-sys-и-sysl-el0 --квитанция > "$build/sys-rejections-el0.json"
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-отказы-исключений-el0 --квитанция > "$build/exception-rejections-el0.json"
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-подсказки-pauth-el0 --квитанция > "$build/pauth-hints-el0.json"
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-барьеры-и-подсказки-el0 --квитанция > "$build/barriers-and-hints-el0.json"
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-исключения-el0 --квитанция > "$build/exceptions-el0.json"
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-скалярные-унарные-simd-el0 --квитанция > "$build/scalar-unary-simd-el0.json"
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-скалярные-двухоперандные-simd-el0 --квитанция > "$build/scalar-binary-simd-el0.json"
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-скалярные-унарные-fp16-el0 --квитанция > "$build/scalar-unary-fp16-el0.json"
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-раунды-sha-el0 --квитанция > "$build/sha-rounds-el0.json"
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-sha512-el0 --квитанция > "$build/sha512-el0.json"
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-побитовые-операции-sha3-el0 --квитанция > "$build/sha3-bits-el0.json"
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-расписание-sha-el0 --квитанция > "$build/sha-schedule-el0.json"
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-разноширинная-арифметика-simd-el0 --квитанция > "$build/simd-diff-el0.json"
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-арифметика-по-элементу-simd-el0 --квитанция > "$build/simd-element-el0.json"
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-скалярная-арифметика-по-элементу-simd-el0 --квитанция > "$build/simd-scalar-element-el0.json"
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-fp-по-элементу-simd-el0 --квитанция > "$build/simd-fp-element-el0.json"
            if jq -e '."признаки" | .FEAT_DotProd == true and .FEAT_FHM == true and .FEAT_FCMA == true' "$build/условия.json" >/dev/null; then
                FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-смешанная-арифметика-по-элементу-simd-el0 --квитанция > "$build/simd-mixed-element-el0.json"
            fi
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-парная-память-simd-el0 --квитанция > "$build/simd-pair-memory-el0.json"
        fi
        if jq -e '[."формы"[] | select(."тип"=="Instruction.Instruction" and
            ."путь"[0:3]==["A64","simd_dp","float2int"] and ."условие"==true)] | length==83' "$build/условия.json" >/dev/null; then
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-float2int-el0 --квитанция > "$build/float2int-el0.json"
        fi
    fi
    if jq -e --slurpfile live "$build/снимок.json" '
        $live[0].ID_AA64PFR0_EL1[-3:-2] == "0" and
        ([."регистры".SCTLR_EL1."поля"[]
          | select(."имя" | IN("DZE","UCT"))
          | select(."части"[0]."биты" == "0") | ."имя"] | sort) == ["DZE","UCT"]
    ' "$build/профиль-управляющих.json" >/dev/null; then
        bash "$p/проверить.sh" --vz-кэш-el0 --квитанция > "$build/cache-el0.json"
    fi
    if jq -e --slurpfile live "$build/снимок.json" --slurpfile conditions "$build/условия.json" '
        $live[0].ID_AA64PFR0_EL1[-3:-2] == "0" and $conditions[0]."признаки".FEAT_SPECRES == true and
        (."регистры".SCTLR_EL1."слово"[-3:-2] | test("^[0-389ab]$"))
    ' "$build/профиль-управляющих.json" >/dev/null; then
        bash "$p/проверить.sh" --vz-rctx-el0 --квитанция > "$build/rctx-el0.json"
    fi
    if jq -e --slurpfile live "$build/снимок.json" --slurpfile conditions "$build/условия.json" '
        $live[0].ID_AA64PFR0_EL1[-3:-2] == "0" and
        $conditions[0]."признаки".FEAT_DPB == true and $conditions[0]."признаки".FEAT_DPB2 == true and
        any(."регистры".SCTLR_EL1."поля"[]; ."имя" == "UCI" and ."части"[0]."биты" == "0") and
        any(."регистры".CLIDR_EL1."поля"[]; ."имя" == "LoC" and
            (."части"[0]."биты" | IN("001","010","011","100","101","110","111")))
    ' "$build/профиль-управляющих.json" >/dev/null; then
        bash "$p/проверить.sh" --vz-обслуживание-кэша-el0 --квитанция > "$build/cache-maintenance-el0.json"
    fi
    if jq -e --slurpfile live "$build/снимок.json" '
        $live[0].ID_AA64PFR0_EL1[-3:-2] == "0" and
        any(."регистры".SCTLR_EL1."поля"[]; ."имя" == "UCI" and ."части"[0]."биты" == "0") and
        any(."регистры".CTR_EL0."поля"[]; ."имя" == "DIC" and ."части"[0]."биты" == "0")
    ' "$build/профиль-управляющих.json" >/dev/null; then
        bash "$p/проверить.sh" --vz-кэш-pou-el0 --квитанция > "$build/cache-pou-el0.json"
    fi
    if jq -e '.ID_AA64PFR0_EL1[-3:-2] == "0"' "$build/снимок.json" >/dev/null; then
        bash "$p/проверить.sh" --vz-регистры-потока-el0 --квитанция > "$build/thread-registers-el0.json"
        bash "$p/проверить.sh" --vz-запрет-tpidrro-el0 --квитанция > "$build/tpidrro-rejection-el0.json"
    fi
    modes=$(jq -er '.[]."режим" | strings' fuma/packages/три-исполнителя/ARM64/эталоны.json)
    FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" \
        --vz-прямой-переход-листа --квитанция > "$build/переход-листа.json"
    FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" \
        --vz-журнал-сеанса-из-отчётов --квитанция > "$build/сеанс-virtio.json"
    {
        bash "$p/проверить.sh" --графы --vz --квитанция
        while IFS= read -r mode; do
            FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" "$mode" --vz-el0 --квитанция
        done <<< "$modes"
        bash "$p/проверить.sh" --vz-запись --квитанция
        FUMA_A64_GRAPH_FORMS="$build/формы.json" bash "$p/проверить.sh" --vz-запись64 --квитанция
    } > "$build/квитанции.jsonl"
    [[ -s "$build/квитанции.jsonl" ]]
    jq -es --argjson count "$(printf '%s\n' "$modes" | wc -l | tr -d '[:space:]')" '
        . as $receipts | [.[] | select(."уровни" == [1,0] and (has("virtioBlock64") | not))]
        | length == $count and all(.[]; ."прямаяКодировка" == true)
          and ([$receipts[] | select(has("virtioBlock64")) | ."прямаяКодировка"] == [true])
    ' "$build/квитанции.jsonl" >/dev/null
    require_block=true
else
    : > "$build/квитанции.jsonl"
fi

require_observed=false
if [[ -s "$build/таймер.json" ]]; then
    require_observed=true
fi

jq -e --arg snapshotMode extra-id --argjson requireObserved "$require_observed" --slurpfile live "$build/снимок.json" \
    --slurpfile conditions "$build/условия.json" --slurpfile timer "$build/таймер.json" \
    --slurpfile control "$build/профиль-управляющих.json" --slurpfile translation "$build/графы.json" \
    --slurpfile formResources "$build/ресурсы-форм.json" \
    --slurpfile registers "$build/регистры.json" --slurpfile evidence "$p/свидетельства-a64.json" \
    -f "$p/сверить-свидетельства-a64.jq" "$build/формы.json" |
    jq -e --arg sveCheck "$sve_check" --argjson requireBlock "$require_block" --slurpfile receipts "$build/квитанции.jsonl" --slurpfile graphs "$build/графы.json" \
      --slurpfile graphSuite fuma/packages/три-исполнителя/ARM64/эталоны.json \
      -f "$p/сверить-квитанции-графов-vz.jq" |
    jq -e --slurpfile checks "$build/проверенные-привилегии.jsonl" --slurpfile crc32 "$build/crc32.json" --slurpfile crcEL0 "$build/crc-el0.json" --slurpfile extrEL0 "$build/extr-el0.json" --slurpfile orderedMemoryEL0 "$build/ordered-memory-el0.json" --slurpfile lorEL0 "$build/lor-el0.json" --slurpfile flagmEL0 "$build/flagm-el0.json" --slurpfile pauthDataEL0 "$build/pauth-data-el0.json" --slurpfile atomics "$build/атомики.json" --slurpfile ldadd "$build/ldadd.json" --slurpfile rcpc2 "$build/rcpc2.json" --slurpfile exclusivePair "$build/exclusive-pair.json" --slurpfile exclusive "$build/exclusive.json" --slurpfile swp "$build/swp.json" --slurpfile ldaddForms "$build/ldadd-формы.json" --slurpfile el2RegisterRejections "$build/el2-register-rejections.json" --slurpfile atRejections "$build/at-rejections.json" --slurpfile tlbiRejections "$build/tlbi-rejections.json" --slurpfile bankedRejections "$build/banked-rejections.json" --slurpfile actlrRead "$build/actlr-el1-el0.json" --slurpfile actlrWrite "$build/actlr-write-el1-el0.json" --slurpfile actlrNmi "$build/actlr-nmi-el1.json" --slurpfile pageRemap "$build/page-remap-el1.json" --slurpfile gicInitialSRE "$build/gic-initial-sre-el1.json" --slurpfile gicPriority "$build/gic-priority-el1.json" --slurpfile gicAPR "$build/gic-apr-el1.json" --slurpfile debugBank "$build/debug-bank-el1.json" --slurpfile debugRunning "$build/debug-running-el1.json" --slurpfile debugChannel "$build/debug-channel-el1.json" --slurpfile debugOSLock "$build/debug-oslock-el1.json" --slurpfile debugEvent "$build/debug-event-el1.json" --slurpfile gicGroupEmpty "$build/gic-group0-empty-el1.json" --slurpfile gicGroupEnable "$build/gic-group-enable-el1.json" --slurpfile gicBpr "$build/gic-bpr-el1.json" --slurpfile gicSgi "$build/gic-sgi-el1.json" --slurpfile gicOrder0 "$build/gic-order0-el1.json" --slurpfile gicOrder "$build/gic-order-el1.json" --slurpfile icPublication "$build/ic-publish-el1.json" --slurpfile tvalEnable "$build/tval-enable.json" --slurpfile spEL0 "$build/sp-el0.json" --slurpfile cntfrqWrite "$build/cntfrq-write.json" --slurpfile pstateImmediateEL0 "$build/pstate-immediate-el0.json" --slurpfile pstateImmediate "$build/pstate-immediate-el1.json" --slurpfile systemAliases "$build/system-aliases-el1.json" --slurpfile atPermissions "$build/at-permissions.json" --slurpfile lseStores "$build/lse-записи.json" --slurpfile lseTransforms "$build/lse-преобразования.json" --slurpfile cas "$build/cas.json" --slurpfile casp "$build/casp.json" --slurpfile casContention "$build/cas-contention.json" --slurpfile lseMessage "$build/lse-message.json" --slurpfile fp16 "$build/fp16.json" --slurpfile bfm "$build/bfm.json" --slurpfile bfc "$build/bfc.json" --slurpfile chkfeat "$build/chkfeat.json" --slurpfile wordEL0 "$build/word-el0.json" --slurpfile logicEL0 "$build/logic-el0.json" --slurpfile unaryEL0 "$build/unary-el0.json" --slurpfile carryEL0 "$build/carry-el0.json" --slurpfile stackEL0 "$build/stack-el0.json" --slurpfile addShiftEL0 "$build/add-shift-el0.json" --slurpfile bitfieldEL0 "$build/bitfield-el0.json" --slurpfile conditionalEL0 "$build/conditional-el0.json" --slurpfile muldivEL0 "$build/muldiv-el0.json" --slurpfile memoryEL0 "$build/memory-el0.json" --slurpfile indexedMemoryEL0 "$build/indexed-memory-el0.json" --slurpfile offsetMemoryEL0 "$build/offset-memory-el0.json" --slurpfile pairMemoryEL0 "$build/pair-memory-el0.json" --slurpfile literalUnprivEL0 "$build/literal-unpriv-el0.json" --slurpfile unprivPermissionEL1 "$build/unpriv-permission-el1.json" --slurpfile csscEL0 "$build/cssc-el0.json" --slurpfile branchesEL0 "$build/branches-el0.json" --slurpfile registerBranchesEL0 "$build/register-branches-el0.json" --slurpfile pcAddressesEL0 "$build/pc-addresses-el0.json" --slurpfile variableShiftsEL0 "$build/variable-shifts-el0.json" --slurpfile pacBranchesEL0 "$build/pac-branches-el0.json" --slurpfile exceptionReturnRejection "$build/exception-return-rejection-el0.json" --slurpfile exceptionReturnsEL1 "$build/exception-returns-el1.json" --slurpfile pauthLRRejection "$build/pauth-lr-rejection-el0.json" --slurpfile tevRejection "$build/tev-rejection-el0.json" --slurpfile hbcEL0 "$build/hbc-rejection-el0.json" --slurpfile daif "$build/daif.json" --slurpfile counters "$build/counters.json" --slurpfile physicalTimer "$build/physical-timer-el0.json" --slurpfile virtualTimer "$build/virtual-timer-el0.json" --slurpfile fpRegisters "$build/fp-registers-el0.json" --slurpfile float2int "$build/float2int-el0.json" --slurpfile simdLogical "$build/simd-logical-el0.json" --slurpfile simdArithmetic "$build/simd-arithmetic-el0.json" --slurpfile simdCompare "$build/simd-compare-el0.json" --slurpfile simdShift "$build/simd-shift-el0.json" --slurpfile simdProduct "$build/simd-product-el0.json" --slurpfile simdPair "$build/simd-pair-el0.json" --slurpfile simdPermute "$build/simd-permute-el0.json" --slurpfile simdTable "$build/simd-table-el0.json" --slurpfile simdUnary "$build/simd-unary-el0.json" --slurpfile simdWidth "$build/simd-width-el0.json" --slurpfile simdSigned "$build/simd-signed-el0.json" --slurpfile simdAccumulate "$build/simd-accumulate-el0.json" --slurpfile simdReduce "$build/simd-reduce-el0.json" --slurpfile simdFPReduce "$build/simd-fp-reduce-el0.json" --slurpfile scalarFPBinary "$build/scalar-binary-fp-el0.json" --slurpfile scalarFPUnary "$build/scalar-unary-fp-el0.json" --slurpfile scalarFPFused "$build/scalar-fused-fp-el0.json" --slurpfile scalarFPConditional "$build/scalar-conditional-fp-el0.json" --slurpfile scalarFPScaled "$build/scalar-scaled-fp-el0.json" --slurpfile simdRegisterMemory "$build/simd-register-memory-el0.json" --slurpfile simdStructureMemory "$build/simd-structure-memory-el0.json" --slurpfile simdSingleMemory "$build/simd-single-memory-el0.json" --slurpfile simdImmediate "$build/simd-immediate-el0.json" --slurpfile simdInsert "$build/simd-insert-el0.json" --slurpfile simdScalarShift "$build/simd-scalar-shift-el0.json" --slurpfile simdScalarPair "$build/simd-scalar-pair-el0.json" --slurpfile simdScalarSaturation "$build/simd-scalar-saturation-el0.json" --slurpfile scalarFmovImmediate "$build/simd-scalar-fmov-el0.json" --slurpfile scalarDup "$build/simd-scalar-dup-el0.json" --slurpfile scalarSameFP16 "$build/simd-scalar-same-fp16-el0.json" --slurpfile vectorSame2 "$build/simd-vector-same2-el0.json" --slurpfile bitfieldAliases "$build/bitfield-aliases-el0.json" --slurpfile wideMovesAndRor "$build/wide-moves-and-ror-el0.json" --slurpfile registerShifts "$build/register-shifts-el0.json" --slurpfile vectorUnaryFP16 "$build/vector-unary-fp16-el0.json" --slurpfile vectorBinaryFP16 "$build/vector-binary-fp16-el0.json" --slurpfile cryptoAES "$build/aes-el0.json" --slurpfile vectorBinaryFP32 "$build/vector-binary-fp32-el0.json" --slurpfile vectorUnarySIMD "$build/vector-unary-simd-el0.json" --slurpfile nzcv "$build/nzcv-el0.json" --slurpfile addsubAliases "$build/addsub-aliases-el0.json" --slurpfile logicalAliases "$build/logical-aliases-el0.json" --slurpfile integerAliases "$build/integer-aliases-el0.json" --slurpfile operandBitfieldAliases "$build/operand-bitfield-aliases-el0.json" --slurpfile mulAliases "$build/mul-aliases-el0.json" --slurpfile vectorImmediateShifts "$build/vector-immediate-shifts-el0.json" --slurpfile scalarSaturatingShifts "$build/scalar-saturating-shifts-el0.json" --slurpfile simdLanePost "$build/simd-lane-post-el0.json" --slurpfile simdStructuresPost "$build/simd-structures-post-el0.json" --slurpfile simdByteRegoff "$build/simd-byte-regoff-el0.json" --slurpfile barrierAliases "$build/barrier-aliases-el0.json" --slurpfile wfi "$build/wfi-el1.json" --slurpfile condselAliases "$build/condsel-aliases-el0.json" --slurpfile esbHint "$build/esb-hint-el0.json" --slurpfile sysRejections "$build/sys-rejections-el0.json" --slurpfile exceptionRejections "$build/exception-rejections-el0.json" --slurpfile pauthHints "$build/pauth-hints-el0.json" --slurpfile barriersAndHints "$build/barriers-and-hints-el0.json" --slurpfile guestExceptions "$build/exceptions-el0.json" --slurpfile scalarUnarySIMD "$build/scalar-unary-simd-el0.json" --slurpfile scalarBinarySIMD "$build/scalar-binary-simd-el0.json" --slurpfile scalarUnaryFP16 "$build/scalar-unary-fp16-el0.json" --slurpfile cryptoSHARounds "$build/sha-rounds-el0.json" --slurpfile cryptoSHA512 "$build/sha512-el0.json" --slurpfile cryptoSHA3Bits "$build/sha3-bits-el0.json" --slurpfile cryptoSHASchedule "$build/sha-schedule-el0.json" --slurpfile simdDiff "$build/simd-diff-el0.json" --slurpfile simdElement "$build/simd-element-el0.json" --slurpfile simdScalarElement "$build/simd-scalar-element-el0.json" --slurpfile simdFPElement "$build/simd-fp-element-el0.json" --slurpfile simdMixedElement "$build/simd-mixed-element-el0.json" --slurpfile simdPairMemory "$build/simd-pair-memory-el0.json" --slurpfile remainingMemory "$build/remaining-memory-el0.json" --slurpfile cache "$build/cache-el0.json" --slurpfile rctx "$build/rctx-el0.json" --slurpfile cacheMaintenance "$build/cache-maintenance-el0.json" --slurpfile cachePoU "$build/cache-pou-el0.json" --slurpfile threadRegisters "$build/thread-registers-el0.json" --slurpfile tpidrroRejection "$build/tpidrro-rejection-el0.json" '
        (if ($checks | length) == 0 then . else . + {"проверкаПривилегийVZ":$checks} end)
        | if ($crc32 | length) == 0 then . else . + {"проверкаCRC32VZ":$crc32[0]} end
        | if ($crcEL0 | length) == 0 then . else . + {"проверкаCRCнаEL0VZ":$crcEL0[0]} end
        | if ($extrEL0 | length) == 0 then . else . + {"проверкаEXTRнаEL0VZ":$extrEL0[0]} end
        | if ($orderedMemoryEL0 | length) == 0 then . else . + {"проверкаУпорядоченнойПамятиEL0VZ":$orderedMemoryEL0[0]} end
        | if ($lorEL0 | length) == 0 then . else . + {"проверкаLORнаEL0VZ":$lorEL0[0]} end
        | if ($flagmEL0 | length) == 0 then . else . + {"проверкаFlagMнаEL0VZ":$flagmEL0[0]} end
        | if ($pauthDataEL0 | length) == 0 then . else . + {"проверкаPAuthДанныхEL0VZ":$pauthDataEL0[0]} end
        | if ($ldadd | length) == 0 then . else . + {"проверкаLDADDVZ":$ldadd[0]} end
        | if ($rcpc2 | length) == 0 then . else . + {"проверкаRCpc2наEL1VZ":$rcpc2[0]} end
        | if ($exclusivePair | length) == 0 then . else . + {"проверкаПарнойЭксклюзивнойПамятиEL1VZ":$exclusivePair[0]} end
        | if ($exclusive | length) == 0 then . else . + {"проверкаЭксклюзивнойПамятиEL1VZ":$exclusive[0]} end
        | if ($actlrRead | length) == 0 then . else . + {"проверкаЧтенияActlrEL1EL0VZ":$actlrRead[0]} end
        | if ($el2RegisterRejections | length) == 0 then . else . + {"проверкаОтказовРегистровEL2НаEL1VZ":$el2RegisterRejections[0]} end
        | if ($atRejections | length) == 0 then . else . + {"проверкаОтказовТрансляцииEL1VZ":$atRejections[0]} end
        | if ($tlbiRejections | length) == 0 then . else . + {"проверкаОтказовTLBIEL1VZ":$tlbiRejections[0]} end
        | if ($bankedRejections | length) == 0 then . else . + {"проверкаОтказовБанковEL1VZ":$bankedRejections[0]} end
        | if ($actlrWrite | length) == 0 then . else . + {"проверкаЗаписиActlrEL1EL0VZ":$actlrWrite[0]} end
        | if ($actlrNmi | length) == 0 then . else . + {"проверкаОтказовActlrNmiEL1VZ":$actlrNmi[0]} end
        | if ($pageRemap | length) == 0 then . else . + {"проверкаПереназначенияСтраницыEL1VZ":$pageRemap[0]} end
        | if ($gicInitialSRE | length) == 0 then . else . + {"проверкаНачальногоSREEL1VZ":$gicInitialSRE[0]} end
        | if ($gicPriority | length) == 0 then . else . + {"проверкаПриоритетаGICEL1VZ":$gicPriority[0]} end
        | if ($gicAPR | length) == 0 then . else . + {"проверкаАктивныхПриоритетовGICEL1VZ":$gicAPR[0]} end
        | if ($debugBank | length) == 0 then . else . + {"проверкаГраницОтладкиEL1VZ":$debugBank[0]} end
        | if ($debugRunning | length) == 0 then . else . + {"проверкаОтказовDLRDSPSREL1VZ":$debugRunning[0]} end
        | if ($debugChannel | length) == 0 then . else . + {"проверкаКаналаОтладкиEL1VZ":$debugChannel[0]} end
        | if ($debugOSLock | length) == 0 then . else . + {"проверкаБлокировкиОтладкиEL1VZ":$debugOSLock[0]} end
        | if ($debugEvent | length) == 0 then . else . + {"проверкаСобытийОтладкиEL1VZ":$debugEvent[0]} end
        | if ($gicGroupEmpty | length) == 0 then . else . + {"проверкаПустойГруппы0GICEL1VZ":$gicGroupEmpty[0]} end
        | if ($gicGroupEnable | length) == 0 then . else . + {"проверкаРазрешенияГруппGICEL1VZ":$gicGroupEnable[0]} end
        | if ($gicBpr | length) == 0 then . else . + {"проверкаБинарнойТочкиGICEL1VZ":$gicBpr[0]} end
        | if ($gicSgi | length) == 0 then . else . + {"проверкаSGIGICEL1VZ":$gicSgi[0]} end
        | if ($gicOrder0 | length) == 0 then . else . + {"проверкаАрбитражаГруппы0GICEL1VZ":$gicOrder0[0]} end
        | if ($gicOrder | length) == 0 then . else . + {"проверкаАрбитражаGICEL1VZ":$gicOrder[0]} end
        | if ($icPublication | length) == 0 then . else . + {"проверкаПубликацииКодаIcEL1VZ":$icPublication[0]} end
        | if ($tvalEnable | length) == 0 then . else . + {"проверкаЧтенияTvalEL1VZ":$tvalEnable[0]} end
        | if ($spEL0 | length) == 0 then . else . + {"проверкаДоступаSpEL0VZ":$spEL0[0]} end
        | if ($cntfrqWrite | length) == 0 then . else . + {"проверкаЗапретаЗаписиЧастотыVZ":$cntfrqWrite[0]} end
        | if ($pstateImmediateEL0 | length) == 0 then . else . + {"проверкаЗаписейPSTATEEL0VZ":$pstateImmediateEL0[0]} end
        | if ($pstateImmediate | length) == 0 then . else . + {"проверкаЗаписейPSTATEEL1VZ":$pstateImmediate[0]} end
        | if ($systemAliases | length) == 0 then . else . + {"проверкаСистемныхПсевдонимовEL1VZ":$systemAliases[0]} end
        | if ($atPermissions | length) == 0 then . else . + {"проверкаПравТрансляцииEL1VZ":$atPermissions[0]} end
        | if ($lseStores | length) == 0 then . else . + {"проверкаПсевдонимовЗаписиLSEEL1VZ":$lseStores[0]} end
        | if ($lseTransforms | length) == 0 then . else . + {"проверкаАтомарныхПреобразованийEL1VZ":$lseTransforms[0]} end
        | if ($ldaddForms | length) == 0 then . else . + {"проверкаLDADDФормНаEL1VZ":$ldaddForms[0]} end
        | if ($swp | length) == 0 then . else . + {"проверкаSWPнаEL1VZ":$swp[0]} end
        | if ($cas | length) == 0 then . else . + {"проверкаCASнаEL1VZ":$cas[0]} end
        | if ($casp | length) == 0 then . else . + {"проверкаCASPнаEL1VZ":$casp[0]} end
        | if ($lseMessage | length) == 0 then . else . + {"проверкаОбменаLSEVZ":$lseMessage[0]} end
        | if ($casContention | length) == 0 then . else . + {"проверкаКонкуренцииCASVZ":$casContention[0]} end
        | if ($atomics | length) == 0 then . else . + {"проверкаАтомиковVZ":$atomics[0]} end
        | if ($fp16 | length) == 0 then . else . + {"проверкаFP16VZ":$fp16[0]} end
        | if ($bfm | length) == 0 then . else . + {"проверкаBFMVZ":$bfm[0]} end
        | if ($bfc | length) == 0 then . else . + {"проверкаBFCVZ":$bfc[0]} end
        | if ($chkfeat | length) == 0 then . else . + {"проверкаCHKFEATVZ":$chkfeat[0]} end
        | if ($wordEL0 | length) == 0 then . else . + {"проверка32БитныхФормVZ":$wordEL0[0]} end
        | if ($logicEL0 | length) == 0 then . else . + {"проверкаЛогическихФормVZ":$logicEL0[0]} end
        | if ($unaryEL0 | length) == 0 then . else . + {"проверкаОднооперандныхФормVZ":$unaryEL0[0]} end
        | if ($carryEL0 | length) == 0 then . else . + {"проверкаФормСПереносомVZ":$carryEL0[0]} end
        | if ($stackEL0 | length) == 0 then . else . + {"проверкаФормСоСтекомVZ":$stackEL0[0]} end
        | if ($addShiftEL0 | length) == 0 then . else . + {"проверкаАрифметикиСоСдвигомVZ":$addShiftEL0[0]} end
        | if ($bitfieldEL0 | length) == 0 then . else . + {"проверкаБитовыхПолейVZ":$bitfieldEL0[0]} end
        | if ($conditionalEL0 | length) == 0 then . else . + {"проверкаУсловныхФормVZ":$conditionalEL0[0]} end
        | if ($muldivEL0 | length) == 0 then . else . + {"проверкаУмноженияИДеленияVZ":$muldivEL0[0]} end
        | if ($memoryEL0 | length) == 0 then . else . + {"проверкаПамятиVZ":$memoryEL0[0]} end
        | if ($indexedMemoryEL0 | length) == 0 then . else . + {"проверкаИндексацииVZ":$indexedMemoryEL0[0]} end
        | if ($offsetMemoryEL0 | length) == 0 then . else . + {"проверкаСмещенийVZ":$offsetMemoryEL0[0]} end
        | if ($pairMemoryEL0 | length) == 0 then . else . + {"проверкаПарнойПамятиVZ":$pairMemoryEL0[0]} end
        | if ($literalUnprivEL0 | length) == 0 then . else . + {"проверкаЛитераловИLDTRVZ":$literalUnprivEL0[0]} end
        | if ($unprivPermissionEL1 | length) == 0 then . else . + {"проверкаПравLDTRVZ":$unprivPermissionEL1[0]} end
        | if ($csscEL0 | length) == 0 then . else . + {"проверкаОтказовCSSCVZ":$csscEL0[0]} end
        | if ($branchesEL0 | length) == 0 then . else . + {"проверкаПрямыхПереходовVZ":$branchesEL0[0]} end
        | if ($registerBranchesEL0 | length) == 0 then . else . + {"проверкаРегистровыхПереходовVZ":$registerBranchesEL0[0]} end
        | if ($pcAddressesEL0 | length) == 0 then . else . + {"проверкаАдресовPCVZ":$pcAddressesEL0[0]} end
        | if ($variableShiftsEL0 | length) == 0 then . else . + {"проверкаПеременныхСдвиговVZ":$variableShiftsEL0[0]} end
        | if ($pacBranchesEL0 | length) == 0 then . else . + {"проверкаPACПереходовVZ":$pacBranchesEL0[0]} end
        | if ($exceptionReturnRejection | length) == 0 then . else . + {"проверкаОтказовВозвратаVZ":$exceptionReturnRejection[0]} end
        | if ($exceptionReturnsEL1 | length) == 0 then . else . + {"проверкаВозвратаEL1VZ":$exceptionReturnsEL1[0]} end
        | if ($pauthLRRejection | length) == 0 then . else . + {"проверкаОтказовPAuthLRVZ":$pauthLRRejection[0]} end
        | if ($tevRejection | length) == 0 then . else . + {"проверкаОтказаTEVVZ":$tevRejection[0]} end
        | if ($hbcEL0 | length) == 0 then . else . + {"проверкаОтказаHBCVZ":$hbcEL0[0]} end
        | if ($daif | length) == 0 then . else . + {"проверкаDAIFVZ":$daif[0]} end
        | if ($counters | length) == 0 then . else . + {"проверкаСчётчиковVZ":$counters[0]} end
        | if ($physicalTimer | length) == 0 then . else . + {"проверкаФизическогоТаймераEL0VZ":$physicalTimer[0]} end
        | if ($virtualTimer | length) == 0 then . else . + {"проверкаВиртуальногоТаймераEL0VZ":$virtualTimer[0]} end
        | if ($simdLogical | length) == 0 then . else . + {"проверкаЛогикиSIMDEL0VZ":$simdLogical[0]} end
        | if ($simdArithmetic | length) == 0 then . else . + {"проверкаАрифметикиSIMDEL0VZ":$simdArithmetic[0]} end
        | if ($simdCompare | length) == 0 then . else . + {"проверкаСравненийSIMDEL0VZ":$simdCompare[0]} end
        | if ($simdShift | length) == 0 then . else . + {"проверкаСдвиговSIMDEL0VZ":$simdShift[0]} end
        | if ($simdProduct | length) == 0 then . else . + {"проверкаПроизведенийSIMDEL0VZ":$simdProduct[0]} end
        | if ($simdPair | length) == 0 then . else . + {"проверкаПопарныхSIMDEL0VZ":$simdPair[0]} end
        | if ($simdPermute | length) == 0 then . else . + {"проверкаПерестановокSIMDEL0VZ":$simdPermute[0]} end
        | if ($simdTable | length) == 0 then . else . + {"проверкаТаблицSIMDEL0VZ":$simdTable[0]} end
        | if ($simdUnary | length) == 0 then . else . + {"проверкаУнарныхSIMDEL0VZ":$simdUnary[0]} end
        | if ($simdWidth | length) == 0 then . else . + {"проверкаШириныSIMDEL0VZ":$simdWidth[0]} end
        | if ($simdSigned | length) == 0 then . else . + {"проверкаЗнаковыхSIMDEL0VZ":$simdSigned[0]} end
        | if ($simdAccumulate | length) == 0 then . else . + {"проверкаНакопленияSIMDEL0VZ":$simdAccumulate[0]} end
        | if ($simdReduce | length) == 0 then . else . + {"проверкаСвёртокSIMDEL0VZ":$simdReduce[0]} end
        | if ($simdFPReduce | length) == 0 then . else . + {"проверкаВещественныхСвёртокSIMDEL0VZ":$simdFPReduce[0]} end
        | if ($scalarFPBinary | length) == 0 then . else . + {"проверкаСкалярнойАрифметикиFPEL0VZ":$scalarFPBinary[0]} end
        | if ($scalarFPUnary | length) == 0 then . else . + {"проверкаОднооперандныхFPEL0VZ":$scalarFPUnary[0]} end
        | if ($scalarFPFused | length) == 0 then . else . + {"проверкаСлитойАрифметикиFPEL0VZ":$scalarFPFused[0]} end
        | if ($scalarFPConditional | length) == 0 then . else . + {"проверкаУсловныхFPEL0VZ":$scalarFPConditional[0]} end
        | if ($scalarFPScaled | length) == 0 then . else . + {"проверкаМасштабированныхFPEL0VZ":$scalarFPScaled[0]} end
        | if ($simdRegisterMemory | length) == 0 then . else . + {"проверкаПамятиSIMDEL0VZ":$simdRegisterMemory[0]} end
        | if ($simdStructureMemory | length) == 0 then . else . + {"проверкаСтруктурнойПамятиSIMDEL0VZ":$simdStructureMemory[0]} end
        | if ($simdSingleMemory | length) == 0 then . else . + {"проверкаПоэлементнойПамятиSIMDEL0VZ":$simdSingleMemory[0]} end
        | if ($simdImmediate | length) == 0 then . else . + {"проверкаНепосредственныхSIMDEL0VZ":$simdImmediate[0]} end
        | if ($simdInsert | length) == 0 then . else . + {"проверкаПереносовSIMDEL0VZ":$simdInsert[0]} end
        | if ($simdScalarShift | length) == 0 then . else . + {"проверкаСкалярныхСдвиговSIMDEL0VZ":$simdScalarShift[0]} end
        | if ($simdScalarPair | length) == 0 then . else . + {"проверкаСкалярныхПопарныхSIMDEL0VZ":$simdScalarPair[0]} end
        | if ($simdScalarSaturation | length) == 0 then . else . + {"проверкаСкалярногоНасыщенияSIMDEL0VZ":$simdScalarSaturation[0]} end
        | if ($scalarFmovImmediate | length) == 0 then . else . + {"проверкаСкалярногоFMOVEL0VZ":$scalarFmovImmediate[0]} end
        | if ($scalarDup | length) == 0 then . else . + {"проверкаСкалярногоDUPEL0VZ":$scalarDup[0]} end
        | if ($scalarSameFP16 | length) == 0 then . else . + {"проверкаСкалярныхОперацийFP16EL0VZ":$scalarSameFP16[0]} end
        | if ($vectorSame2 | length) == 0 then . else . + {"проверкаРасширеннойВекторнойАрифметикиEL0VZ":$vectorSame2[0]} end
        | if ($bitfieldAliases | length) == 0 then . else . + {"проверкаАлиасовБитовыхПолейEL0VZ":$bitfieldAliases[0]} end
        | if ($wideMovesAndRor | length) == 0 then . else . + {"проверкаШирокихПереносовИROREL0VZ":$wideMovesAndRor[0]} end
        | if ($registerShifts | length) == 0 then . else . + {"проверкаРегистровыхСдвиговEL0VZ":$registerShifts[0]} end
        | if ($vectorUnaryFP16 | length) == 0 then . else . + {"проверкаВекторныхУнарныхFP16EL0VZ":$vectorUnaryFP16[0]} end
        | if ($vectorBinaryFP16 | length) == 0 then . else . + {"проверкаВекторныхДвухоперандныхFP16EL0VZ":$vectorBinaryFP16[0]} end
        | if ($cryptoAES | length) == 0 then . else . + {"проверкаAESEL0VZ":$cryptoAES[0]} end
        | if ($cryptoSHASchedule | length) == 0 then . else . + {"проверкаРасписанияSHAEL0VZ":$cryptoSHASchedule[0]} end
        | if ($cryptoSHA3Bits | length) == 0 then . else . + {"проверкаПобитовыхОперацийSHA3EL0VZ":$cryptoSHA3Bits[0]} end
        | if ($cryptoSHA512 | length) == 0 then . else . + {"проверкаSHA512EL0VZ":$cryptoSHA512[0]} end
        | if ($cryptoSHARounds | length) == 0 then . else . + {"проверкаРаундовSHAEL0VZ":$cryptoSHARounds[0]} end
        | if ($scalarUnaryFP16 | length) == 0 then . else . + {"проверкаСкалярныхУнарныхFP16EL0VZ":$scalarUnaryFP16[0]} end
        | if ($scalarBinarySIMD | length) == 0 then . else . + {"проверкаСкалярныхДвухоперандныхSIMDEL0VZ":$scalarBinarySIMD[0]} end
        | if ($scalarUnarySIMD | length) == 0 then . else . + {"проверкаСкалярныхУнарныхSIMDEL0VZ":$scalarUnarySIMD[0]} end
        | if ($vectorBinaryFP32 | length) == 0 then . else . + {"проверкаВекторныхДвухоперандныхFP32EL0VZ":$vectorBinaryFP32[0]} end
        | if ($vectorUnarySIMD | length) == 0 then . else . + {"проверкаВекторныхУнарныхSIMDEL0VZ":$vectorUnarySIMD[0]} end
        | if ($nzcv | length) == 0 then . else . + {"проверкаNZCVEL0VZ":$nzcv[0]} end
        | if ($addsubAliases | length) == 0 then . else . + {"проверкаНепосредственныхИРасширенныхПсевдонимовEL0VZ":$addsubAliases[0]} end
        | if ($logicalAliases | length) == 0 then . else . + {"проверкаЛогическихПсевдонимовEL0VZ":$logicalAliases[0]} end
        | if ($integerAliases | length) == 0 then . else . + {"проверкаАрифметическихПсевдонимовEL0VZ":$integerAliases[0]} end
        | if ($operandBitfieldAliases | length) == 0 then . else . + {"проверкаОперандныхПсевдонимовБитовыхПолейEL0VZ":$operandBitfieldAliases[0]} end
        | if ($mulAliases | length) == 0 then . else . + {"проверкаПсевдонимовУмноженияEL0VZ":$mulAliases[0]} end
        | if ($vectorImmediateShifts | length) == 0 then . else . + {"проверкаНепосредственныхСдвиговВекторовEL0VZ":$vectorImmediateShifts[0]} end
        | if ($scalarSaturatingShifts | length) == 0 then . else . + {"проверкаСкалярныхСдвиговСНасыщениемEL0VZ":$scalarSaturatingShifts[0]} end
        | if ($simdLanePost | length) == 0 then . else . + {"проверкаЭлементовSIMDСПостиндексациейEL0VZ":$simdLanePost[0]} end
        | if ($simdStructuresPost | length) == 0 then . else . + {"проверкаСтруктурSIMDСПостиндексациейEL0VZ":$simdStructuresPost[0]} end
        | if ($simdByteRegoff | length) == 0 then . else . + {"проверкаБайтовогоРегистровогоСмещенияEL0VZ":$simdByteRegoff[0]} end
        | if ($barrierAliases | length) == 0 then . else . + {"проверкаПсевдонимовБарьеровEL0VZ":$barrierAliases[0]} end
        | if ($wfi | length) == 0 then . else . + {"проверкаWFIEL1VZ":$wfi[0]} end
        | if ($condselAliases | length) == 0 then . else . + {"проверкаУсловныхПсевдонимовEL0VZ":$condselAliases[0]} end
        | if ($esbHint | length) == 0 then . else . + {"проверкаESBИHINTEL0VZ":$esbHint[0]} end
        | if ($sysRejections | length) == 0 then . else . + {"проверкаОтказовSYSИSYSLEL0VZ":$sysRejections[0]} end
        | if ($exceptionRejections | length) == 0 then . else . + {"проверкаОтказовИсключенийEL0VZ":$exceptionRejections[0]} end
        | if ($pauthHints | length) == 0 then . else . + {"проверкаПодсказокPAuthEL0VZ":$pauthHints[0]} end
        | if ($barriersAndHints | length) == 0 then . else . + {"проверкаБарьеровИПодсказокEL0VZ":$barriersAndHints[0]} end
        | if ($guestExceptions | length) == 0 then . else . + {"проверкаИсключенийEL0VZ":$guestExceptions[0]} end
        | if ($simdDiff | length) == 0 then . else . + {"проверкаРазношириннойАрифметикиSIMDEL0VZ":$simdDiff[0]} end
        | if ($simdElement | length) == 0 then . else . + {"проверкаАрифметикиПоЭлементуSIMDEL0VZ":$simdElement[0]} end
        | if ($simdScalarElement | length) == 0 then . else . + {"проверкаСкалярнойАрифметикиПоЭлементуSIMDEL0VZ":$simdScalarElement[0]} end
        | if ($simdFPElement | length) == 0 then . else . + {"проверкаFPПоЭлементуSIMDEL0VZ":$simdFPElement[0]} end
        | if ($simdMixedElement | length) == 0 then . else . + {"проверкаСмешаннойАрифметикиПоЭлементуSIMDEL0VZ":$simdMixedElement[0]} end
        | if ($simdPairMemory | length) == 0 then . else . + {"проверкаПарнойПамятиSIMDEL0VZ":$simdPairMemory[0]} end
        | if ($remainingMemory | length) == 0 then . else . + {"проверкаОставшейсяПамятиEL0VZ":$remainingMemory[0]} end
        | if ($float2int | length) == 0 then . else . + {"проверкаПреобразованийFPEL0VZ":$float2int[0]} end
        | if ($fpRegisters | length) == 0 then . else . + {"проверкаРегистровFPEL0VZ":$fpRegisters[0]} end
        | if ($cache | length) == 0 then . else . + {"проверкаКэшаEL0VZ":$cache[0]} end
        | if ($rctx | length) == 0 then . else . + {"проверкаRCTXEL0VZ":$rctx[0]} end
        | if ($cacheMaintenance | length) == 0 then . else . + {"проверкаОбслуживанияКэшаEL0VZ":$cacheMaintenance[0]} end
        | if ($cachePoU | length) == 0 then . else . + {"проверкаКэшаPoUEL0VZ":$cachePoU[0]} end
        | if ($threadRegisters | length) == 0 then . else . + {"проверкаРегистровПотокаEL0VZ":$threadRegisters[0]} end
        | if ($tpidrroRejection | length) == 0 then . else . + {"проверкаЗапретаTPIDRROEL0VZ":$tpidrroRejection[0]} end' |
    jq -e --slurpfile debugAllSlots "$build/debug-all-slots-el1.json" --slurpfile debugSlots "$build/debug-slots-el1.json" --slurpfile debug "$build/debug-instructions-el1.json" \
        --slurpfile smc "$build/smc-el1.json" --slurpfile el1 "$build/fp16-el1.json" --slurpfile trace "$build/семантическая-трасса.json" \
        --slurpfile triple "$build/семантическая-трасса-три.json" --slurpfile pageCache "$build/кэш-страницы.json" '
        (if ($el1 | length) == 1 then . + {"проверкаFP16EL1VZ":$el1[0]} else . end)
        | (if ($trace | length) == 1 then . + {"проверкаСемантическихПереходовVZ":$trace[0]} else . end)
        | (if ($triple | length) == 1 then . + {"проверкаТрёхСемантическихПереходовVZ":$triple[0]} else . end)
        | (if ($pageCache | length) == 1 then . + {"проверкаКэшаСтраницыFUMOSVZ":$pageCache[0]} else . end)
        | (if ($smc | length) == 1 then . + {"проверкаSMCНаEL1VZ":$smc[0]} else . end)
        | (if ($debugAllSlots | length) == 1 then . + {"проверкаВсехСлотовОтладкиEL1VZ":$debugAllSlots[0]} else . end)
        | (if ($debugSlots | length) == 1 then . + {"проверкаГраницыСлотовОтладкиEL1VZ":$debugSlots[0]} else . end)
        | if ($debug | length) == 1 then . + {"проверкаОтказовКомандОтладкиEL1VZ":$debug[0]} else . end' |
    fuma_a64_timed отчёт AARCHMRS покрытие jq -e --slurpfile conditions "$build/условия.json" --slurpfile aliasForms "$build/формы.json" --slurpfile el2RegisterCases "$p/прямые-отказы-el2.json" --slurpfile atRejectionCases "$p/отказы-трансляции-alt-el.json" --slurpfile tlbiRejectionCases "$p/отказы-tlbi-alt-el.json" --slurpfile bankedRejectionCases "$p/отказы-банков-el1.json" --slurpfile registerInventory "$build/регистры.json" -f "$p/сверить-охват-форм-vz.jq" |
    jq -e --slurpfile gic "$build/gic.json" '. + {"наблюдаемыеРегистрыGIC":$gic[0]}' |
    jq -e --arg image "$image_base_id" --arg disk "$disk_base_id" --arg mode --дополнительные-id --argjson count 17 \
        --slurpfile inventory "$build/регистры.json" --slurpfile snapshot "$build/снимок.json" \
        --slurpfile fixture "$p/базовые-регистры-id.json" -f "$p/сверить-чтения-id-vz.jq" |
    jq -e --arg image "$image_id" --arg disk "$disk_id" --arg mode --полный-снимок-id --argjson count 29 \
        --slurpfile inventory "$build/регистры.json" --slurpfile snapshot "$build/снимок-id.json" \
        --slurpfile fixture "$p/дополнительные-регистры-id.json" -f "$p/сверить-чтения-id-vz.jq" |
    jq -e --arg image "$image_system" --arg disk "$disk_system" --arg mode --снимок-системных-регистров-el1 --argjson count 24 \
        --slurpfile inventory "$build/регистры.json" --slurpfile snapshot "$build/снимок-системных.json" \
        --slurpfile fixture "$p/системные-регистры-el1.json" -f "$p/сверить-чтения-id-vz.jq" |
    jq -e --slurpfile catalog "$build/формы.json" --slurpfile cases "$p/расхождения-ras-el1.json" \
        --slurpfile actual "$build/расхождения-ras-el1.json" -f "$p/сверить-расхождения-ras-el1.jq" |
    jq -e --slurpfile actual "$build/rvbar-el1.json" -f "$p/сверить-расхождение-rvbar-el1.jq" |
    jq -e --argjson state false --slurpfile actual "$build/system-writes-el1.json" -f "$p/сверить-записи-системных-регистров-el1.jq" |
    jq -e --argjson state true --slurpfile actual "$build/state-writes-el1.json" -f "$p/сверить-записи-системных-регистров-el1.jq" |
    jq -e --arg kind addressed --slurpfile actual "$build/addressed-tlbi-el1.json" -f "$p/сверить-адресные-tlbi-el1.jq" |
    jq -e --arg kind range --slurpfile actual "$build/range-tlbi-el1.json" -f "$p/сверить-адресные-tlbi-el1.jq" |
    jq -e --arg kind asid --slurpfile actual "$build/asid-tlbi-el1.json" -f "$p/сверить-адресные-tlbi-el1.jq" |
    jq -e --slurpfile actual "$build/dc-el1.json" -f "$p/сверить-обслуживание-кэша-el1.jq" |
    jq -e --slurpfile actual "$build/переключения-el1.json" --slurpfile catalog "$build/формы.json" -f "$p/сверить-переключения-el1.jq" |
    jq -e --slurpfile actual "$build/system-bits-el1.json" --slurpfile catalog "$build/формы.json" \
        -f "$p/сверить-бит-системных-регистров-el1.jq" |
    jq -e --slurpfile actual "$build/pauth-регистры-el1.json" --slurpfile catalog "$build/формы.json" \
        --slurpfile registers "$build/регистры.json" -f "$p/сверить-регистры-pauth-el1.jq" |
    jq -e --slurpfile actual "$build/общие-регистры-el1.json" --slurpfile registers "$build/регистры.json" -f "$p/сверить-общие-регистры-el1.jq" |
    jq -e --slurpfile claim "$build/dbgclaim-el1.json" --slurpfile registers "$build/регистры.json" -f "$p/сверить-dbgclaim-el1.jq" |
    jq -e --slurpfile actual "$build/lor-регистры-el1.json" --slurpfile registers "$build/регистры.json" -f "$p/сверить-lor-el1.jq" |
    jq -e --slurpfile actual "$build/disr-el1.json" --slurpfile registers "$build/регистры.json" -f "$p/сверить-псевдонимы-регистров-el1.jq" |
    jq -e --slurpfile actual "$build/записи-отладки-el1.json" --slurpfile registers "$build/регистры.json" -f "$p/сверить-записи-отладки-el1.jq" |
    jq -e --arg scenario --vz-расхождение-rmr-el1 --arg field проверкаРасхожденияRMREL1VZ --slurpfile actual "$build/расхождение-rmr-el1.json" --slurpfile catalog "$build/формы.json" --slurpfile cases "$p/расхождение-rmr-el1.json" -f "$p/сверить-расхождения-регистров-el1.jq" |
    jq -e --slurpfile forms "$p/формы-зависят-от-реализации-el1.json" -f "$p/отметить-зависимые-от-реализации-el1.jq" |
    jq -e --arg level EL0 --slurpfile forms "$p/формы-зависят-от-реализации-el1.json" -f "$p/отметить-зависимые-от-реализации-el1.jq" |
    jq -e --slurpfile actual "$build/таймерное-состояние-el1.json" --slurpfile positions "$p/позиции-таймерного-состояния-el1.json" -f "$p/сверить-таймерное-состояние-el1.jq" |
    jq -e --slurpfile actual "$build/dczid-dit-el0.json" --slurpfile registers "$build/регистры.json" -f "$p/сверить-dczid-dit-el0.jq" |
    jq -e --slurpfile reads "$build/прямые-undefined-mrs-el0.json" --slurpfile writes "$build/прямые-undefined-msr-el0.json" --slurpfile readCases "$p/прямые-undefined-mrs-el0.json" --slurpfile writeCases "$p/прямые-undefined-msr-el0.json" --slurpfile system "$build/прямые-undefined-sys-el0.json" --slurpfile systemCases "$p/прямые-undefined-sys-el0.json" --slurpfile trap "$build/прямые-перехваты-el0.json" --slurpfile trapCases "$p/прямые-перехваты-el0.json" -f "$p/применить-прямые-undefined-el0.jq" |
    jq -e --slurpfile aliases "$p/псевдонимы-undefined-el0.json" -f "$p/свести-псевдонимы-undefined-el0.jq" |
    jq -e --slurpfile actual "$build/условные-квитанции-el0.json" --slurpfile cases "$build/условные-отказы-el0.json" -f "$p/сверить-условные-отказы-el0.jq" |
    jq -e --slurpfile forms "$build/формы.json" -f "$p/сверить-эффекты-псевдонимов-a64.jq" |
    jq -e -f "$p/сверить-условные-эффекты-a64.jq" |
    jq -e -f "$p/свести-метаданные-привязок-a64.jq" |
    jq -e -L "$p" --slurpfile registers "$build/регистры.json" -f "$p/сверить-условия-профиля-el0-el1.jq" |
    jq -e --arg mode "${2:-}" --slurpfile transition "$build/переход-листа.json" \
        --slurpfile session "$build/сеанс-virtio.json" -f "$p/сверить-сеанс-virtio-a64.jq"
