include "запись";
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
def inside_call($path):
  . as $tree | any(range(1; $path|length); . as $n |
    $tree | getpath($path[:$n]) | type=="array" and .[0]=="@");
def fold_by(bytes):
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
    (($group[0].body|bytes) + (if $id==0 then 0 else 1 end)) as $cost |
    reduce $group[] as $hit ({doc:.,gain:0,count:0};
      # Аргумент вызова иногда совпадает с прежним узлом по тому же индексу.
      # Не сворачиваем его повторно внутри уже заменённого предка.
      if (.doc["исходник"] |
          (try getpath($hit.p) catch null)==($src|getpath($hit.p)) and
          (inside_call($hit.p)|not))
      then (["@",$id]+$hit.args) as $call |
        (($src|getpath($hit.p)|bytes)-($call|bytes)) as $saving |
        if $saving>0 then
          .doc["исходник"] |= setpath($hit.p;$call) |
          .gain += $saving | .count += 1
        else . end
      else . end) |
    if .count>1 and .gain>$cost then .doc | .["формы"] += [$group[0].body] else $prev end) |
  if (.["формы"]|length)==0 or bytes >= ($src|bytes) then $src
  elif (unfold|tojson)!=($src|tojson) then error("Потеря структуры") else . end;

def fold: fold_by(size);
def fold_compact: fold_by(fuma_text|utf8bytelength);

# Адреса относятся только к текущей редакции. Проверяем подстановку по месту.
def sites_for(project):
  . as $src | project |
  if type!="object" or (has("формы")|not) then [] else
    .["формы"] as $defs | .["исходник"] |
    [paths(type=="array" and .[0]=="@") as $p |
      getpath($p) as $call |
      ($defs[$call[1]] | fill($call[2:]) | tojson) as $expr |
      if $expr!=($src|getpath($p)|tojson) then error("Смещение адреса свёртки")
      else {id:$call[1],"путь":$p,"входы":$call[2:]} end] |
    group_by(.id) | map({
      "тело":$defs[.[0].id],
      "места":map(del(.id))
    })
  end;

def fold_sites: sites_for(fold);

# Вход — текст всей редакции. При незавершённом вводе убираем старые места.
def fold_snapshot:
  . as $text | (try {doc:fromjson} catch (try {doc:($text|fuma_read)} catch {})) |
  if has("doc") then
    try ((.doc|sites_for(fold_compact)) as $sites | {"разобрано":true,"формы":$sites})
    catch {"разобрано":true,"формы":[],"ошибка":.}
  else {"разобрано":false,"формы":[]} end;
