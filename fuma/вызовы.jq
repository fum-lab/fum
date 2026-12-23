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

# Строка индекса хранит точную версию и путь. Выражение раскрываем по запросу.
def call_rows($file):
  call_paths as $p | getpath($p) |
  {target:.[2:4],file:$file,path:$p,site:.[1]};

def calls_for($target;$detail):
  . as $doc | call_rows(input_filename) |
  select(.target==$target) |
  if $detail then
    .path as $p | [.file,$p,($doc|read_call($p;$target[0];$target[1]))]
  else [.file,.path,.site] end;

# Номера относятся только к сохранённому списку одного запроса, начиная с нуля.
def select_calls($indices):
  . as $rows |
  if ($indices|type)!="array" or ($rows|type)!="array" then error("Нужны списки")
  elif any($indices[]; if type!="number" then true else .!=floor or .<0 or .>=($rows|length) end)
  then error("Номер вне списка")
  else [$indices[] as $i | $rows[$i][2]] end;
