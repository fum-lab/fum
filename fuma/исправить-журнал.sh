#!/bin/bash
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd -P)
feedback="$root/fuma/packages/обратная-связь"
source "$feedback/состояние-цикла.sh"
package="$root/Прототипы/память-структурирующих-операторов"
language=ru
if [[ ${1:-} == --english ]]; then
    language=en
    shift
fi
message() {
    if [[ $language == en ]]; then echo "$2" >&2; else echo "$1" >&2; fi
}
usage() {
    if [[ $language == en ]]; then
        cat <<'HELP'
bash fuma/repair-journal.sh [program.json]
bash fuma/repair-journal.sh --compare STATE ADDRESS INPUT READY [PROGRAM]
bash fuma/repair-journal.sh --resume RUN_DIRECTORY
bash fuma/repair-journal.sh --retry PROGRAM REJECTION_REPORT
bash fuma/repair-journal.sh --cycle PROGRAM MAX_REPAIRS
bash fuma/repair-journal.sh --resume-cycle REJECTION_DIRECTORY MAX_REPAIRS
bash fuma/repair-journal.sh --next ACCEPTED_DIRECTORY [PROGRAM]

Run the bundled journal example with no arguments. Use trusted files only.
On success stdout contains the path to the checked program.
The original file is preserved. Each run uses a new directory.
HELP
        return
    fi
    cat <<'HELP'
bash fuma/исправить-журнал.sh [программа.json]
bash fuma/исправить-журнал.sh --сравнить состояние адрес ввод готовность [программа.json]
bash fuma/исправить-журнал.sh --продолжить каталог-запуска
bash fuma/исправить-журнал.sh --отказ программа.json отказ.json
bash fuma/исправить-журнал.sh --цикл программа.json предел
bash fuma/исправить-журнал.sh --продолжить-цикл каталог-отказа предел
bash fuma/исправить-журнал.sh --следующий каталог-приёмки [программа.json]

Без аргументов запускает пример из пакета. Используйте доверенные программы.
При успехе выводит путь к итоговой программе. Исходный файл сохраняется.
HELP
}
example=0
limit=0
mode=--исправить-журнал
case ${1:-} in
    --help|-h) usage; exit 0 ;;
    --сравнить|--compare)
        [[ $# == 5 || ( $# == 6 && -f $6 ) ]] || { usage >&2; exit 2; }
        for number in "$2" "$3"; do
            if ! [[ $number =~ ^(0|-?[1-9][0-9]{0,15})$ && $number -ge -9007199254740991 && $number -le 9007199254740991 ]]; then
                message "Нужны целые числа от -9007199254740991 до 9007199254740991" "Use integers from -9007199254740991 to 9007199254740991"
                exit 2
            fi
        done
        [[ ( $4 == true || $4 == false ) && ( $5 == true || $5 == false ) ]] || {
            message "Для ввода и готовности укажите true или false" "INPUT and READY must be true or false"
            exit 2
        }
        example=2
        row="{\"состояние\":$2,\"адрес\":$3,\"ввод\":$4,\"результат\":$5}"
        set -- "${6-$feedback/продолжить-журнал.json}" ;;
    --продолжить|--resume)
        [[ $# == 2 && -d $2 ]] || { usage >&2; exit 2; }
        mode=--продолжить-правку
        shift ;;
    --следующий|--next)
        [[ ( $# == 2 || $# == 3 ) && -d $2 && ( $# == 2 || -f $3 ) ]] || { usage >&2; exit 2; }
        journal_cycle_ready "$2" accepted || {
            message "Нужны итог и приёмка без файлов отказа" "Expected an accepted program and receipt with no rejection files"
            exit 2
        }
        mode=--следующий
        shift ;;
    --продолжить-цикл|--resume-cycle)
        [[ $# == 3 && -d $2 && $3 =~ ^[1-9][0-9]?$ ]] || { usage >&2; exit 2; }
        if ! journal_cycle_ready "$2" rejected; then
            message "Нужен каталог отказа с программой и отчётом без итога" "Expected a rejected program and report with no final result"
            exit 2
        fi
        mode=--исправить-отказ
        # Первая правка уже начнётся по сохранённому отчёту.
        limit=$(( $3 - 1 ))
        set -- "$2/отклонено.json" "$2/отказ.json" ;;
    --цикл|--cycle)
        [[ $# == 3 && -f $2 && $3 =~ ^[1-9][0-9]?$ ]] || { usage >&2; exit 2; }
        limit=$3
        set -- "$2" ;;
    --отказ|--retry)
        [[ $# == 3 && -f $2 && -f $3 ]] || { usage >&2; exit 2; }
        mode=--исправить-отказ
        shift ;;
    -*) usage >&2; exit 2 ;;
    *)
        if [[ $# == 0 ]]; then example=1; set -- "$feedback/продолжить-журнал.json"; fi
        [[ $# == 1 && -f $1 ]] || { usage >&2; exit 2; } ;;
esac
inputs=()
for path in "$@"; do
    [[ $path == /* ]] || path="$PWD/$path"
    inputs+=("$path")
done
if [[ $example == 1 ]]; then inputs+=(--пример); fi
if [[ $example == 2 ]]; then inputs+=(--сравнить "$row"); fi
if ! command -v sha256sum >/dev/null && ! command -v shasum >/dev/null; then
    message "Для запуска требуется sha256sum или shasum" "Install sha256sum or shasum."
    exit 1
fi
for tool in swift swiftc jq mktemp; do
    command -v "$tool" >/dev/null || { message "Для запуска требуется $tool" "Required tool missing: $tool"; exit 1; }
done
swift build --package-path "$package" --product FUMStructuringOperatorMemoryProbe >&2
bin=$(swift build --package-path "$package" --show-bin-path)
mkdir -p "$root/.build"
run=$(mktemp -d "$root/.build/журнал.XXXXXXXX")
directory=$run
run="$directory/run"
attempt=0
while true; do
    message "Каталог запуска $run" "Run directory: $run"
    if bash "$feedback/проверить.sh" "$bin/FUMStructuringOperatorMemoryProbe" "$mode" "$run" "${inputs[@]}" >&2; then
        break
    else
        code=$?
    fi
    if [[ $code == 2 && $attempt -lt $limit ]] && journal_cycle_ready "$run" rejected; then
        inputs=("$run/отклонено.json" "$run/отказ.json")
        mode=--исправить-отказ
        attempt=$((attempt+1))
        run="$directory/retry-$attempt"
        continue
    fi
    message "Проверка завершилась с кодом $code. Итоговая программа не выдана." \
        "Check failed (exit $code). No program was returned."
    if [[ -f $run/отклонено.json && -f $run/отказ.json ]]; then
        message "Отклонённая программа $run/отклонено.json" "Rejected program: $run/отклонено.json"
        message "Отчёт $run/отказ.json" "Rejection report: $run/отказ.json"
    elif [[ $language == en && -f $run/отказ.json ]]; then
        echo "Rejection report: $run/отказ.json" >&2
    fi
    exit "$code"
done
journal_cycle_ready "$run" accepted || exit 1
if [[ $example == 1 ]]; then
    read -r state address original repaired expected < <(
        jq -r '[."вход"."состояние",."вход"."адрес",."до",."после",."ожидание"] | @tsv' "$run/пример.json")
    message "Состояние $state, адрес $address. До исправления $original, после $repaired, ожидание $expected." \
        "State $state, address $address. Before repair $original, after $repaired, expected $expected."
elif [[ $example == 2 ]]; then
    read -r state address original repaired < <(
        jq -r '[."вход"."состояние",."вход"."адрес",."до",."после"] | @tsv' "$run/пример.json")
    message "Состояние $state, адрес $address. До исправления $original, после $repaired." \
        "State $state, address $address. Before repair $original, after $repaired."
fi
if [[ $example != 0 ]]; then
    message "Интерпретатор FUMA и Swift дали одинаковые ответы." "The FUMA interpreter and Swift agreed on both results."
fi
printf '%s\n' "$run/итог.json"
