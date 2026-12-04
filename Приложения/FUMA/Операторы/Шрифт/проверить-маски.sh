#!/bin/bash
# Читаем исходные отсчёты без изменения файлов, выравнивания и масштабирования.
set -euo pipefail
export LC_ALL=C
cd -P "$(dirname "$0")"
root=$(cd -P ../../../.. && pwd)
directory=Приложения/FUMA/Операторы/Шрифт
git_read() {
    GIT_OPTIONAL_LOCKS=0 GIT_NO_LAZY_FETCH=1 GIT_NO_REPLACE_OBJECTS=1 /usr/bin/git -C "$root" "$@"
}
revision=$(git_read rev-parse --verify HEAD)
for file in проверить-маски.sh сравнить-маски.awk контроль.png контуры.png Metal.png; do
    if [[ ! -f $file || -L $file ]] ||
        ! git_read cat-file blob "$revision:$directory/$file" 2>/dev/null | cmp -s "$file" -; then
        printf 'Вход отсутствует в коммите или его байты отличаются: %s\n' "$file" >&2
        exit 2
    fi
done

check() { printf '%s\n' "$1" | awk -v w=3 -v h=2 -v lo=0 -v hi=255 -v lo2=0 -v hi2=255 -f сравнить-маски.awk; }
same='255 0 0 0 0 0'
test "$(check "$same $same" | sed -n '2p')" = "$(printf '50\t1\t1\t1\t0\t0\t0')"
test "$(check "$same 0 255 0 0 0 0" | sed -n '2p')" = "$(printf '50\t1\t1\t0\t2\t0\t0')"
test "$(check '0 0 255 0 0 0 0 0 0 255 0 0' | sed -n '2p')" = "$(printf '50\t1\t1\t0\t2\t1\t1')"
if check "$same" >/dev/null 2>&1; then exit 1; fi
if check "$same $same 0" >/dev/null 2>&1; then exit 1; fi
test "$(check '64 128 191 192 0 255 64 128 191 192 0 255' | cut -f2)" = $'5\n4\n2'
for f in контроль.png контуры.png Metal.png; do
    [[ $(magick identify -format '%wx%h %[opaque]' "$f") == '960x220 True' ]]
done
plane() {
    if [[ $1 == Metal.png ]]; then
        magick "$1" -depth 8 gray:-
    else
        magick "$1" -channel G -separate +channel -depth 8 gray:-
    fi
}
pair() {
    local low=26 high=247
    if [[ $2 == Metal.png ]]; then low=0; high=255; fi
    { plane "$1" && plane "$2"; } | od -An -v -tu1 |
        awk -v w=960 -v h=220 -v lo=26 -v hi=247 -v lo2="$low" -v hi2="$high" -f сравнить-маски.awk |
        awk -v a="$1" -v b="$2" 'BEGIN{OFS="\t"} {print a,b,$0}'
}
printf 'А\tБ\tпорог_процентов\tА_пикселей\tБ_пикселей\tобщих\tразличных\tА_без_соседа_в_Б\tБ_без_соседа_в_А\n'
pair контроль.png контуры.png
pair контроль.png Metal.png
pair контуры.png Metal.png
