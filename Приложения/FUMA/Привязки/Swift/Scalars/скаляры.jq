# Из первых 256 записей UnicodeData.txt строим независимые ожидания для U+0000…U+00FF.
# В таблице хранятся простые преобразования. Для U+00DF нужны полные строки.
def mapped($field; $original):
  if $field=="" then $original
  elif ($field|test("^[0-9A-F]{4}$")) then
    [reduce ($field|split("")[]) as $d (0; . * 16 + ("0123456789ABCDEF"|index($d)))] | implode
  else error("Неверная кодовая точка "+$field) end;

def callAPI($id; $key; $args; $result):
  if $mode == "входы" then {id:$id,"операция":$key,"аргументы":$args}
  # JSONEncoder оставляет DEL в строке, jq экранирует его.
  elif $mode == "ожидания" then
    {id:$id,"результат":(if $result=="\u007f" then "\"\u007f\"" else $result|tojson end)}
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
([$n]|implode) as $original |
mapped($row[13]; $original) as $lc |
(if $n==223 then "SS" else mapped($row[12]; $original) end) as $uc |
(if $n==223 then "Ss" else mapped($row[14]; $original) end) as $tc |
($lc!=$original or $n==181 or $n==223) as $fold |
("s"+$id) as $s | ("p"+$id) as $p |
callAPI($id+"s"; "Swift.Unicode.Scalar.init(UInt8)"; {"1":$id,"сохранить":$s}; "@"+$s),
callAPI($id+".0"; "Swift.Unicode.UTF8.width(Unicode.Scalar)"; {"1":("@"+$s)}; if $n<128 then 1 else 2 end),
callAPI($id+".1"; "Swift.Unicode.UTF16.width(Unicode.Scalar)"; {"1":("@"+$s)}; 1),
callAPI($id+".2"; "Swift.Unicode.Scalar.value(Unicode.Scalar)"; {"1":("@"+$s)}; $n),
callAPI($id+".3"; "Swift.Unicode.Scalar.isASCII(Unicode.Scalar)"; {"1":("@"+$s)}; $n<128),
callAPI($id+"p"; "Swift.Unicode.Scalar.properties(Unicode.Scalar)"; {"1":("@"+$s),"сохранить":$p}; "@"+$p),
({
  lowercaseMapping:$lc, uppercaseMapping:$uc, titlecaseMapping:$tc,
  changesWhenLowercased:($lc!=$original), changesWhenUppercased:($uc!=$original),
  changesWhenTitlecased:($tc!=$original),
  changesWhenCaseMapped:($lc!=$original or $uc!=$original or $tc!=$original),
  changesWhenCaseFolded:$fold,
  changesWhenNFKCCaseFolded:($fold or ($row[5]|startswith("<")) or $n==173),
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
