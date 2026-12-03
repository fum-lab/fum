#!/bin/bash
# Из корня FUM после обычной полной отладочной сборки в этом же каталоге.
set -euo pipefail
export LC_ALL=C

compare() {
  awk '
    function fail(reason) { print reason > "/dev/stderr"; bad=1; exit 1 }
    $0=="---" { if (after++) fail("Два разделителя"); next }
    {
      stamp=$1 " " $2 " " $3
      sub(/^[^ ]+ [^ ]+ [^ ]+ /,"")
      path=$0
      if (!after) {
        if (path in old) fail("Повтор " path)
        old[path]=stamp
        next
      }
      if (!(path in old)) fail("Новый файл " path)
      changed=(stamp!=old[path])
      delete old[path]
      if (path ~ /[.]swift$/) {
        sources++
        if (!changed) next
        if (path !~ /\/BindAccounts\/Sources\/б[^\/]+[.]swift$/) fail("Лишняя запись " path)
        written++
      } else {
        if (path ~ /[.]o$/) objects++
        if (!changed) next
        if (path ~ /\/Bind[^\/]*-t[.]build\// && path !~ /\/BindAccounts-t[.]build\//)
          fail("Пересобран сосед " path)
        if (path ~ /\/BindAccounts-t[.]build\/.*[.]o$/) hits++
        if (path ~ /[.]o$/) rebuilt++
      }
      print "Изменён",path
    }
    END {
      if (bad) exit 1
      for (p in old) fail("Исчез файл " p)
      if (written!=1 || !hits) fail("Нужны один исходник и пересборка Accounts")
      print "Исходники",written,"из",sources,"объекты",rebuilt,"из",objects
    }'
}

if [[ ${1:-} == --самопроверка ]]; then
  sample=$'1 1 1 /BindAccounts/Sources/б1.swift\n2 1 1 /BindAccounts-t.build/a.o\n3 1 1 /BindAppKit-t.build/b.o'
  good=${sample/1 1 1/1 2 1}
  good=${good/2 1 1/2 2 1}
  printf '%s\n---\n%s\n' "$sample" "$good" | compare
  for bad in "$sample" "${good/3 1 1/3 2 1}" "${good%$'\n'*}" "$good"$'\n4 1 1 /other.o'; do
    if printf '%s\n---\n%s\n' "$sample" "$bad" | compare >/dev/null 2>&1; then exit 1; fi
  done
  echo 'Проверены выборочная сборка, отсутствие правки, сосед, потеря и добавление файла.'
  exit 0
fi

root=${1:?Укажите прежний абсолютный каталог debug}
shift
[[ $root == /* && -x $root/debug/fum-mcp && -x $root/debug/fum ]] || exit 2
out=Приложения/FUMA/Выпуски/SwiftPM/arm64-apple-macos27.3
gen=.fum-sdk/dispatch-build/debug/фум-привязки
obj="$root/out/Intermediates.noindex"
sdk="$obj/Modules.build/Debug"
modules=("$out"/Modules/Parts/Bind*)
for module in "${modules[@]}"; do
  name=${module##*/}
  [[ -s "$sdk/$name-t.build/Objects-normal/arm64/$name-OutputFileMap.json" ]] || exit 2
done
echo "Карт модулей SDK проверено ${#modules[@]}"
snapshot() {
  find "$out" -type f -name '*.swift' -print0 | xargs -0 stat -f '%i %Fm %z %N'
  # Все карты этой конфигурации, включая код потребителей.
  jq -erj 'to_entries[] | select(.key!="") | (.value.object, .value["swift-dependencies"]) |
    if type=="string" and startswith("/") and (contains("\n")|not)
    then ., "\u0000" else error("Неверная карта") end' \
    "$obj"/*.build/Debug/*.build/Objects-normal/arm64/*-OutputFileMap.json |
    xargs -0 stat -f '%i %Fm %z %N'
}
plan=$("$gen" --план-пакетов-sdk Приложения/FUMA "$out" --все)
[[ $plan == *'к изменению без записи 0' ]] || { echo 'Нужен исходный выпуск без отличий' >&2; exit 2; }
build() {
  /usr/bin/time -p bash Приложения/FUMA/macOS/script/собрать.sh "$root" debug все "$@"
}
# В каждой фазе сначала сохраняем отпечатки в памяти процесса.
# Отказ оставляет конкретное состояние. Автоматического отката нет.
before=$(snapshot)
for phase in правка возврат; do
  echo "$phase"
  args=(--все)
  if [[ $phase == правка ]]; then args+=(Accounts=24); fi
  /usr/bin/time -p "$gen" --выпустить-пакеты-sdk Приложения/FUMA "$out" "${args[@]}"
  build "$@"
  after=$(snapshot)
  printf '%s\n---\n%s\n' "$before" "$after" | compare
  before=$after
done
final=$("$gen" --план-пакетов-sdk Приложения/FUMA "$out" --все)
[[ $final == "$plan" ]]
echo 'Исходный выпуск восстановлен и проверен.'
