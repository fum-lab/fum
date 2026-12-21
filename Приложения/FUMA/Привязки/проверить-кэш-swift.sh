#!/bin/bash
set -euo pipefail
fum=${1:?Укажите путь к fum}
base=Приложения/FUMA/Привязки
root=.fum-sdk/arm64-apple-macos27.3/проверка-Swift
for group in Effects RadixExample; do
  (
    xcrun() {
      local i
      for ((i=1; i<=$#; i++)); do
        case ${!i} in
          -module-cache-path|-o) printf '%s ' "${!i}"; i=$((i+1)); printf '%s\n' "${!i}" ;;
        esac
      done
      command xcrun "$@"
    }
    source "$base/проверить-перевод.sh" "$fum" Swift "$group"
  ) | awk -v cache="$root/cache" -v out="$root-$group/перевод" '
    $1=="-module-cache-path" {c++; if ($2!=cache) bad=1}
    $1=="-o" {o++; if ($2!=out) bad=1}
    {print}
    END {if (bad || c!=1 || o!=1) exit 1}'
done
