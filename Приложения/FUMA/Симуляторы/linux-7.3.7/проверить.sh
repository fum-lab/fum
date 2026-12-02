#!/bin/bash
set -euo pipefail
d=.fum-sdk/linux-7.3.7
tool=.fum-sdk/bin/fum-linux
"$tool" --принять-7.3.7 6.12.120 < "$d/console" | cmp "$d/Image" -
"$tool" --принять-7.3.7 7.3.7 < "$d/rebuilt" | cmp "$d/Image" -
if "$tool" --принять-7.3.7 6.12.120 < "$d/rebuilt" >/dev/null 2>&1;then exit 1;fi
for part in CONFIG ABI IMAGE;do
  if awk -v k="FUMA:$part" 'change==1 { $0=(substr($0,1,1)=="A"?"B":"A") substr($0,2);change=0 }
       index($0,k)==1 {change=1} {print}' "$d/rebuilt" |
       "$tool" --принять-7.3.7 7.3.7 >/dev/null 2>&1; then exit 1;fi
done
echo 'Оба образа совпали, четыре отказа подтверждены'
bash Приложения/FUMA/Симуляторы/linux.sh linux --7.3.7
