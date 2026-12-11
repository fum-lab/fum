#!/bin/bash
set -euo pipefail

if [[ $# != 3 || $1 != /* || $2 != /* || $3 != /* || ! -x $1 || ! -x $2 || -e $3 ]]; then
    echo "Использование: $0 /исполняемый/стенд /исполняемый/редактор /новый/каталог" >&2
    exit 64
fi
checker=$1
editor=$2
output=$3
wrapper=$(cd "$(dirname "$0")" && pwd -P)/проверить-выборку-в-Aqua.sh
mkdir "$output"
shasum -a 256 "$checker" "$editor" "$wrapper" > "$output/входы.sha256"

снимок_ресурсов() (
    cd "$(dirname "$editor")"
    for bundle in ./*.bundle; do
        if [[ -d "$bundle" ]]; then
            find -L "$bundle" -type d -print
            find -L "$bundle" -type f -exec shasum -a 256 {} +
        fi
    done
)

проверить_входы() {
    shasum -a 256 -c "$output/входы.sha256" >/dev/null
    снимок_ресурсов | LC_ALL=C sort > "$output/ресурсы.проверка"
    if ! cmp -s "$output/ресурсы.sha256" "$output/ресурсы.проверка"; then
        echo 'Состав или байты ресурсов редактора изменились.' >&2
        return 65
    fi
}

снимок_ресурсов | LC_ALL=C sort > "$output/ресурсы.sha256"
common=(--очередь-appkit --с-предъявлением --рост-истории=24)

for mode in исходная штатная; do
    проверить_входы
    archive="$output/$mode.архив"
    mkdir "$archive"
    options=()
    if [[ $mode == штатная ]]; then
        options=(--штатная-очередь)
    fi
    # Bash 3.2 с nounset допускает раскрытие пустого массива через +.
    bash "$wrapper" "$checker" "$editor" "$archive" ${options[@]+"${options[@]}"} "${common[@]}" \
        2>&1 | tee "$output/$mode.log"
    проверить_входы
done

# Поля stdout стенда сверяются до выпуска таблицы. Включая контроль
# повторённых версий, чтобы неполный отчёт нельзя было принять за замер.
awk '
BEGIN {
    names[1] = "Ожидание до приёма последней клавиши"
    names[2] = "Последняя клавиша каждой серии до квитанции"
    names[3] = "Последнее событие AppKit до квитанции"
}
/Повторено 384 версий\.$/ { replay[FILENAME]++ }
{
    split($0, line, ": ")
    for (i = 1; i <= 3; i++) {
        if (line[1] != names[i]) continue
        if (line[2] !~ /^отсчётов 24, p95 [0-9]+ нс, максимум [0-9]+ нс, первый [0-9]+ нс, последний [0-9]+ нс, разность -?[0-9]+ нс\.$/) {
            invalid = 1
            continue
        }
        split(line[2], fields, ", ")
        for (j = 2; j <= 6; j++) {
            split(fields[j], value, " ")
            metric[FILENAME,i,j] = value[2] + 0
        }
        if (metric[FILENAME,i,2] > metric[FILENAME,i,3] ||
            metric[FILENAME,i,4] > metric[FILENAME,i,3] ||
            metric[FILENAME,i,5] > metric[FILENAME,i,3] ||
            metric[FILENAME,i,5] - metric[FILENAME,i,4] != metric[FILENAME,i,6]) invalid = 1
        found[FILENAME,i]++
    }
}
END {
    for (k = 1; k <= 2; k++) {
        if (replay[ARGV[k]] != 1) invalid = 1
        for (i = 1; i <= 3; i++) if (found[ARGV[k],i] != 1) invalid = 1
    }
    if (invalid) {
        print "Неполная или противоречивая сводка стенда." > "/dev/stderr"
        exit 65
    }
    print "Интервал\tПоказатель\tИсходная, нс\tШтатная, нс\tШтатная минус исходная, нс"
    labels[2]="p95"; labels[3]="максимум"; labels[4]="первый"; labels[5]="последний"; labels[6]="рост"
    for (i = 1; i <= 3; i++) {
        for (j = 2; j <= 6; j++) {
            original = metric[ARGV[1],i,j]
            standard = metric[ARGV[2],i,j]
            printf "%s\t%s\t%.0f\t%.0f\t%.0f\n", names[i], labels[j], original, standard, standard-original
        }
    }
}
' "$output/исходная.log" "$output/штатная.log" > "$output/сравнение.tmp"
mv "$output/сравнение.tmp" "$output/сравнение.tsv"
