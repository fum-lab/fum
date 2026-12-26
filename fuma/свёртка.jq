include "запись";
include "правила-типов";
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
# Повторное использование уже вычисленных значений в корректном графе.
# Подстановка идёт только вперёд. Под локальной привязкой исключаем
# совпадение как с именем результата, так и с любым его операндом.
def reuse_bindings:
  def rewrite($known):
    if type!="array" then .
    elif $known[tojson]!=null then $known[tojson].ref
    elif ((.[0]|IN("отобразить","преобразовать-дерево")) and length==4) or ((.[0]|IN("свернуть-массив","свернуть-массивы-дерева")) and length==6) then
      (if length==4 then 2 else 3 end) as $first |
      .[$first:-1] as $locals |
      .[1:$first] |= map(rewrite($known)) |
      .[-1] |= rewrite($known|with_entries(select(all(.value.names[]; fuma_free_name([.,$locals])))))
    elif (.[0] as $op|["массив","если","длина","равно","меньше","путь","побитовое-и",
          "вычесть","сложить","умножить","разделить-неотрицательные-вниз","сумма"]|index($op))!=null
    then [.[0]]+ (.[1:]|map(rewrite($known)))
    else . end;
  def reuse_graph:
    ."переменные" as $vars |
    if ."схема"!="fuma.граф-JSON.2" or ($vars|type)!="array" or
       ($vars|map(."имя")|unique|length)!=($vars|length) then .
    else
      (reduce $vars[] as $v ({known:{},vars:[]};
        .known as $k | $v."значение" as $expr |
        .vars += [($v|."значение" |= rewrite($k))] |
        ["переменная",$v."имя"] as $ref |
        if ($expr|type)=="array" and ($ref|size)<($expr|size) and
           all($expr|..|arrays; .[0] as $op |
             ["переменная","путь","разделить-неотрицательные-вниз","вычесть","сложить","умножить","длина","меньше","равно"]|index($op)!=null)
        then .known[($expr|tojson)]={ref:$ref,names:([$v."имя"]+[$expr|..|arrays|select(.[0]=="переменная")|.[1]])}
        else . end)) as $r |
      ."переменные"=$r.vars | ."результат" |= rewrite($r.known)
    end;
  if ."шаги"[0]."оператор"=="вычислить-JSON" then ."шаги"[0]."аргументы"."граф" |= reuse_graph else . end;

# Извлекаем только по цепочке первых безусловных операндов.
# Новая привязка непосредственно предшествует исходному вычислению.
def extract_bindings:
  def first_args:
    select(type=="array") |
    select(.[0] as $op|["если","массив","равно","меньше","вычесть","умножить",
      "сложить","длина","путь","сумма","разделить-неотрицательные-вниз","отобразить"]|index($op)!=null) |
    .[1] | select(type=="array") | (.,first_args);
  def improve:
    . as $src | ["шаги",0,"аргументы","граф"] as $path |
    getpath($path) as $g | $g."переменные" as $vars |
    if $g."схема"!="fuma.граф-JSON.2" or ($vars|type)!="array" then .
    else
      [$vars[]."значение",$g."результат"] as $roots |
      [$roots|..|arrays|tojson] | group_by(.) | map(select(length>=2)|{key:.[0],value:length}) | from_entries as $counts |
      [$g|..|strings] as $names |
      (first(range(0;($names|length)+1)|"у"+tostring|. as $n|select($names|index($n)==null))) as $name |
      (["переменная",$name]|size) as $cost |
      [range($roots|length) as $i | $roots[$i]|first_args |
       select(.[0]!="переменная" and size>$cost) |
       ($counts[tojson]//0) as $n |select($n>=2 and ($n-1)*size>$n*$cost) |
       . as $expr | $src |
       setpath($path+["переменные"]; $vars[:$i]+[{"имя":$name,"значение":$expr}]+$vars[$i:]) |
       reuse_bindings | select(size<($src|size))] | min_by(size) // $src
    end;
  def settle: . as $old|improve|if .==$old then . else settle end;
  if ."шаги"[0]."оператор"=="вычислить-JSON" then reuse_bindings|settle else . end;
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
