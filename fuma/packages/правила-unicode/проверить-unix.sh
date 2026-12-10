#!/bin/bash
set -euo pipefail

own=$(cd "$(dirname "$0")" && pwd -P)
repo=$(cd "$own/../../.." && pwd -P)
source_dir="$repo/Приложения/FUMA/Симуляторы/ARM64"
if [[ $# != 2 || ( $1 != arm64 && $1 != x86_64 ) || $2 != /* || -e $2 ]]; then
    printf '%s\n' 'Нужны архитектура arm64 или x86_64 и новый абсолютный каталог результата' >&2
    exit 2
fi
architecture=$1
output=$2
case $(uname -s) in
    Darwin)
        compiler=(xcrun clang -arch "$architecture")
        runner=(/usr/bin/arch "-$architecture")
        if ! "${runner[@]}" /usr/bin/true; then
            printf '%s\n' 'Запуск выбранной архитектуры недоступен' >&2
            exit 2
        fi
        ;;
    Linux)
        host_arch=$(uname -m)
        if [[ $host_arch == aarch64 ]]; then host_arch=arm64; fi
        if [[ $host_arch != "$architecture" ]]; then
            printf '%s\n' 'Запустите проверку на Linux соответствующей архитектуры' >&2
            exit 2
        fi
        compiler=("${CC:-cc}")
        runner=()
        ;;
    *) printf '%s\n' 'Поддерживаются macOS и Linux' >&2; exit 2 ;;
esac
for tool in node jq file; do
    command -v "$tool" >/dev/null || { printf 'Нужна команда %s\n' "$tool" >&2; exit 2; }
done
mkdir -p "$(dirname "$output")"
mkdir "$output"
cat > "$output/main.c" <<'C'
#include <stdio.h>

extern int fuma_check_graph(void);

int main(void) {
    const int result = fuma_check_graph();
    puts(result == 0 ? "FUMA:OK" : "FUMA:NO");
    return result;
}
C

run_case() {
    local name=$1 definition=$2 cases=$3 expected_status=$4 result=0
    node "$source_dir/выпустить-граф-json-a64.mjs" "$definition" "$cases" > "$output/$name.c"
    "${compiler[@]}" -O2 -Wall -Wextra -Werror -I "$source_dir" \
        "$output/main.c" "$output/$name.c" -o "$output/$name"
    file -b "$output/$name" > "$output/$name.file"
    case "$architecture" in
        arm64) grep -E 'arm64|aarch64|ARM aarch64' "$output/$name.file" >/dev/null ;;
        x86_64) grep -E 'x86_64|x86-64' "$output/$name.file" >/dev/null ;;
    esac
    "${runner[@]+"${runner[@]}"}" "$output/$name" > "$output/$name.stdout" || result=$?
    [[ $result == "$expected_status" ]]
    if [[ $expected_status == 0 ]]; then
        printf 'FUMA:OK\n' | cmp - "$output/$name.stdout"
    else
        printf 'FUMA:NO\n' | cmp - "$output/$name.stdout"
    fi
}

run_case catalog "$own/выбрать-кадр.json" "$own/выбрать-кадр-входы.json" 0
run_case normalize "$own/поток-нормализации.json" "$own/нормализация-гость-входы.json" 0
jq '.[0]."ожидание"."выход" = "65,778,"' "$own/нормализация-гость-входы.json" > "$output/bad-expected.json"
run_case bad-expected "$own/поток-нормализации.json" "$output/bad-expected.json" 1
printf 'Unix %s: пять проверок каталога, NFC/NFD и отказ при подмене ожидания\n' "$architecture"
