# Из первых 256 записей UnicodeData.txt строим независимые ожидания для U+0000…U+00FF.
def callAPI($id; $key; $args; $result):
  if $mode == "входы" then {id:$id,"операция":$key,"аргументы":$args}
  elif $mode == "ожидания" then {id:$id,"результат":($result|tojson)}
  else error("Неизвестный режим") end;

[limit(256; inputs | split(";"))] as $rows |
if ($rows|length) != 256 then error("Неполная таблица") else . end |
range(0;256) as $n |
($n|tostring) as $id |
$rows[$n] as $row |
("0123456789ABCDEF" | split("")) as $hex |
if ($row|length)!=15 or $row[0]!=("00"+$hex[($n/16|floor)]+$hex[$n%16])
then error("Нарушен порядок UnicodeData в строке "+$id) else . end |
$row[2] as $category |
($category|startswith("L")) as $letter |
($category=="Ll" or $n==170 or $n==186) as $lower |
($category=="Lu") as $upper |
($category=="Nd" or ($n>=65 and $n<=70) or ($n>=97 and $n<=102)) as $digit |
("s"+$id) as $s | ("p"+$id) as $p |
callAPI($id+"s"; "Swift.Unicode.Scalar.init(UInt8)"; {"1":$id,"сохранить":$s}; "@"+$s),
callAPI($id+".0"; "Swift.Unicode.UTF8.width(Unicode.Scalar)"; {"1":("@"+$s)}; if $n<128 then 1 else 2 end),
callAPI($id+".1"; "Swift.Unicode.UTF16.width(Unicode.Scalar)"; {"1":("@"+$s)}; 1),
callAPI($id+".2"; "Swift.Unicode.Scalar.value(Unicode.Scalar)"; {"1":("@"+$s)}; $n),
callAPI($id+".3"; "Swift.Unicode.Scalar.isASCII(Unicode.Scalar)"; {"1":("@"+$s)}; $n<128),
callAPI($id+"p"; "Swift.Unicode.Scalar.properties(Unicode.Scalar)"; {"1":("@"+$s),"сохранить":$p}; "@"+$p),
({
  isASCIIHexDigit:$digit, isHexDigit:$digit, isAlphabetic:$letter,
  isLowercase:$lower, isUppercase:$upper, isCased:($lower or $upper),
  isIDStart:$letter, isXIDStart:$letter,
  isIDContinue:($letter or $category=="Nd" or $n==95 or $n==183),
  isXIDContinue:($letter or $category=="Nd" or $n==95 or $n==183),
  isBidiMirrored:($row[9]=="Y"),
  isWhitespace:($category=="Zs" or ($n>=9 and $n<=13) or $n==133),
  isPatternWhitespace:($n==32 or ($n>=9 and $n<=13) or $n==133),
  isDash:($category=="Pd"), isDefaultIgnorableCodePoint:($n==173),
  isExtender:($n==183), isSoftDotted:($n==105 or $n==106)
} | to_entries[] | callAPI($id+"."+.key; "Swift.Unicode.Scalar.Properties."+.key+"(Unicode.Scalar.Properties)"; {"1":("@"+$p)}; .value)),
callAPI($id+"pr"; "освободить-значение"; {"имя":$p}; true),
callAPI($id+"r"; "освободить-значение"; {"имя":$s}; true)
