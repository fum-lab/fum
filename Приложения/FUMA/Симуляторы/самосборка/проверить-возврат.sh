#!/bin/bash
# Проверяет приём в памяти. Файлы отрицательных случаев не создаёт.
set -euo pipefail
dir=.fum-sdk/linux-build
tool=.fum-sdk/bin/fum-linux
check(){ "$tool" --принять-образ; }
check < "$dir/console" | cmp .fum-sdk/linux/Image -
for edit in '/^FUMA:OK/d' '/^FUMA:END/d' '3s/^./!/' 's/^BUILD /OTHER /' ;do
  if sed "$edit" "$dir/console" | check >/dev/null 2>&1; then exit 1;fi
done
if awk 'change==1 { $0=(substr($0,1,1)=="A"?"B":"A") substr($0,2);change=0 }
    /^FUMA:IMAGE/ {change=1} {print}' "$dir/console" | check >/dev/null 2>&1; then exit 1; fi
echo 'Проверено принятие образа и пять отказов'
