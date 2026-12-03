# Сохраняем порядок для сравнения общей контрольной суммы. В памяти нужны
# только новые ключи. Отсутствие, повтор и несоответствие размера дают отказ.
($growth."добавлены" | map({key:.,value:false}) | from_entries) as $added |
if ($added|length) != ($growth."добавлены"|length) then error("повтор в списке новых ключей") else . end |
foreach ((inputs | {row:.}), {end:true}) as $item
  ({seen:$added,n:0};
   del(.keep) |
   if $item.end then
     if .n != $growth."записи" or any(.seen[]; . != true)
     then error("не совпало число прежних записей или отсутствует новый ключ") else . end
   else
     $item.row."операция" as $key |
     if ($key|type) != "string" or $key == "" then error("отсутствует ключ")
     elif .seen[$key] == true then error("повтор нового ключа " + $key)
     elif .seen[$key] == false then .seen[$key] = true
     else .n += 1 | .keep = $item.row end
   end;
   select(has("keep")) | .keep)
