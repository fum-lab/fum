# Читает дизассемблированный объект гостя через jq -Rs.
def registerAccesses:
    [split("\n")[] | scan("^[ \\t]*[0-9a-f]+:[ \\t]+([0-9a-f]{8})[ \t]+(?:mrs[ \\t]+[wx](?:[0-9]+|zr),[ \\t]*([A-Za-z0-9_]+)|msr[ \\t]+([A-Za-z0-9_]+),[ \\t]*[wx](?:[0-9]+|zr)|msr[ \t]+([A-Za-z0-9_]+),[ \t]*#(0x[0-9a-f]+))(?=[ \\t]*$)")
     | {"слово": .[0], "доступ":
          (if .[1] then ["MRS_RS_systemmove", (.[1] | ascii_upcase)]
           elif .[2] then ["MSR_SR_systemmove", (.[2] | ascii_upcase)]
           else ["MSR_SI_pstate", (.[3] | ascii_upcase), .[4]] end)}];
registerAccesses as $observed
| [$evidence[0]."проверки"[]
   | select(."сценарий" == $scenario and has("регистр") and (."вариант" // "захват") == $variant)
   | {"доступ": ([."путь"[-1], ((."имяКодировки" // ."регистр") | ascii_upcase)] + [."операнд" | strings]),
      "слово": ."слово"}] as $expected
| if ($expected | length) == 0 then error("Нет свидетельств системных доступов для сценария") else . end
| [$expected[] | . as $access | select(any($observed[]; ."доступ" == $access."доступ" and
    ($access."слово" == null or ."слово" == $access."слово")) | not)] as $missing
| if ($missing | length) == 0 then true
  else error("В образе гостя нет ожидаемых доступов: \($missing | tojson)")
  end
