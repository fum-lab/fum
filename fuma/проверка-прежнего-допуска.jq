include "вызовы";

# У фиксированного массива сохраняются число и порядок позиций.
# Каждая позиция может независимо задавать массив произвольной длины.
def matches_input($arg):
  def fits($declared):
    if .==$declared then true
    elif type!="array" or .[0]!="массив" then false
    elif ($declared|type)=="object" then
      ($declared|vector_kind(true;fixed_kind(scalar_kind or result_vector))) and
      all(.[1][]; . as $item | $declared.element|accepts_result($item))
    elif ($declared|type)=="array" and ($declared|length)==2 and
         $declared[0]=="массив" and ($declared[1]|type)=="array" then
      .[1] as $items | ($items|length)==($declared[1]|length) and
      all($items|keys[]; . as $i | $items[$i]|fits($declared[1][$i]))
    else false end;
  if ($arg|type)=="array" and $arg[0]=="объект" then data_kind("выход")==$arg
  else data_kind | fits($arg) end;

# Автономным вызовам без снимка FUMA сохраняем прежний допуск.
def compound_session($p):
  if ($p|has("contract")) and any($p.cases[]?; ."вход"|matches_input($p.contract."вход")|not)
  then error("Проверочный случай не соответствует контракту")
  else compound_session_after_input_check($p) end;

def constructor_source($snapshot;$program):
  constructor_source($snapshot;$program;compound_session($program));

# Автономным потребителям без конструктора пока нужна прежняя проверка.
def check_creation_inputs:
  . as $p |
  if any($p.cases[]?; ."вход"|matches_input($p.contract."вход")|not)
  then error("Нужны переменные, результат и примеры точного контракта")
  else . end;

def create_source($name):
  check_creation_inputs | create_source_after_input_check($name);

def verify_creation_plan($plan):
  verify_creation_plan_after_input_check($plan|check_creation_inputs);
