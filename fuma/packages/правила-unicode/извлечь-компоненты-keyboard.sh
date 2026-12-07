#!/bin/bash
set -euo pipefail

[[ $# == 1 && -f $1 ]]
[[ $(shasum -a 256 < "$1" | cut -d' ' -f1) == 4cd78f2dcdb2d243abd5a7211f6ff3d17b04acb597384c232f10d6c2c886c582 ]]
jq -Rn '
    [inputs | select(test("^ +\""))
     | capture("^ +(?<key>\"(?:[^\"\\\\]|\\\\.)*\"):\\s*\\[(?<body>[^\\]]*)\\]\\s*,\\s*(?://.*)?$")
     | [(.key|fromjson), [.body | scan("\\.([A-Za-z0-9_]+)") | .[0]]]] as $rows
    | if ($rows|length) != 3964 or ($rows|map(.[0])|unique|length) != 3964
      then error("Неполный словарь Keyboard") else
      "{\n  \"версия\": \"7495174d91571f98e75db4e615da8a3799868f2e\",\n  \"строки\": [\n" +
      ($rows | map("    " + tojson) | join(",\n")) + "\n  ]\n}"
      end
' "$1" | jq -r .
