include "запись";
# Только чистые операции правил типов. Имена из графа не входят в текст jq.
# Поток допустим, если для внутреннего узла возможны только отказ
# и конъюнкция всех детей. Разрешаем переименование локальных связок.
def streamable:
  ."шаги"[0]."аргументы"."граф" as $g |
  def binding($expr):
    [$g."переменные"[] | select(."значение"==$expr) | ."имя"] |
    if length==1 then ["переменная",.[0]] else error("Нет единственной привязки") end;
  def input_at($i): binding(["путь",["переменная","вход"],$i]);
  try (
    $g."результат" as $r |
    input_at(2) as $children | binding(["истина"]) as $yes |
    $r[3][2][2][2] as $local |
    ($g."переменные"|length)==4 and ($local|type)=="string" and
    $r==["если",input_at(0),$yes,
      ["если",["равно",input_at(1),"массив"],
       ["равно",$children,["отобразить",$children,$local,$yes]],["ложь"]]]
  ) catch false;
# Для всех запрошенных имён достаточно одного подсчёта по исходному массиву.
# Подстановка допустима только при независимом источнике и разных связках.
def frequency_map($env):
  try (
    .[2] as $outer | .[3][1][2] as $inner | .[3][1][1] as $source |
    ($inner|type)=="string" and $inner!=$outer and ($env|has($inner)|not) and
    ($source|type)=="array" and $source[0]=="переменная" and ($env|has($source[1])) and
    .[3]==["сумма",["отобразить",$source,$inner,
      ["если",["равно",["переменная",$inner],["переменная",$outer]],1,0]]]
  ) catch false;
