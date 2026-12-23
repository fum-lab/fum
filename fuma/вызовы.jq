include "запись";

# Адрес относительно всего файла. Обходим только выражения графа.
def call_paths:
  def graphs:
    if ."схема"=="fuma.граф-JSON.2" then []
    elif ."схема"=="fum.определение-оператора.2" then
      (."шаги"|keys_unsorted[]|["шаги",.,"аргументы","граф"]),
      ((."определения"//[])|keys_unsorted[]|["определения",.,"граф"])
    else error("Неизвестная схема исходника") end;
  graphs as $g | getpath($g) |
  if ."схема"!="fuma.граф-JSON.2" then error("Неизвестная схема графа") else
    (["результат"],((."переменные"//[])|keys_unsorted[]|["переменные",.,"значение"])) as $p |
    getpath($p) | ([],paths(arrays)) as $q | getpath($q) | arrays |
    select(.[0]=="вызвать") |
    if length==5 then $g+$p+$q else error("Форма вызова") end
  end;

def find_call($name;$version):
  call_paths as $p | getpath($p) |
  select(.[2]==$name and .[3]==$version) | [$p,.[1]];

def read_call($p;$name;$version):
  if any(find_call($name;$version); .[0]==$p) then
    getpath($p) as $v | ($v|fuma_text) as $t |
    if ($t|fuma_read)==$v then $t else error("Потеря выражения") end
  else error("Нет вызова по этому адресу") end;
