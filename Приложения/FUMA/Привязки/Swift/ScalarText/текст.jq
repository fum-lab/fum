def callAPI($id; $key; $args; $result):
  if $mode=="входы" then {id:$id,"операция":$key,"аргументы":$args}
  elif $mode=="ожидания" then
    if $result=={"error":true} then {id:$id,"ошибка":"неверные-аргументы"}
    else {id:$id,"результат":(if $result=="\u007f" then "\"\u007f\"" else $result|tojson end)} end
  else error("Неизвестный режим") end;

def save($name; $key; $args):
  callAPI($name; "Swift."+$key; $args+{"сохранить":$name}; "@"+$name);
def release($name): callAPI($name+"r"; "освободить-значение"; {"имя":$name}; true);
def categories: {
  Cc:"control",Cf:"format",Co:"privateUse",Cn:"unassigned",Cs:"surrogate",
  Lu:"uppercaseLetter",Ll:"lowercaseLetter",Lt:"titlecaseLetter",Lm:"modifierLetter",Lo:"otherLetter",
  Mn:"nonspacingMark",Mc:"spacingMark",Me:"enclosingMark",
  Nd:"decimalNumber",Nl:"letterNumber",No:"otherNumber",
  Pc:"connectorPunctuation",Pd:"dashPunctuation",Ps:"openPunctuation",Pe:"closePunctuation",
  Pi:"initialPunctuation",Pf:"finalPunctuation",Po:"otherPunctuation",
  Sm:"mathSymbol",Sc:"currencySymbol",Sk:"modifierSymbol",So:"otherSymbol",
  Zs:"spaceSeparator",Zl:"lineSeparator",Zp:"paragraphSeparator"
};
def number: reduce (split("")[]) as $d
  (0; . * 16 + ("0123456789ABCDEF"|index($d)));
def escaped($hex; $ascii):
  ($hex|number) as $n |
  ({"0":"\\0","9":"\\t","10":"\\n","13":"\\r","34":"\\\"","39":"\\'","92":"\\\\"}[$n|tostring]) //
  (if $n<32 or $n==127 or ($ascii and $n>127) then
    "\\u{"+(if $n<128 then $hex[-2:] elif $n<=65535 then $hex else ("00000000"+$hex)[-8:] end)+"}"
  else [$n]|implode end);

def hashes($id; $type; $a; $b):
  save($id+"a"; $type+".hashValue("+$type+")"; {"1":$a}),
  save($id+"b"; $type+".hashValue("+$type+")"; {"1":$b}),
  callAPI($id+"eq"; "Swift.Int.==(Int,Int)"; {"1":("@"+$id+"a"),"2":("@"+$id+"b")}; true),
  release($id+"b"),release($id+"a");

def codecs:
  (["ASCII.Parser","UTF8","UTF8.ForwardParser","UTF8.ReverseParser",
    "UTF16","UTF16.ForwardParser","UTF16.ReverseParser","UTF32.Parser"] | to_entries[] |
    ("codec"+(.key|tostring)) as $k |
    save($k; "Unicode."+.value+".init()"; {}), release($k)),
  save("first32"; "Unicode.UTF32.init()"; {}),
  save("second32"; "Unicode.UTF32.init()"; {}),
  (["==","!="][] as $op |
    callAPI("utf32"+$op; "Swift.Unicode.UTF32."+$op+"(Unicode.UTF32,Unicode.UTF32)";
            {"1":"@first32","2":"@second32"}; $op=="==")),
  hashes("utf32"; "Unicode.UTF32"; "@first32"; "@second32"),
  release("second32"), release("first32");

# Первые представители категорий и дополнительные случаи экранирования.
(reduce inputs as $line ({};
  ($line|split(";")) as $row |
  if $row[0]=="0378" then error("U+0378 уже назначена")
  elif ($row|length)!=15 or categories[$row[2]]==null then error("Неверная запись UnicodeData")
  elif .[$row[2]]==null then .[$row[2]]=$row
  elif (["0001","0009","000A","000D","0022","0027","002F","005C","007F","00BD","01A2","0451","1F600"]|index($row[0]))!=null
  then .[$row[0]]=$row else . end)) as $rows |
