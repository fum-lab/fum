# Проекция выражений. Параметр обозначает подстановку дерева без вычисления.
def boundary: type=="array" and (.[0]=="путь" or .[0]=="переменная");
def ports: if boundary then . elif type=="array" then .[]|ports else empty end;
def pattern($args):
  if boundary then . as $v | ["?",($args|map(.==$v)|index(true))]
  elif type=="array" then map(pattern($args)) else . end;
def fill($args):
  if type!="array" then .
  elif .[0]=="?" then $args[.[1]]
  else map(fill($args)) end;
def unfold:
  if type=="object" and has("формы") and has("исходник") then
    .["формы"] as $defs | .["исходник"] |
    walk(if type=="array" and .[0]=="@" then
      . as $call | $defs[.[1]] | fill($call[2:])
    else . end)
  else . end;
def size: tojson|utf8bytelength;
def fold:
  . as $src |
  if any(..|arrays; .[0]=="@" or .[0]=="?") then error("Заняты маркеры свёртки") else . end |
  (if type=="array" then 1 else 0 end) as $offset |
  [paths(arrays) as $p |
   $p[$offset:] as $q |
   select($q[0:4]==["шаги",0,"аргументы","граф"] and
      ($q[4]=="результат" or ($q[4]=="переменные" and $q[6]=="значение"))) |
   getpath($p) | select(boundary|not) |
   (reduce ports as $arg ([]; if any(.[]; .==$arg) then . else .+[$arg] end)) as $args |
   {p:$p,args:$args,body:pattern($args),len:size}] |
  group_by(.body|tojson) | map(select(length>1)) | sort_by(-.[0].len) |
  reduce .[] as $group ({"формы":[],"исходник":$src};
    . as $prev | (.["формы"]|length) as $id |
    # Считаем только неперекрытые вхождения и стоимость разделителя форм.
    (($group[0].body|size) + (if $id==0 then 0 else 1 end)) as $cost |
    reduce $group[] as $hit ({doc:.,gain:0,count:0};
      if (.doc["исходник"]|try getpath($hit.p) catch null)==($src|getpath($hit.p))
      then (["@",$id]+$hit.args) as $call |
        .doc["исходник"] |= setpath($hit.p;$call) |
        .gain += ($hit.len-($call|size)) | .count += 1
      else . end) |
    if .count>1 and .gain>$cost then .doc | .["формы"] += [$group[0].body] else $prev end) |
  if size >= ($src|size) then $src
  elif (unfold|tojson)!=($src|tojson) then error("Потеря структуры") else . end;
