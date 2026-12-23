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
  [paths(arrays) as $p |
   select($p[0:4]==["шаги",0,"аргументы","граф"] and
      ($p[4]=="результат" or ($p[4]=="переменные" and $p[6]=="значение"))) |
   getpath($p) | select(boundary|not) |
   (reduce ports as $arg ([]; if any(.[]; .==$arg) then . else .+[$arg] end)) as $args |
   {p:$p,args:$args,body:pattern($args),len:size}] |
  group_by(.body) | map(select(length>1)) | sort_by(-.[0].len) |
  reduce .[] as $group ({"формы":[],"исходник":$src};
    . as $prev | (.["формы"]|length) as $id |
    .["формы"] += [$group[0].body] |
    reduce $group[] as $hit (.;
      if (.["исходник"]|try getpath($hit.p) catch null)==($src|getpath($hit.p))
      then .["исходник"] |= setpath($hit.p; ["@",$id]+$hit.args) else . end) |
    if size < ($prev|size) and ([..|arrays|select(.[0]=="@" and .[1]==$id)]|length)>1 then . else $prev end) |
  if size >= ($src|size) then $src
  elif (unfold|tojson)!=($src|tojson) then error("Потеря структуры") else . end;
