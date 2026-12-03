#!/bin/bash
set -euo pipefail
fum=${1:?Укажите абсолютный путь к готовому fum}
[[ "$fum" = /* && -x "$fum" && "$(sw_vers -productVersion)" = 27.3 ]] || exit 2
cd "$(dirname "$0")"
# Геометрия в пунктах AppKit. Другие окна и содержимое экрана не читаются.
frame=$("$fum" --поток-нативных-вызовов <<'END' | jq -ecs '
  if length==3 and all(.[]; has("результат")) then last."результат"|fromjson
  else error("Нет видимого экрана") end'
{"id":"app","операция":"AppKit.NSApplication.shared()","аргументы":{"сохранить":"app"}}
{"id":"screen","операция":"AppKit.NSScreen.main()","аргументы":{"сохранить":"screen"}}
{"id":"frame","операция":"AppKit.NSScreen.visibleFrame(NSScreen)","аргументы":{"1":"@!screen"}}
END
)
# Окна, ссылки и цикл событий живут вместе во втором процессе.
jq -c -f сцена.jq <<<"$frame" | "$fum" --поток-нативных-вызовов |
  jq --unbuffered -c '
    if has("ошибка") then error(tostring)
    elif (.id | startswith("show")) then .
    else empty end'