def lower($env):
  if type=="string" then tojson
  elif type=="array" and .[0]=="вызвать" and length==5 then
    # В текст попадает только проверенное имя реестра. Адрес и тело сверяет FUMA при выпуске.
    .[2] as $id | ($registry[0] | map(.graph) | index($id)) as $i |
    if $i==null then error("Вызов вне реестра типизации")
    else ($registry[0][$i].name | select(test("^fuma_[a-z0-9_]+\\z")) // error("Недопустимое имя правила"))
      + "(" + (.[4]|lower($env)) + ")" end
  elif type=="object" then
    "{"+(to_entries | map((.key|tojson)+": ("+(.value|lower($env))+")") | join(", "))+"}"
  elif .==["null"] then "null"
  elif type=="number" then floor|tojson
  elif type=="array" and .[0]=="индекс-равных" and length==2 then
    "(\(.[1]|lower($env)) | if type==\"array\" then to_entries | group_by(.value) | map((map(.key)|min) as $first | .[] | .value=$first) | sort_by(.key) | map(.value) else error(\"Нужен массив\") end)"
  elif type=="array" and .[0]=="соединить-массивы" and length<=65 then
    "(["+(.[1:]|map(lower($env))|join(", "))+"] | if all(.[]; type==\"array\") then add // [] else error(\"Нужны массивы\") end)"
  elif type=="array" and .[0]=="преобразовать-дерево" and length==4 and
       (.[2]|type=="string" and length>0) and (.[2] as $name | $env|has($name)|not) then
    ("$node"+($env|length|tostring)) as $var |
    .[2] as $name | (.[3]|lower($env+{($name):$var})) as $body |
    "(\(.[1]|lower($env)) | walk(. as \($var) | \($body)))"
  elif type=="array" and .[0]=="отобразить" and length==4 and (.[2]|type)=="string" and
       (.[2] as $name | $env|has($name)|not) then
    if frequency_map($env) then
      "([\(.[1]|lower($env)),\(.[3][1][1]|lower($env))] | if all(.[]; type==\"array\" and all(.[];type==\"string\")) then (reduce .[1][] as $key ({}; .[$key]+=1)) as $counts | .[0] | map($counts[.] // 0) else error(\"Нужны массивы имён\") end)"
    else
      ("$item"+($env|length|tostring)) as $var |
      .[2] as $name | (.[3]|lower($env+{($name):$var})) as $body |
      "(\(.[1]|lower($env)) | checked_array | map(. as \($var) | \($body)))"
    end
  elif type=="array" and (.[0]|IN("свернуть-массив","свернуть-массивы-дерева")) and length==6 and .[3]!=.[4] and
       all(.[3:5][]; type=="string" and (. as $key | $env|has($key)|not)) then
    ($env|length|tostring) as $id | ("$item"+$id) as $item | ("$state"+$id) as $state |
    .[3] as $x | .[4] as $s |
    (.[5]|lower($env+{($x):$item,($s):$state})) as $body |
    if .[0]=="свернуть-массивы-дерева" then
      "(def visit: if type==\"array\" then ., (.[]|visit) elif type==\"object\" then . as $obj | keys[] as $key | $obj[$key]|visit else empty end; reduce (\(.[1]|lower($env)) | visit) as \($item) (\(.[2]|lower($env)); . as \($state) | \($body)))"
    else
    "([\(.[1]|lower($env)),\(.[2]|lower($env))] | if (.[0]|type)==\"array\" then reduce .[0][] as \($item) (.[1]; . as \($state) | \($body)) else error(\"Свёртка требует массив\") end)" end
  elif type=="array" and .[0]=="префиксные-суммы" and length==2 then
    "(\(.[1]|lower($env)) | checked_array | checked_prefixes)"
  elif type!="array" then error("Неподдерживаемый литерал")
  elif .==["истина"] then "true"
  elif .==["ложь"] then "false"
  elif .[0]=="побитовое-и" and length==3 then
    "([\(.[1]|lower($env)),\(.[2]|lower($env))] | if all(.[]; exact_safe_integer and .>=0 and .<=65535) then . as $ab | reduce range(16) as $bit (0; pow(2;$bit) as $p | . + $p*(($ab[0]/$p|floor)%2)*(($ab[1]/$p|floor)%2)) else error(\"Нужны две беззнаковые 16-битные маски\") end)"
  elif .[0]=="умножить" and length==3 then
    "([\(.[1]|lower($env)),\(.[2]|lower($env))] | if all(.[]; exact_safe_integer) and ((.[0]*.[1])|fabs<=9007199254740991) then .[0]*.[1] else error(\"Нужно точное целое произведение\") end)"
  elif .[0]=="вычесть" and length==3 then
    "([\(.[1]|lower($env)),\(.[2]|lower($env))] | if all(.[]; exact_safe_integer) and ((.[0]-.[1])|fabs<=9007199254740991) then .[0]-.[1] else error(\"Нужна точная целая разность\") end)"
  elif .[0]=="сложить" and length==3 and .[2]==1 then
    "(\(.[1]|lower($env)) | if exact_safe_integer and fabs<9007199254740991 then .+1 else error(\"Нужен точный целый аргумент приращения\") end)"
  elif .[0]=="меньше" and length==3 then
    "([\(.[1]|lower($env)),\(.[2]|lower($env))] | if length==2 and all(.[]; exact_safe_integer) then .[0]<.[1] else error(\"Для сравнения нужны два точных целых числа\") end)"
  elif .[0]=="переменная" and length==2 then $env[.[1]] // error("Неизвестная переменная")
  elif .[0]=="длина" and length==2 then
    "(\(.[1]|lower($env)) | if (type|IN(\"array\",\"object\",\"string\")) then length else error(\"Нет длины у скаляра\") end)"
  elif .[0]=="путь" and length==3 and (.[2]|exact_safe_integer and .>=0) then
    "(\(.[1]|lower($env)) | checked_item(\(.[2])))"
  # FUMA BEGIN выпустить-операции-правил
  elif .[0]=="скаляры-строки" and length==2 then
    "(["+(.[1:]|map(lower($env))|join(", "))+"] | if (.[0]|type)==\"string\" then .[0]|explode else error(\"Нужна строка\") end)"
  elif .[0]=="соединить-строки" and length==3 then
    "(["+(.[1:]|map(lower($env))|join(", "))+"] | if (.[0]|type)==\"string\" and (.[1]|type)==\"array\" and all(.[1][];type==\"string\") then .[0] as $sep | .[1] | join($sep) else error(\"Нужны разделитель и строки\") end)"
  elif .[0]=="потребовать-диапазон" and length==4 then
    "(["+(.[1:]|map(lower($env))|join(", "))+"] | if all(.[]; exact_safe_integer) and .[1]<=.[0] and .[0]<=.[2] then .[0] else error(\"Целое вне объявленного диапазона\") end)"
  elif .[0]=="путь" and length>=3 then
    "(["+(.[1:]|map(lower($env))|join(", "))+"] | . as $args | reduce $args[1:][] as $i ($args[0]; if ($i|exact_safe_integer) then checked_array | checked_item($i) else error(\"Нужен целый индекс\") end))"
  elif .[0]=="код-вида" and length==2 then
    "(["+(.[1:]|map(lower($env))|join(", "))+"] | .[0] | type as $kind | [\"null\",\"boolean\",\"number\",\"string\",\"array\",\"object\"] | index($kind))"
  elif .[0]=="сложить" and length==3 then
    "(["+(.[1:]|map(lower($env))|join(", "))+"] | if all(.[]; exact_safe_integer) and ((.[0]+.[1])|fabs<=9007199254740991) then .[0]+.[1] else error(\"Нужна точная целая сумма\") end)"
  elif .[0]=="путь-при-совпадении" and length>=3 and length<=11 then
    "(["+(.[1:]|map(lower($env))|join(", "))+"] | . as $args | reduce $args[1:][] as $i ($args[0]; if type==\"object\" and ($i|type)==\"string\" then .[$i] elif type==\"array\" and ($i|exact_safe_integer) and $i>=0 and $i<length then .[$i] else null end))"
  elif .[0]=="это-целое" and length==2 then
    "(["+(.[1:]|map(lower($env))|join(", "))+"] | .[0] | exact_safe_integer)"
  # FUMA END выпустить-операции-правил
  elif .[0]=="путь-или-null" and length==3 and (.[2]|type)=="array" then
    "((\(.[1]|lower($env)) | checked_array) as $array | (\(.[2]|lower($env))) as $index | $array | if ($index | exact_safe_integer) then try checked_item($index) catch null else error(\"Нужен целый индекс\") end)"
  elif .[0]=="равно" and length==3 then
    # Сравнение массива с его постоянным отображением. Локальная переменная
    # не должна затенять внешнюю или участвовать в теле отображения.
    if (.[1]|type)=="array" and .[1][0]=="переменная" and
       (.[2]|type)=="array" and (.[2]|length)==4 and .[2][0]=="отобразить" and
       .[2][1]==.[1] and (.[2][2]|type)=="string" and
       (.[2][2] as $name | $env|has($name)|not) and
       (.[2][3]|type)=="array" and .[2][3][0]=="переменная" and .[2][3][1]!=.[2][2]
    then "(\(.[1]|lower($env)) | if type==\"array\" then all(.[]; .==\(.[2][3]|lower($env))) else error(\"Нужен массив\") end)"
    else
      "(\(.[1]|lower($env)) == \(.[2]|lower($env)))" end
  elif .[0]=="массив" then "["+(.[1:]|map(lower($env))|join(", "))+"]"
  elif .[0]=="если" and length==4 then
    "(if (\(.[1]|lower($env)) | checked_condition) then \(.[2]|lower($env)) else \(.[3]|lower($env)) end)"
  else error("Неподдерживаемая операция правила типов") end;
def scalar_catalog:
  ."шаги"[0]."аргументы"."граф"."переменные" as $vars |
  def source($i): [$vars[] | select(."значение"==["путь",["переменная","вход"],$i]) | ."имя"] |
    if length==1 then ["переменная",.[0]] else error("Неоднозначный аргумент маски") end;
  source(0) as $mask | source(1) as $kind |
  ."шаги"[0]."аргументы"."граф"."результат" as $r |
  if ($r|length)!=5 or $r[0]!="массив" then error("Нужны четыре позиции маски") else
    [range(4) as $i | $r[$i+1] as $slot | $slot[1][2] as $name |
      if ($name|type)=="string" and $name!="" and
         $slot==["если",["равно",$kind,$name],["истина"],["путь",$mask,$i]]
      then $name else error("Неверная позиция маски") end] |
    if .!=unique then error("Нарушен порядок скалярных типов или есть повтор")
    else "def fuma_scalar_names: "+tojson+";" end
  end;
def emit($name;$id;$inputType):
  if ."идентификатор"!=$id or ."версия"!=1 or (."определения"|type)!="array" or ."правила"!=[] or
     (."шаги"|length)!=1 or ."шаги"[0]."оператор"!="вычислить-JSON"
  then error("Нужен один граф правила") else . end |
  ."шаги"[0]."аргументы"."граф" as $g |
  if $g."схема"!="fuma.граф-JSON.2" then error("Неизвестная схема") else . end |
  # Проверяем и числа, которые оптимизация заменяет константами без вызова lower.
  if any($g|..|numbers; exact_safe_integer|not) then error("Неподдерживаемый литерал") else . end |
  if ($inputType|type)=="array" and $inputType[0]=="массив" and ($inputType[1]|type)!="array"
  then error("Нет формы входа правила") else . end |
  reduce $g."переменные"[] as $v ({env:{"вход":"$arg"},lines:[]};
    ("$v"+(.lines|length|tostring)) as $var |
    if (.env|has($v."имя")) then error("Повтор переменной") else . end |
    .env as $env | ($v."значение"|lower($env)) as $expr |
    .lines+=["  "+$expr+" as "+$var+" |"] | .env[$v."имя"]=$var) |
  .env as $env | (["def "+$name+"($arg):"]+.lines+["  "+($g."результат"|lower($env))+";"])|join("\n");
$registry[0] as $rules |
if length!=2*($rules|length) then error("Нужны пары планов и графов") else . end |
[range(0;length;2) as $i | .[$i].contract."вход" // error("Нет контракта входа правила")] as $types |
[range(1;length;2) as $i | .[$i]] |
if length!=($rules|length) or ($registry|length)!=1 then error("Состав графов расходится с реестром") else
  "# Выведено из графов FUMA. Команда выпуска в проверить-создание.sh.",
  "include \"запись\";",
  "def checked_array: if type==\"array\" then . else error(\"Нужен массив\") end;",
  "def checked_prefixes:",
  "  reduce .[] as $x ({sum:0,unknown:false,items:[0]};",
  "    (if $x==null then .unknown=true",
  "     elif ($x|exact_safe_integer) and ((.sum+$x)|fabs)<=9007199254740991 then .sum+=$x",
  "     else error(\"Неточная префиксная сумма\") end) |",
  "    .items+=[if .unknown then null else .sum end]) | .items;",
  "def checked_item($i): if type==\"array\" and $i>=0 and $i<length then .[$i] else error(\"Индекс вне массива правила типов\") end;",
  "def checked_condition: if type==\"boolean\" then . else error(\"Условие графа должно быть логическим\") end;",
  (range(length) as $i | $rules[$i] as $rule | .[$i] |
    emit($rule.name;$rule.graph;$types[$i]),
    (select($rule.name=="fuma_add_type") | scalar_catalog)),
  "def fuma_fixed_stream: "+(.[($rules|map(.name)|index("fuma_fixed"))]|streamable|tostring)+";"
end
