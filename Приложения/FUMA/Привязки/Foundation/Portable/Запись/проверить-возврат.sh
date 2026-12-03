#!/bin/bash
# Запускаем штатную проверку в дочерней оболочке, прерывая её сразу после записи.
set -euo pipefail
runtime=${1:?Нужен путь к fum}
compiled=${2:?Нужен путь к переводу}
work=${3:?Нужен новый каталог}
dir=$(cd "$(dirname "$0")" && pwd -P)
umask 077
mkdir "$work"
case $(uname -s) in
  Darwin) stamp(){ stat -f %m "$1"; } ;;
  Linux) stamp(){ stat -c %Y "$1"; } ;;
  *) exit 2 ;;
esac
for target in "$runtime" "$compiled"; do
  if [[ $target == "$runtime" ]]; then testdir=$work/runtime; else testdir=$work/compiled; fi
  rc=0
  bash -c '
    set -euo pipefail
    target=$1
    shift
    interrupt(){
      "$@" || return 1
      if [[ $1 == "$target" ]]; then
        verify 978307200 || return 1
        return 9
      fi
    }
    source "$0"
  ' "$dir/проверить.sh" "$target" "$runtime" "$compiled" "$testdir" interrupt || rc=$?
  test "$rc" = 9
  test "$(stamp "$testdir/Проба.txt")" = 978393600
  printf 'FUMA\n' | cmp "$testdir/Проба.txt" -
  echo "Foundation/Запись rollback OK"
done
printf 'занято\n' > "$work/Проба.txt"
rc=0
bash "$dir/проверить.sh" "$runtime" "$compiled" "$work" || rc=$?
test "$rc" -ne 0
printf 'занято\n' | cmp "$work/Проба.txt" -
echo "Foundation/Запись occupied OK"
