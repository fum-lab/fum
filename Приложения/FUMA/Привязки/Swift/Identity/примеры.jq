# Вход — отсортированные ключи isTriviallyIdentical из полного каталога.
# Ответы заданы до исполнения. Сравниваем значение с ним самим и разные строки.
def callCase($key; $args1; $answer):
  {q: {"операция":$key,"аргументы":$args1}, a:($answer|tojson)};
def saveCase($name; $key; $args1):
  callCase($key; $args1 + {"сохранить":$name}; "@"+$name);
def compareCase($key; $a; $b; $result):
  callCase($key; {"1":("@"+$a),"2":("@"+$b)}; $result);
def stringsFor($type; $name; $text):
  if $type == "String" then
    saveCase($name; "Swift.String.+(String,String)"; {"1":($text|tojson),"2":"\"\""})
  elif $type == "Substring" then
    saveCase($name; "Swift.Substring.init(String)"; {"1":($text|tojson)})
  else
    ($type | split(".")) as [$base,$view] |
    ({"UTF8View":"utf8","UTF16View":"utf16","UnicodeScalarView":"unicodeScalars"}[$view] //
      error("неизвестное представление")) as $field |
    saveCase($name; "Swift.\($base).\($field)(\($base))"; {"1":"@\($base)\($text)"})
  end;
def example($i; $key):
  ($key | split(".isTriviallyIdentical(")[0] | ltrimstr("Swift.")) as $type |
  if ($type | test("^(String|Substring)($|\\.)")) then
    ($type | gsub("\\.";"")) as $name |
    ($name+"a") as $a | ($name+"bb") as $b |
    stringsFor($type; $a; "a"), stringsFor($type; $b; "bb"),
    compareCase($key; $a; $a; true), compareCase($key; $a; $b; false)
  else
    ("v"+($i|tostring)) as $name |
    (if ($type == "UnsafeRawBufferPointer" or $type == "UnsafeMutableRawBufferPointer") then
       # Пустой буфер без адреса. Чтения и записи по указателю нет.
       ($type|sub("BufferPointer$";"Pointer")) as $pointer |
       saveCase($name; "Swift.\($type).init(start:\($pointer)?,count:Int)"; {"1":"null","2":"0"})
     elif ($type|test("^(Array|ArraySlice|ContiguousArray|Dictionary|Set)<")) then
       saveCase($name; "Swift.\($type).init()"; {})
     else error("нет примера для "+$type) end),
    compareCase($key; $name; $name; true)
  end;
# Базовые строки нужны до построения представлений. Порядок каталога несущественен.
if length != 40 or (unique|length) != length then error("ожидалось 40 разных ключей") else . end |
sort_by([split(".")|length,.]) | to_entries |
[.[] | example(.key; .value)] | to_entries[] |
(.key|tostring) as $id | {"вход":({id:$id}+.value.q),"ответ":{id:$id,"результат":.value.a}}
