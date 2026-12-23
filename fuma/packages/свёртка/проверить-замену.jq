# Для трёх выборов из двух целых строим запросы о контрпримерах.
def require_shape(ok):
  if ok then . else error("Вне проверяемого фрагмента минимума") end;
def arg:
  if .==["переменная","а"] then "a"
  elif .==["переменная","б"] then "b"
  else error("Неизвестный аргумент") end;
def pair:
  require_shape(type=="array" and length==3 and .[0]=="массив" and (.[2]==0 or .[2]==1))
  | [(.[1]|arg),(.[2]|tostring)];
def choice:
  require_shape(type=="array" and length==4 and .[0]=="если" and
    (.[1]|type=="array" and length==3 and .[0]=="меньше"))
  | "(< \(.[1][1]|arg) \(.[1][2]|arg))" as $cond
  | (.[2]|pair) as $yes | (.[3]|pair) as $no
  | [range(2) as $k | "(ite \($cond) \($yes[$k]) \($no[$k]))"];
def check($condition):
  "(push 1)\n(assert \($condition))\n(check-sat)\n(pop 1)";
require_shape((.["шаги"]|length)==1 and .["шаги"][0]["оператор"]=="вычислить-JSON")
| .["шаги"][0]["аргументы"]["граф"]
| require_shape(.["схема"]=="fuma.граф-JSON.2" and .["числа"]=="целые64-без-дробей")
| .["переменные"]
| require_shape(length==3 and
    .[0]=={"имя":"а","значение":["путь",["переменная","вход"],0]} and
    .[1]=={"имя":"б","значение":["путь",["переменная","вход"],1]} and
    .[2]["имя"]=="ответы")
| .[2]["значение"]
| require_shape(length==4 and .[0]=="массив")
| .[1:] | map(choice) as $c
| "(set-logic QF_LIA)\n(declare-const a Int)\n(declare-const b Int)",
  check("(distinct \($c[0][0]) \($c[1][0]))"),
  check("(xor (distinct \($c[0][1]) \($c[1][1])) (= a b))"),
  check("(xor (distinct \($c[0][0]) \($c[2][0])) (distinct a b))"),
  "(assert (distinct \($c[0][1]) \($c[1][1])))\n(check-sat)\n(get-value (a b))"
