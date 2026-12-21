def callAPI($id; $key; $args; $result):
  if $mode=="входы" then {id:$id,"операция":$key,"аргументы":$args}
  elif $mode!="ожидания" then error("Неизвестный режим")
  elif $result==null then {id:$id,"ошибка":"неверные-аргументы"}
  else {id:$id,"результат":($result|tojson)} end;

# nil ожидается для суррогатов, выхода за пределы и строк с числом скаляров, отличным от одного.
def samples:
  ([-1,0,127,128,255,256,1105,2047,2048,55295,55296,56319,56320,57343,57344,
    65535,65536,128512,1114111,1114112,4294967295][] as $n |
    ["Int","UInt16","UInt32"][] as $type |
    select($type=="Int" or ($n>=0 and ($type=="UInt32" or $n<=65535))) |
    [$type,$n,(if ($n>=55296 and $n<=57343) or $n<0 or $n>1114111 then null else $n end)]),
  ((["",null],["ё",1105],["е\u0308",null],["中",20013],["😀",128512],["ab",null]) | ["String"]+.);

[samples] | to_entries[] | (.key|tostring) as $id | .value as [$type,$input,$n] |
("u"+$id) as $name |
callAPI($id+"s"; "Swift.Unicode.Scalar.init("+$type+")"; {"1":($input|tojson),"сохранить":$name}; "@"+$name),
([["Swift.Unicode.Scalar.value(Unicode.Scalar)",$n],
  ["Swift.Unicode.UTF8.width(Unicode.Scalar)",(if $n<128 then 1 elif $n<2048 then 2 elif $n<65536 then 3 else 4 end)],
  ["Swift.Unicode.UTF16.width(Unicode.Scalar)",(if $n<65536 then 1 else 2 end)]] |
  to_entries[] | callAPI($id+"."+(.key|tostring); .value[0]; {"1":("@!"+$name)};
    if $n==null then null else .value[1] end)),
callAPI($id+"r"; "освободить-значение"; {"имя":$name}; true)
