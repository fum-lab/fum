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
def lower($env):
  if type=="string" then tojson
  elif .== -1 then "-1"
  elif .==0 then "0"
  elif .==1 then "1"
  elif .==2 then "2"
  elif .==3 then "3"
  elif .==64 then "64"
  elif type=="array" and .[0]=="индекс-равных" and length==2 then
    "(\(.[1]|lower($env)) | if type==\"array\" then to_entries | group_by(.value) | map((map(.key)|min) as $first | .[] | .value=$first) | sort_by(.key) | map(.value) else error(\"Нужен массив\") end)"
  elif type=="array" and .[0]=="соединить-массивы" and length<=65 then
    "(["+(.[1:]|map(lower($env))|join(", "))+"] | if all(.[]; type==\"array\") then add // [] else error(\"Нужны массивы\") end)"
  elif type=="array" and .[0]=="отобразить" and length==4 and (.[2]|type)=="string" and
       (.[2] as $name | $env|has($name)|not) then
    ("$item"+($env|length|tostring)) as $var |
    .[2] as $name | (.[3]|lower($env+{($name):$var})) as $body |
    "(\(.[1]|lower($env)) | map(. as \($var) | \($body)))"
  elif type=="array" and .[0]=="префиксные-суммы" and length==2 then
    "(reduce (\(.[1]|lower($env)))[] as $bit ([0]; if ($bit==0 or $bit==1) then .+[.[-1]+$bit] else error(\"Нужен признак 0 или 1\") end))"
  elif type!="array" then error("Неподдерживаемый литерал")
  elif .==["истина"] then "true"
  elif .==["ложь"] then "false"
  elif .[0]=="сложить" and length==3 and .[2]==1 then
    "(\(.[1]|lower($env)) | if type==\"number\" and floor==. and fabs<9007199254740991 then .+1 else error(\"Нужен точный целый аргумент приращения\") end)"
  elif .[0]=="меньше" and length==3 then
    "(\(.[1]|lower($env)) < \(.[2]|lower($env)))"
  elif .[0]=="переменная" and length==2 then $env[.[1]] // error("Неизвестная переменная")
  elif .[0]=="путь" and length==3 and (.[2]|IN(0,1,2,3,4)) then
    "(\(.[1]|lower($env)))[\(.[2])]"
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
    "(if \(.[1]|lower($env)) then \(.[2]|lower($env)) else \(.[3]|lower($env)) end)"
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
def emit($name;$id):
  if ."идентификатор"!=$id or ."версия"!=1 or ."определения"!=[] or ."правила"!=[] or
     (."шаги"|length)!=1 or ."шаги"[0]."оператор"!="вычислить-JSON"
  then error("Нужен один граф правила") else . end |
  ."шаги"[0]."аргументы"."граф" as $g |
  if $g."схема"!="fuma.граф-JSON.2" then error("Неизвестная схема") else . end |
  reduce $g."переменные"[] as $v ({env:{"вход":"$arg"},lines:[]};
    ("$v"+(.lines|length|tostring)) as $var |
    if (.env|has($v."имя")) then error("Повтор переменной") else . end |
    .env as $env | ($v."значение"|lower($env)) as $expr |
    .lines+=["  "+$expr+" as "+$var+" |"] | .env[$v."имя"]=$var) |
  .env as $env | (["def "+$name+"($arg):"]+.lines+["  "+($g."результат"|lower($env))+";"])|join("\n");
if length!=29 then error("Нужны двадцать девять правил") else
  "# Выведено из графов FUMA. Команда выпуска в проверить-создание.sh.",
  (.[0]|emit("fuma_branch";"тип-ветвей")),
  (.[1]|emit("fuma_binary";"тип-бинарной-операции")),
  (.[2]|emit("fuma_index";"диапазон-индекса")),
  (.[3]|emit("fuma_add_type";"добавить-тип")),
  (.[3]|scalar_catalog),
  (.[4]|emit("fuma_sum_scan";"типы-префиксов")),
  (.[5]|emit("fuma_guard";"защищённый-индекс")),
  (.[6]|emit("fuma_optional";"пустая-замена")),
  (.[7]|emit("fuma_prefix";"общий-префикс")),
  (.[8]|emit("fuma_paths";"продлить-пути")),
  (.[9]|emit("fuma_union";"объединить-пути")),
  (.[10]|emit("fuma_first";"первые-вхождения")),
  (.[11]|emit("fuma_demand";"требования-аргументов")),
  (.[12]|emit("fuma_integer_arity";"арность-целочисленной-операции")),
  (.[13]|emit("fuma_min_length";"минимальная-длина")),
  (.[14]|emit("fuma_uniform";"однородность-типов")),
  (.[15]|emit("fuma_fixed";"фиксированная-форма")),
  (.[16]|emit("fuma_sources";"совместимость-источников")),
  (.[17]|emit("fuma_refine";"уточнять-вызов")),
  (.[18]|emit("fuma_length_kind";"допуск-длины")),
  (.[19]|emit("fuma_select_types";"выбрать-типы")),
  (.[20]|emit("fuma_accept_variants";"допуск-вариантов")),
  (.[21]|emit("fuma_string_signature";"сигнатура-строки")),
  (.[22]|emit("fuma_prefix_indices";"индексы-префиксов")),
  (.[23]|emit("fuma_scalar_vector";"скалярный-вектор")),
  (.[24]|emit("fuma_guarded_read";"чтение-по-длине")),
  (.[25]|emit("fuma_length_condition";"условие-длины")),
  (.[26]|emit("fuma_exclude_tag";"исключить-вызов-по-коду")),
  (.[27]|emit("fuma_input_branch";"ветвь-по-длине-входа")),
  (.[28]|emit("fuma_branch_requirement";"требование-ветви")),
  "def fuma_fixed_stream: "+(.[15]|streamable|tostring)+";"
end
