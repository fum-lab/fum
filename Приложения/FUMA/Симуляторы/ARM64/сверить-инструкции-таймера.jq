# Читает дизассемблированный объект гостя через jq -Rs.
def registerAccesses:
    [split("\n")[] | scan("^[ \\t]*[0-9a-f]+:[ \\t]+(?:mrs[ \\t]+[wx](?:[0-9]+|zr),[ \\t]*([A-Za-z0-9_]+)|msr[ \\t]+([A-Za-z0-9_]+),[ \\t]*[wx](?:[0-9]+|zr))(?=[ \\t]*$)")
     | if .[0] then ["MRS_RS_systemmove", (.[0] | ascii_upcase)]
       else ["MSR_SR_systemmove", (.[1] | ascii_upcase)] end];
registerAccesses as $observed
| [$evidence[0]."проверки"[]
   | select(."сценарий" == "--журнал-таймера --захват-только-vz")
   | [."путь"[-1], (."имяКодировки" // ."регистр")]] as $expected
| if ($expected | length) == 0 then error("Нет свидетельств для таймера Apple VM") else . end
| [$expected[] | . as $access | select(any($observed[]; . == $access) | not)] as $missing
| if ($missing | length) == 0 then true
  else error("В образе гостя нет ожидаемых доступов: \($missing | tojson)")
  end
