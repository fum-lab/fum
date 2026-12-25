import "правила-типов" as rules;
# Верхняя граница числа ячеек для проверенного числового графа ARM64.
# Форма хранит максимальную длину массива на каждой глубине.
def reserve_with_reference($input_value; $reference_cells):
  def join_shapes: transpose | map(max);
  def bounded:
    if . > 32768 then error("Превышен штатный резерв") else . end;
  def shape:
    if type=="number" then []
    elif type=="array" then [length] + (map(shape)|join_shapes)
    else error("Ожидались массивы и числа") end;
  def estimate($env):
    if type=="number" then {cost:0,form:[]}
    elif type!="array" then error("Неизвестное выражение")
    elif .[0]=="переменная" then
      {cost:0,form:($env[.[1]] // error("Нет переменной"))}
    elif .[0]=="если" then
      (.[1]|estimate($env)) as $c |
      (.[2:]|map(estimate($env))) as $arms |
      {cost:(($c.cost+($arms|map(.cost)|max))|bounded),
       form:($arms|map(.form)|join_shapes)}
    elif .[0]=="свернуть-массив" then
      (.[1]|estimate($env)) as $src |
      (.[2]|estimate($env)) as $init |
      ($src.form[0]//0) as $n |
      (($src.cost+$init.cost)|bounded) as $base |
      if $n==0 then {cost:$base,form:$init.form}
      else
        .[3] as $item | .[4] as $state |
        (.[5]|estimate($env+{($item):$src.form[1:],($state):$init.form})) as $step |
        # Верхняя граница длины может включать пустой вход.
        ([$init.form,$step.form]|join_shapes) as $form |
        if (rules::fuma_fold_shape([$n,$init.form,$form])|not) then error("Растущая форма накопителя")
        else {cost:(($base+$n*$step.cost)|bounded),form:$form} end
      end
    elif .[0]=="отобразить" then
      (.[1]|estimate($env)) as $src |
      ($src.form[0]//0) as $n |
      .[2] as $name |
      (.[3]|estimate($env+{($name):$src.form[1:]})) as $body |
      {cost:(($src.cost+$n*(1+$body.cost))|bounded),form:([$n]+$body.form)}
    else
      .[0] as $op | (.[1:]|map(estimate($env))) as $args |
      ($args|map(.cost)|add//0) as $base |
      if $op=="массив" then
        {cost:(($base+($args|length))|bounded),form:([($args|length)]+($args|map(.form)|join_shapes))}
      elif $op=="путь" then
        {cost:($base|bounded),form:$args[0].form[(($args|length)-1):]}
      elif ["равно","меньше","длина","сумма","сложить","вычесть","умножить","разделить-неотрицательные-вниз"]|index($op) then
        {cost:($base|bounded),form:[]}
      else error("Нет оценки для "+($op|tostring)) end
    end;
  if ."схема"!="fuma.граф-JSON.2" then error("Неизвестный граф") else . end |
  . as $g |
  # Только у первой связки исходное имя входа заведомо не затенено.
  def first_guard:
    if ($input_value|type)=="array" and type=="array" and .[0]=="если"
       and (.[1]|type)=="array" and .[1][0]=="равно"
       and .[1][1]==["длина",["переменная","вход"]]
       and (.[1][2]|type)=="number" and (.[1][2]|fabs)<8192
    then if .[1][2]==($input_value|length) then .[2] else .[3] end
    else . end;
  reduce ($g."переменные"|to_entries[]) as $item
    ({env:{"вход":($input_value|shape)},peak:0,cost:([$input_value|..|arrays|length]|add//0)};
     .env as $env |
     ($item.value."значение"|if $item.key==0 then first_guard else . end) as $expr |
     ($expr|estimate($env)) as $r |
     .env[$item.value."имя"]=$r.form |
     .peak=([.peak,.cost+$r.cost]|max|bounded) |
     # Сумма восстанавливает указатель после чтения аргумента.
     if ($expr|type)=="array" and $expr[0]=="сумма" then .
     else .cost += $r.cost end) |
  .env as $env |
  (.cost+($g."результат"|estimate($env)|.cost)) as $result_end |
  # К моменту размещения эталона временные ячейки связок уже свободны.
  [.peak, $result_end+$reference_cells] | max | bounded
;

def reserve_cells($input_value): reserve_with_reference($input_value; 0);

# Проверка размещает эталон после вызова и сбрасывает указатель между примерами.
def fixture_cells($rows):
  if (."шаги"|length)!=1 or ."шаги"[0]."оператор"!="вычислить-JSON"
     or ($rows|type)!="array" or ($rows|length)==0
  then error("Нужны примеры одного графа") else . end |
  ."шаги"[0]."аргументы"."граф" as $g |
  [1, ($rows[] |
    if keys!=["вход","ожидание"] or
       (."ожидание"|any(..; type!="array" and type!="number" and type!="boolean"))
    then error("Неизвестный формат проверки") else . end |
    ."вход" as $x |
    ([."ожидание"|..|arrays|length]|add//0) as $reference |
    ($g|reserve_with_reference($x; $reference))
  )] | max | select(.<=32768)
;
