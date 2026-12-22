#!/bin/bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd -P)
node "$here/выпустить-граф-json-a64.mjs" \
    "$here/../../../../fuma/packages/текстовый-буфер/перелистнуть.fuma" "$here/перелистнуть.json" --навигация-листа
echo '#include "жест-листа.c.inc"'
