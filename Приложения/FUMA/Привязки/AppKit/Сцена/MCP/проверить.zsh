#!/bin/zsh
# Одно соединение, строго один запрос до ответа. Сравнение запускается
# одинаково для MCP, исходного потока и переведённой программы.
set -eu
set -o pipefail
mode=${1:?mcp, fum или swift}
exe=${2:?Абсолютный путь к исполнителю}
[[ "$exe" = /* && -x "$exe" && "$(sw_vers -productVersion)" = 27.3 ]] || exit 2
cd "${0:A:h}"
[[ $# -le 3 ]] || exit 2
case ${3:-показ} in
  поток-сцены) hidden=true; program=$(cat); [[ -n "$program" ]] || exit 2 ;;
  показ) hidden=false; program=$(cat вызовы.jsonl) ;;
  без-показа) hidden=true; program=$(jq -cs -f без-показа.jq вызовы.jsonl) ;;
  *) exit 2 ;;
esac
case "$mode" in
  mcp) args=(--сцена "$(jq -cs 'map(."операция")|unique' <<<"$program")") ;;
  fum) args=(--поток-нативных-вызовов) ;;
  swift) args=() ;;
  *) exit 2 ;;
esac
# Общий предел действует и после закрытия ввода, пока ждём завершения.
coproc exec /usr/bin/perl -e 'alarm 90; exec @ARGV or die $!' "$exe" "${args[@]}"
pid=$!
trap 'kill "$pid" 2>/dev/null || true; wait "$pid" 2>/dev/null || true' EXIT
# Дублируем оба конца, затем освобождаем неявные дескрипторы zsh,
# чтобы закрытие 3 действительно доставило EOF серверу.
exec 3>&p 4<&p
coproc /usr/bin/true
exchange() {
  print -r -- "$1" >&3
  IFS= read -r -t 30 -u4 reply || { print -u2 "Нет ответа на $1"; return 1; }
}
if [[ $mode == mcp ]]; then
  exchange '{"jsonrpc":"2.0","id":"init","method":"initialize","params":{"protocolVersion":"2025-06-18","capabilities":{},"clientInfo":{"name":"FUMA","version":"1"}}}'
  jq -e '.id=="init" and .result.serverInfo.name=="fum-mcp"' <<<"$reply" >/dev/null
  print -r -- '{"jsonrpc":"2.0","method":"notifications/initialized"}' >&3
  exchange '{"jsonrpc":"2.0","id":"tools","method":"tools/list"}'
  jq -e '.id=="tools" and (.result.tools|map(.name)|sort)==["fuma_action","fuma_call","fuma_scene"] and
    (.result.tools[0].inputSchema.properties.operation|has("enum")|not)' <<<"$reply" >/dev/null
  exchange '{"jsonrpc":"2.0","id":"catalog","method":"tools/call","params":{"name":"fuma_call","arguments":{"operation":"каталог-функций","arguments":{"префикс":"FUMA.Scene.window("}}}}'
  jq -e '.id=="catalog" and (.result.content[0].text|fromjson|."функции"[0]."разрешена")' <<<"$reply" >/dev/null
fi
rows=()
while IFS= read -r line; do
  id=$(jq -er .id <<<"$line")
  if [[ $mode == mcp ]]; then
    exchange "$(jq -c -f запрос.jq <<<"$line")"
    row=$(jq -ce --arg id "$id" '
      if .id==$id and .result.isError==false then {id,value:.result.content[0].text}
      else error(tostring) end' <<<"$reply")
  else
    exchange "$line"
    row=$(jq -ce --arg id "$id" --argjson pid "$pid" '
      if .id==$id and ."процесс"==$pid and has("результат") then {id,value:."результат"}
      else error(tostring) end' <<<"$reply")
  fi
  rows+=("$row")
done <<<"$program"
exec 3>&-
if IFS= read -r -u4 extra; then print -u2 "Лишний ответ $extra"; exit 1; fi
exec 4<&-
wait "$pid"
trap - EXIT
if [[ ${3:-показ} == поток-сцены ]]; then
  printf '%s\n' "${rows[@]}" | jq -esS --argjson ids "$(jq -cs 'map(.id)' <<<"$program")" '
    if map(.id)==$ids and ($ids|unique|length)==length then INDEX(.id) | map_values(.value|fromjson)
    else error("Нарушены порядок или уникальность ответов") end'
  exit 0
fi
printf '%s\n' "${rows[@]}" | jq -esS --argjson commands "$(jq -s . <<<"$program")" --argjson hidden "$hidden" -f сверить.jq
