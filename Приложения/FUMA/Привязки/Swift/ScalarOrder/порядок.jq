def callAPI($id; $key; $args; $result):
  if $mode=="входы" then {id:$id,"операция":$key,"аргументы":$args}
  elif $mode=="ожидания" then {id:$id,"результат":($result|tojson)}
  else error("Неизвестный режим") end;

def number: reduce (split("")[]) as $d
  (0; . * 16 + ("0123456789ABCDEF"|index($d)));

# Берём первого представителя каждого класса в порядке UnicodeData.
(reduce inputs as $line ({};
  ($line|split(";")) as $row |
  if ($row|length)!=15 or ($row[0]|test("^[0-9A-F]{4,6}$")|not) or
     ($row[3]|test("^(0|[1-9][0-9]{0,2})$")|not) or ($row[3]|tonumber)>255
  then error("Неверная запись UnicodeData")
  else .[$row[3]] //= ($row[0]|number) end)) as $first |
if ($first|length)!=56 or $first["230"]!=768 or $first["232"]!=789 or $first["220"]!=790
then error("Изменился набор классов Unicode") else . end |
"Unicode.CanonicalCombiningClass" as $ccc |
"Unicode.Scalar" as $scalar |
($first|to_entries|map({n:.value,c:(.key|tonumber)})|sort_by(.c)) as $all |
([range(0;($all|length)) as $i | [$all[$i],$all[($i+1)%($all|length)]]] +
 [[{n:768,c:230},{n:769,c:230}],[{n:789,c:232},{n:790,c:220}],[$all[0],$all[0]]]) |
to_entries[] | .value as $pair | ("o"+(.key|tostring)) as $id |
($pair|to_entries[] | ($id+(.key|tostring)) as $k | .value as $v |
  callAPI($k+"s"; "Swift.Unicode.Scalar.init(UInt32)"; {"1":($v.n|tostring),"сохранить":($k+"s")}; "@"+$k+"s"),
  callAPI($k+"p"; "Swift.Unicode.Scalar.properties(Unicode.Scalar)"; {"1":("@!"+$k+"s"),"сохранить":($k+"p")}; "@"+$k+"p"),
  callAPI($k+"c"; "Swift.Unicode.Scalar.Properties.canonicalCombiningClass(Unicode.Scalar.Properties)";
          {"1":("@"+$k+"p"),"сохранить":($k+"c")}; "@"+$k+"c"),
  callAPI($k+"raw"; "Swift."+$ccc+".rawValue("+$ccc+")"; {"1":("@"+$k+"c")}; $v.c),
  callAPI($k+"b"; "Swift."+$ccc+".init(rawValue:UInt8)"; {"1":($v.c|tostring),"сохранить":($k+"b")}; "@"+$k+"b"),
  callAPI($k+"check"; "Swift."+$ccc+".==("+$ccc+","+$ccc+")"; {"1":("@"+$k+"b"),"2":("@"+$k+"c")}; true)),
(["s","c"][] as $suffix |
  (if $suffix=="s" then [$scalar,"@!","n"] else [$ccc,"@","c"] end) as [$type,$prefix,$field] |
  $pair[0][$field] as $a | $pair[1][$field] as $b |
  {"==":($a==$b),"!=":($a!=$b),"<":($a<$b),"<=":($a<=$b),">":($a>$b),">=":($a>=$b)} |
  to_entries[] | callAPI($id+$suffix+.key; "Swift."+$type+"."+.key+"("+$type+","+$type+")";
    {"1":($prefix+$id+"0"+$suffix),"2":($prefix+$id+"1"+$suffix)}; .value)),
(["0","1"][] as $i | ["b","c","p","s"][] as $suffix | ($id+$i+$suffix) as $k |
  callAPI($k+"r"; "освободить-значение"; {"имя":$k}; true))
