#!/bin/bash
set -euo pipefail
server=${1:?Абсолютный путь к fum-mcp}
history=${2:?Абсолютный каталог истории}
event=${3:?UUID события}
[[ $# == 3 && $server = /* && $history = /* ]] || exit 2
dir=$(cd "$(dirname "$0")" && pwd -P)
snapshot=$("$server" --снимок-кадра-сцены "$history" "$event")
keys=$(jq -ce 'select(."схема"=="fum.снимок-кадра-сцены.1") | ."поток" | map(."операция") | unique' <<<"$snapshot")
{
  printf '%s\n' '{"jsonrpc":"2.0","id":"init","method":"initialize","params":{"protocolVersion":"2025-06-18","capabilities":{},"clientInfo":{"name":"FUMA","version":"1"}}}'
  printf '%s\n' '{"jsonrpc":"2.0","method":"notifications/initialized"}'
  jq -c '."поток"[]' <<<"$snapshot" | jq -c -f "$dir/запрос.jq"
  cat
} | "$server" --сцена "$keys"
