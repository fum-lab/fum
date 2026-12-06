#!/bin/bash
# Печатает инвентарь ARM64 со свежим профилем Apple VM и машинными словами графов FUMA.
set -euo pipefail
[[ $# == 1 && -d $1 ]] || { echo "Укажите каталог выпуска AARCHMRS" >&2; exit 2; }
source_dir=$1
p=Приложения/FUMA/Симуляторы/ARM64
build=$(mktemp -d)
trap 'rm -r "$build"' EXIT
export FUMA_QEMU_ARM64=/usr/bin/false

bash "$p/инвентарь-aarchmrs.sh" "$source_dir" --формы > "$build/формы.json"
bash "$p/инвентарь-aarchmrs.sh" "$source_dir" --признаки > "$build/признаки.json"
bash "$p/инвентарь-aarchmrs.sh" "$source_dir" --регистры > "$build/регистры.json"
bash "$p/проверить.sh" --vz-процессор-расширенный --дополнительные-id > "$build/снимок.json"
bash "$p/декодировать-профиль.sh" "$source_dir/Registers.json" "$build/снимок.json" > "$build/профиль.json"
bash fuma/packages/три-исполнителя/ARM64/сверить.sh --формы "$build/формы.json" > "$build/графы.json"
jq -e '[."машинныйКод"."формыПоСловам"[]."слово"]' "$build/графы.json" > "$build/слова.json"

profile_args=(--slurpfile profile "$build/профиль.json" --slurpfile rules "$build/признаки.json")
jq -e "${profile_args[@]}" -f "$p/сверить-профиль-a64.jq" "$build/формы.json" > "$build/условия.json"
jq -e "${profile_args[@]}" --slurpfile instructionWords "$build/слова.json" \
    -f "$p/сверить-профиль-a64.jq" "$build/формы.json" > "$build/условия-слов.json"
jq -e '."слова" | length > 0 and
    all(.[]; any(."формы"[]; ."тип" == "Instruction.Instruction" and ."условие" == true))' \
    "$build/условия-слов.json" >/dev/null

jq -e --arg snapshotMode extra-id --slurpfile live "$build/снимок.json" \
    --slurpfile conditions "$build/условия.json" --slurpfile translation "$build/графы.json" \
    --slurpfile registers "$build/регистры.json" --slurpfile evidence "$p/свидетельства-a64.json" \
    -f "$p/сверить-свидетельства-a64.jq" "$build/формы.json"
