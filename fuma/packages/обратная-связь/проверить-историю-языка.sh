#!/bin/bash
set -euo pipefail
export GIT_NO_REPLACE_OBJECTS=1 GIT_NO_LAZY_FETCH=1
project=Прототипы/память-структурирующих-операторов
example=fuma/packages/обратная-связь/история-без-элемента.fuma
[[ $(shasum -a 256 < "$example" | cut -d' ' -f1) == 9a0bcdb5bc5d93e317b5dd2698a8f33465f2cebd0d679725672e63b7aed81add ]] || exit 3
before=e65c3c124c3ef50d1a774c7b0db4bba8d27d87d7
after=c0212405c56eb143c4c0c67fe431918374d6b3bb
[[ $(git -C "$PWD" rev-parse "$after^") == "$before" ]] || exit 4
for rev in "$before" "$after"; do (
  root=$(mktemp -d)
  trap 'rm -rf -- "$root"' EXIT
  git -C "$PWD" archive "$rev" -- "$project" Приложения/FUMA/Packages/МодельГлифа | tar -xf - -C "$root"
  swift build --package-path "$root/$project" --product FUMStructuringOperatorMemoryProbe -j 2 >&2
  probe="$root/$project/.build/debug/FUMStructuringOperatorMemoryProbe"
  sed 's/"без-элемента"/"путь"/' "$example" > "$root/control.json"
  control=$(printf '%s' '[7,8,9]' | "$probe" исполнить --определение "$root/control.json" --вход текст |
    sed -n 's/.*"значение":"\([^"]*\)".*/\1/p')
  [[ $control == 8 ]] || exit 8
  code=0
  printf '%s' '[7,8,9]' | "$probe" исполнить --определение "$example" --вход текст > "$root/result" 2> "$root/error" || code=$?
  printf '%s %s\n' "$rev" "$code"
  if [[ $rev == "$before" ]]; then
    cat "$root/error" >&2
    [[ $code == 1 && ! -s $root/result ]] || exit 5
    grep -Fx '{"код":"граф","пояснение":"Неизвестная операция или неверная арность"}' "$root/error" >/dev/null
  else
    [[ $code == 0 ]] || exit 6
    value=$(sed -n 's/.*"значение":"\([^"]*\)".*/\1/p' "$root/result")
    [[ $value == '[7,9]' ]] || exit 7
    echo "$value"
  fi
); done
