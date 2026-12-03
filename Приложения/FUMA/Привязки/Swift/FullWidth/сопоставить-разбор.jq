# Число из эталона остаётся строкой. Даже соседние UInt128 должны различаться.
def indexById:
  . as $rows | INDEX(.id) |
  if length != ($rows|length) then error("повтор id") else . end;

.direct as $direct | .expected as $expected | .calls as $calls | .factory as $factory |
($calls | indexById) as $requests |
($factory | indexById) as $answers |
($expected | indexById) as $values |
[$direct[]."операция" | split(".")[1]] | unique as $types |
[$calls[] | select(.id|endswith("-m")) | ."операция"] | sort as $arrays |
if ($types|length) != 12 or ($direct|map(.id)) != ($expected|map(.id)) or
   ($calls|map(.id)) != ($factory|map(.id)) or
   $expected != [$factory[] | select(.id|test("^[0-9]+$"))]
then error("расходятся ответы двух форм разбора")
elif $arrays != ([$types[] | "Swift.Sequence.compactMap([String],String->\(.)?)"] | sort)
then error("ожидался один разбор массива на тип")
else . end |
[$direct[] as $q | $values[$q.id]."результат" as $number | select($number != null) |
  ($q."операция" | split(".")[1]) as $t |
  ($q."аргументы"."1" | fromjson) as $text |
  (["Int","1","2","3"], ["String","a","b","c"]) as [$k,$a,$b,$c] |
  ($q.id + "-" + $k) as $id | $requests[$id] as $call |
  (if $number == "null" then "" else "\"\($a)\":\($number)," end) as $pair |
  if $call."операция" != "Swift.Dictionary.compactMapValues([\($k):String],String->\($t)?)" or
     $call."аргументы"."2" != "@parse" or
     ($call."аргументы"."1" | fromjson) != {($a):$text, ($b):"!", ($c):"0"} or
     $answers[$id] != {id:$id,"результат":("{"+$pair+"\"\($c)\":0}")}
  then error("расходится разбор словаря " + $id) else $id end] as $ids |
if ($ids|sort) != ([$calls[] | select(."операция"|startswith("Swift.Dictionary.compactMapValues(")) | .id] | sort)
then error("лишний вызов разбора словаря")
else {"совпало":($expected|length),"толькоПрямой":0,"массивы":($arrays|length),"словари":($ids|length)} end
