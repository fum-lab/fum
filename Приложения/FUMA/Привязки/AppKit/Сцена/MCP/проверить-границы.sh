#!/bin/bash
set -euo pipefail
server=${1:?Укажите абсолютный путь к fum-mcp}
[[ $server = /* && -x $server && $(sw_vers -productVersion) = 27.3 ]] || exit 2
cd "$(dirname "$0")"
launcher=../../../../macOS/script/fum_mcp.sh
[[ $(FUM_MCP_APP_HELPER=/bin/echo bash "$launcher" --сцена '["a b"]') = '--сцена ["a b"]' ]] || {
  echo 'Запуск потерял флаг сцены' >&2
  exit 1
}
# Обычный режим проверяем без доступа к рабочим данным приложения.
export FUM_RUNTIME_ROOT=/var/empty/fum-test-runtime FUM_MEMORY_ROOT=/var/empty/fum-test-memory
run() { /usr/bin/perl -e 'alarm 40; exec @ARGV or die $!' "$server" "$@"; }
tools='{"jsonrpc":"2.0","method":"tools/list","id":"tools"}'
ping='{"jsonrpc":"2.0","method":"ping","id":"ping"}'
call() {
  jq -cn --arg id "$1" --arg op "$2" --argjson args "$3" \
    '{jsonrpc:"2.0",id:$id,method:"tools/call",params:{name:"fuma_call",arguments:{operation:$op,arguments:$args}}}'
}
{
  echo "$tools"
  call denied 'FUMA.Scene.window(CGRect)' '{}'
  echo "$ping"
} | run | jq -es '
  (.[0].result.tools | map(.name) | index("fuma_call")) != null and
  (.[0].result.tools[] | select(.name=="fuma_call") | .inputSchema.properties.operation.enum |
   index("FUMA.Scene.window(CGRect)")) == null and
  .[1].result.isError and .[2].result=={}'
# Режим каталога не должен предлагать клиенту чтение ресурсов приложения.
echo '{"jsonrpc":"2.0","method":"initialize","id":"init","params":{}}' |
  run --каталог '[]' | jq -e '.result.capabilities | has("tools") and (has("resources")|not)'
# Допуск определяет тот, кто запускает процесс. Клиент может менять порядок,
# аргументы и число вызовов, но не расширять допуск запросом.
colors=$(jq -cs 'map(."операция")|unique' цвет.jsonl)
scene=$(jq -cs 'map(."операция")|unique' вызовы.jsonl)
for bad in 'null' '["*"]' '["AppKit.Ничего.*"]' '["нет-такой-операции"]' '["AppKit.NSApplication.run(NSApplication)"]'; do
  rc=0
  run --каталог "$bad" </dev/null || rc=$?
  [[ $rc = 2 ]] || { echo "Принят неверный допуск $bad, код $rc" >&2; exit 1; }
done
{
  echo "$tools"
  call page каталог-функций '{"префикс":"AppKit.NSColor.","эффекты":"да"}'
  call next каталог-функций '{"префикс":"AppKit.NSColor.","начало":"32"}'
  call info каталог-функций '{"префикс":"AppKit.NSColor.alphaComponent"}'
  call denied 'AppKit.NSColor.redComponent(NSColor)' '{"1":"@color"}'
  call expand каталог-функций '{"разрешить":"*"}'
  jq -c -f запрос.jq цвет.jsonl
  call release освободить-значение '{"имя":"color"}'
  call gone 'AppKit.NSColor.alphaComponent(NSColor)' '{"1":"@color"}'
  echo "$ping"
} | run --каталог "$colors" | jq -es '
  def text: .result.content[0].text;
  def page: text|fromjson;
  length==13 and (.[0].result.tools|map(.name))==["fuma_call"] and
  (.[0].result.tools[0].inputSchema.properties.operation|has("enum")|not) and
  (.[1]|page|."далее")==32 and (.[1]|page|."функции"|length)==32 and
  (.[1]|page|."функции"|any(."разрешена"==false and has("эффекты"))) and
  (.[1]|page|."функции"[0]."операция")!=(.[2]|page|."функции"[0]."операция") and
  (.[3]|page|."функции"[0]|."разрешена" and ."ссылки"==[1]) and
  (.[4]|text)=="операция-недоступна" and .[5].result.isError and
  (.[6:10]|map(.id))==["create","change","second","color"] and
  (.[6:10]|map(text|fromjson))==["@color","@second",0.625,1] and
  (.[6:11]|all(.result.isError==false)) and (.[11]|text)=="неизвестная-ссылка" and .[12].result=={}'
# Доверенный запуск может открыть тип целиком. Запросы выбираются после запуска.
{
  jq -c 'select(.id=="create")' цвет.jsonl | jq -c -f запрос.jq
  call new 'AppKit.NSColor.redComponent(NSColor)' '{"1":"@color"}'
  call outside 'AppKit.NSTextView.backgroundColor(NSTextView)' '{}'
} | run --каталог '["AppKit.NSColor.*"]' | jq -es '
  length==3 and .[0].result.isError==false and
  (.[1].result.content[0].text|fromjson)==0.25 and
  .[2].result.content[0].text=="операция-недоступна"'
call foreign 'AppKit.NSColor.alphaComponent(NSColor)' '{"1":"@second"}' |
  run --каталог "$colors" | jq -e '.result.isError and .result.content[0].text=="неизвестная-ссылка"'
{
  call info каталог-функций '{"префикс":"AppKit.NSColor.alphaComponent"}'
  call denied 'AppKit.NSColor.alphaComponent(NSColor)' '{"1":"@second"}'
} | run --каталог '[]' | jq -es '
  (.[0].result.content[0].text|fromjson|."функции"[0]."разрешена")==false and
  .[1].result.content[0].text=="операция-недоступна"'
{
  echo "$tools"
  call list каталог-функций '{"префикс":"FUMA.Scene.window("}'
  call denied 'AppKit.NSApplication.run(NSApplication)' '{}'
  call missing 'AppKit.NSWindow.windowNumber(NSWindow)' '{"1":"@window"}'
  call bad 'FUMA.Scene.window(CGRect)' '{"1":"[[0,0],[-1,120]]","сохранить":"bad"}'
  echo '{"jsonrpc":"2.0","id":"resources","method":"resources/list"}'
  echo '{"jsonrpc":"2.0","id":"other","method":"tools/call","params":{"name":"status","arguments":{}}}'
  echo '{'
  echo "$ping"
} | run --сцена "$scene" | jq -es '
  def text: .result.content[0].text;
  length==9 and (.[0].result.tools|map(.name)|sort)==["fuma_action","fuma_call","fuma_scene"] and
  (.[1]|text|fromjson|."функции"[0]."разрешена")==true and
  (.[2]|text)=="операция-недоступна" and (.[3]|text)=="неизвестная-ссылка" and
  .[4].result.isError and (.[4]|text)=="FUMA.Scene/1" and .[5].result.resources==[] and
  .[6].result.isError and .[7].error.code == -32700 and .[8].result=={}'
echo 'Три режима завершились по EOF.'
