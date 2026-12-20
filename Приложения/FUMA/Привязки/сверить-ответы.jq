# Печатаем совпавший префикс для прежней побайтной проверки через cmp.
# После расхождения дочитываем поток до конца и сообщаем только первое место.
def position($i):
  $requests[$i] as $q |
  "\($backend) \($i + 1) \($q.id) \($q."операция")";

def field($a; $b):
  if ($a | type) != "object" or ($b | type) != "object" then "форма ответа"
  else
    [((($a | keys) + ($b | keys)) | unique)[] as $k |
     select(($a | has($k)) != ($b | has($k)) or $a[$k] != $b[$k]) |
     if ($b | has($k)) then $k else "лишнее поле" end][0]
  end;

if ($requests | length) == 0 or ($requests | length) != ($expected | length)
then error("пустой набор или разные длины входов и ожиданий") else . end |
foreach ((inputs | {row:.}), {end:true}) as $item
  ({i:0};
   del(.ok) |
   .i as $i |
   if .failure then .
   elif $item.end then
     if $i < ($expected | length) then .failure = (position($i) + " нет ответа") else . end
   elif $i >= ($expected | length) then .failure = "\($backend) \($i + 1) лишний ответ"
   else
     ($item.row | if type == "object" then del(."процесс") else . end) as $a |
     $expected[$i] as $b |
     if ($requests[$i].id == null or $requests[$i].id != $b.id) then
       .failure = (position($i) + " id ожидания")
     elif $a != $b then .failure = (position($i) + " " + field($a; $b))
     else .ok = $a | .i += 1 end
   end;
   if $item.end and .failure then error(.failure)
   elif has("ok") then .ok else empty end)
