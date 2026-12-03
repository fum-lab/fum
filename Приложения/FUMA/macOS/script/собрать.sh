#!/bin/bash
# Диагностика сборки всегда идёт в stderr, в том числе при запуске из MCP.
fum_report() {
  local product=$1 profile=$2 previous=$3 elapsed=$4 rc=$5
  printf 'FUMA %s (%s), прежний продукт %s, %s с, код %s\n' \
    "$product" "$profile" "$previous" "$elapsed" "$rc" >&2
  if [[ $previous == да && $elapsed -gt 60 ]]; then
    echo 'Предупреждение FUMA. Проверьте версии SDK, компилятора и параметры. При сопоставимых условиях разберите пересобранные цели и запишите причину в отчёт о привязках.' >&2
  fi
}

fum_recent_objects() {
  local dir=$1 start=$2 map name count seen=0
  # Учитываем только текущую карту. Время с точностью до секунды даёт кандидатов.
  local base=${dir%/FUMA.build/*} config=${dir##*/}
  for map in "$dir"/*.build/Objects-normal/*/*-OutputFileMap.json \
             "$base/Modules.build/$config"/*.build/Objects-normal/*/*-OutputFileMap.json; do
    [[ -s $map ]] || continue
    name=${map##*/}
    count=$(jq -rj 'to_entries[] | select(.key!="") | .value.object, "\u0000"' "$map" |
      xargs -0 stat -f %m | awk -v t="$start" '$1>=t {n++} END {print n+0}') || return 1
    if (( count > 0 )); then
      printf 'Объекты с отметкой времени от начала сборки, %s — %s\n' "${name%-OutputFileMap.json}" "$count" >&2
    fi
    seen=1
  done
  [[ $seen == 1 ]]
}

fum_build() {
  local root=$1 profile=$2 product=$3 app config previous=нет start clock elapsed rc=0
  shift 3
  [[ $root == /* ]] || return 2
  case $profile in debug) config=Debug ;; release) config=Release ;; *) return 2 ;; esac
  app=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P) || return 2
  local args=(build --package-path "$app" --scratch-path "$root" -c "$profile")
  if [[ $product == все ]]; then
    if [[ -x "$root/$profile/fum" && -x "$root/$profile/fum-mcp" ]]; then previous=да; fi
  else
    [[ -n $product && $product != */* ]] || return 2
    args+=(--product "$product")
    if [[ -x "$root/$profile/$product" ]]; then previous=да; fi
  fi
  clock=$(date +%s)
  start=$SECONDS
  swift "${args[@]}" "$@" || rc=$?
  elapsed=$((SECONDS-start))
  fum_report "$product" "$profile" "$previous" "$elapsed" "$rc"
  if [[ $previous == да && $elapsed -gt 60 ]]; then
    fum_recent_objects "$root/out/Intermediates.noindex/FUMA.build/$config" "$clock" ||
      echo 'Сведения об объектах неполны. Для точного сравнения используйте измерить-сборку.sh.' >&2
  fi
  return "$rc"
}

if [[ ${BASH_SOURCE[0]} == "$0" ]]; then
  set -euo pipefail
  [[ $# -ge 3 ]] || { echo 'Нужны абсолютный каталог сборки, debug или release и продукт или все.' >&2; exit 2; }
  fum_build "$@"
fi
