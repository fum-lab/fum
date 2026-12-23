# Вход — канонический допуск и подмены индексов его вызова.
include "запись";
def call: ["шаги",0,"аргументы","граф","переменные",6,"значение",4];
def indices:
  getpath(call) as $a |
  if ($a|length)!=5 then error("Ожидались четыре поля") else
    [$a[1: ][][2]] as $v |
    if (all($v[]; type=="number" and floor==.)) and
       ([$v[0],$v[3]]|all(.>=0 and .<=1)) and ([$v[1],$v[2]]|all(.>=0 and .<=4))
    then $v else error("Индекс за границей допуска") end
  end;
def normalize: reduce range(1;5) as $i (.;setpath(call+[$i,2];0));
if length<2 or length>65 or .[0]."идентификатор"!="допустить-пробу" or .[0]."версия"!=1 or
   (.[0]|indices)!=[0,1,2,1] or (.[0]|getpath(call[:-1])|.[:4])!=["вызвать","проверить","предел-обзора",1] or
   (map(normalize)|unique|length)!=1 then error("Ожидались только подмены индексов") else . end |
# Первые шесть привязок задают контракт входа. На допустимом входе
# остатки — бюджет за вычетом списка неотрицательных слагаемых.
def term:
  if .==["переменная","путь"] then [1]
  elif .==["переменная","пауза"] then [2]
  elif .==["переменная","открыт"] then [3]
  else error("Неизвестное слагаемое") end;
def spent($env):
  if length==2 and .[0]=="переменная" then ($env[.[1]] // error("Неизвестный остаток"))
  elif length==3 and .[0]=="вычесть" then (.[1]|spent($env)) + (.[2]|term)
  else error("Ожидалось вычитание из бюджета") end;
def bounds($env):
  if .==["массив",2] then []
  elif length==4 and .[0]=="если" and .[1][0]=="меньше" and (.[1]|length)==3 and
       (.[2]==["массив",0] or .[2]==["массив",1]) then
    [((.[1][1]|spent($env)) + (.[1][2]|term))] + (.[3]|bounds($env))
  else error("Неизвестная ветвь допуска") end;
def cost:
  if (length!=1 or .[0]."идентификатор"!="предел-обзора" or .[0]."версия"!=1) then error("Нужен предел обзора") else .[0]."граф" end |
  ."переменные" as $vars | $vars[6]."значение" as $r | $vars[7]."значение" as $s |
  ."результат" as $out |
  if ($vars|map(."имя"))!=["полный","запас","путь","пауза","открыт","допуск","остаток","после"] or
     $r!=["если",["переменная","допуск"],$r[2],-1] or
     $s!=["если",["меньше",["переменная","остаток"],0],-1,$s[3]] or
     $out!=["если",["переменная","допуск"],$out[2],["массив"]]
  then error("Изменена схема остатков") else . end |
  {"запас":[]} | ."остаток"=($r[2]|spent({"запас":[]})) |
  . as $env | ."после"=($s[3]|spent($env)) |
  . as $all | ($out[2]|bounds($all)) as $tests |
  if any($tests[];length>8) then error("Слишком длинная сумма") else . end |
  def dominates($x;$y): all(range(1;4) as $i|
    (($x|map(select(.==$i))|length)>=($y|map(select(.==$i))|length)));
  if any($tests[];dominates(.;$all."остаток")) then . else error("Не доказана неотрицательность остатка") end |
  ($tests|map(sort)|unique) as $distinct |
  [$distinct[] as $x|select(any($distinct[]; .!=$x and dominates(.;$x))|not)|$x] |
  if length>64 then error("Слишком много порогов") else . end;
(.[0]."определения"|cost) as $terms |
map(indices) as $models |
def limit($i):
  $models[$i] as $v |
  ["8","вход.2","вход.3","10","11"] as $path |
  [null,$path[$v[1]],$path[$v[2]],"вход.1"] as $args |
  if $v[3]==0 then error("Флаг зависит от бюджета") else
  def total:
    if length==1 then .[0] else (length/2|floor) as $mid |
    "(сложить "+(.[:$mid]|total)+" "+(.[$mid:]|total)+")" end;
  ($terms|map(map($args[.])|total)) as $sums |
  ("расходы"+($i|tostring)) as $name |
  (if ($sums|length)==1 then {bind:"",value:$sums[0]} else
    {bind:("{имя:"+$name+" значение:(упорядочить-множество-целых (множество-целых "+($sums|join(" "))+") \"модуль-целого-затем-целое@1\")} "),
     value:("(путь (переменная "+$name+") (вычесть (длина (переменная "+$name+")) 1))")} end) |
  .value as $cost |
  .value=(if $v[0]==0 then "(если (меньше вход.0 "+$cost+") вход.0 "+$cost+")"
  else "(если (меньше вход.1 "+$cost+") вход.0 0)" end) end;
[range($models|length)|limit(.)] as $compiled |
($compiled[1:]|map(.value)|join(" ")) as $limits |
.[0] | ."идентификатор"="интервал-различения" | ."определения"=[] |
."шаги"[0]."аргументы"."граф"=(("{схема:fuma.граф-JSON.2 числа:целые64-без-дробей переменные:("+
($compiled|map(.bind)|join(""))+"{имя:порог значение:"+$compiled[0].value+"} "+
"{имя:края значение:(упорядочить-множество-целых (множество-целых "+$limits+") \"модуль-целого-затем-целое@1\")} "+
"{имя:верх значение:(путь (переменная края) (вычесть (длина (переменная края)) 1))}) "+
"результат:(если (меньше (переменная верх) (переменная порог)) (массив (переменная верх) (переменная порог)) "+
"(если (меньше (переменная порог) края.0) (массив (переменная порог) края.0) (массив)))}")|fuma_read)