if ($rows|length)!=42 then error("Неполная выборка UnicodeData") else . end |
"Unicode.Scalar" as $s | "Unicode.Scalar.Properties" as $p |
"Unicode.GeneralCategory" as $g | "Unicode.NumericType" as $t |
save("sur"; $g+".surrogate()"; {}),
(($rows+{Cn:["0378","","Cn","","","","","",""]})[] | select(.[2]!="Cs") |
 . as $row | .[0] as $hex | ($hex|number) as $n |
 ("u"+$hex) as $id | ("@!"+$id) as $a | ("@"+$id+"p") as $b |
 save($id; $s+".init(UInt32)"; {"1":($n|tostring)}),
 save($id+"copy"; $s+".init(Unicode.Scalar)"; {"1":$a}),
 save($id+"lit"; $s+".init(unicodeScalarLiteral:Unicode.Scalar)"; {"1":("@"+$id+"copy")}),
 callAPI($id+"v"; "Swift.Unicode.Scalar.value(Unicode.Scalar)"; {"1":("@"+$id+"lit")}; $n),
 hashes($id+"h"; $s; $a; "@"+$id+"lit"),
 callAPI($id+"txt"; "Swift.Unicode.Scalar.description(Unicode.Scalar)"; {"1":$a}; [$n]|implode),
 callAPI($id+"dbg"; "Swift.Unicode.Scalar.debugDescription(Unicode.Scalar)"; {"1":$a}; "\""+escaped($hex;true)+"\""),
 (false,true | . as $ascii | callAPI($id+($ascii|tostring); "Swift.Unicode.Scalar.escaped(Unicode.Scalar,Bool)";
    {"1":$a,"2":($ascii|tostring)}; escaped($hex;$ascii))),
 save($id+"m"; $s+".customMirror(Unicode.Scalar)"; {"1":$a}),
 callAPI($id+"mirror"; "Swift.Mirror.description(Mirror)"; {"1":("@"+$id+"m")}; "Mirror for Scalar"),
 save($id+"p"; $s+".properties(Unicode.Scalar)"; {"1":$a}),
 ({"name":(if $row[1]=="" or ($row[1]|startswith("<")) then null else $row[1] end),
   nameAlias:(if $hex=="01A2" then "LATIN CAPITAL LETTER GHA" else null end),
   numericValue:(if $row[8]=="" then null else ($row[8]|split("/")|map(tonumber)|.[0]/(.[1]//1)) end)} |
   to_entries[] | callAPI($id+.key; "Swift."+$p+"."+.key+"("+$p+")"; {"1":$b}; .value)),
 save($id+"g"; $p+".generalCategory("+$p+")"; {"1":$b}),
 save($id+"e"; $g+"."+categories[$row[2]]+"()"; {}),
 callAPI($id+"ge"; "Swift."+$g+".==("+$g+","+$g+")"; {"1":("@"+$id+"g"),"2":("@"+$id+"e")}; true),
 callAPI($id+"gs"; "Swift."+$g+".!=("+$g+","+$g+")"; {"1":("@"+$id+"g"),"2":"@sur"}; true),
 hashes($id+"gh"; $g; "@"+$id+"g"; "@"+$id+"e"),
 save($id+"t"; $p+".numericType("+$p+")"; {"1":$b}),
 (if $row[6]!="" then "decimal" elif $row[7]!="" then "digit" elif $row[8]!="" then "numeric" else null end) as $kind |
 save($id+"k"; $t+"."+($kind//"decimal")+"()"; {}),
 callAPI($id+"te"; "Swift."+$t+".==("+$t+","+$t+")"; {"1":("@!"+$id+"t"),"2":("@"+$id+"k")}; if $kind then true else {error:true} end),
 (if $kind then
   callAPI($id+"tn"; "Swift."+$t+".!=("+$t+","+$t+")"; {"1":("@!"+$id+"t"),"2":("@"+$id+"k")}; false),
   hashes($id+"th"; $t; "@!"+$id+"t"; "@"+$id+"k")
 else empty end),
 (["k","t","e","g","p","m","lit","copy",""][]|release($id+.))),
release("sur"), codecs
