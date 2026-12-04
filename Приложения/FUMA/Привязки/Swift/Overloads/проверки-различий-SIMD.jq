# Независимое ожидание для повторения одного значения и склейки двух половин.
def vector_sample($key; $variant):
  ($key | capture("^Swift[.]SIMD(?<n>2|3|4|8|16|32|64)<(?<type>U?Int(?:8|16|32|64)?|Double|Float(?:16)?)>[.]init[(](?<params>[^)]+)[)]$")
    // error("Нет образца для " + $key)) as $shape |
  ($shape.n|tonumber) as $n |
  ($shape.type | startswith("UInt")) as $u |
  ($shape.type | test("^(Double|Float)")) as $f |
  if $shape.params == "repeating:\($shape.type)" then
    (if $variant == 0 then
       if $u then 17 elif $f then -1.5 else -17 end
     else
       if $u then 255 elif $f then 28.5 else 127 end
     end) as $v |
    {args:{"1":($v|tostring)}, lanes:[range(0;$n)|$v]}
  else
    ($n/2) as $h |
    if $n%2 != 0 or
       $shape.params != "lowHalf:SIMD\($h)<\($shape.type)>,highHalf:SIMD\($h)<\($shape.type)>"
    then error("Неизвестный конструктор " + $key) else . end |
    [range(0;$h) | if $variant == 0 then . elif $u then 127-. else -1-. end] as $low |
    [range(0;$h) | if $variant == 0 then 95-. else 64+. end] as $high |
    {args:{"1":($low|tojson),"2":($high|tojson)}, lanes:($low+$high)}
  end;

def sample($key; $variant):
  if $key | startswith("Swift.SIMDMask<") then
    ($key | capture("^Swift[.]SIMDMask<SIMD(?<n>2|3|4|8|16|32|64)<Int(?:8|16|32|64)?>>[.]init[(]repeating:Bool[)]$")
      // error("Нет образца для " + $key)) as $shape |
    ($variant == 0) as $v |
    {args:{"1":($v|tostring)}, lanes:[range(0;($shape.n|tonumber))|$v]}
  else vector_sample($key; $variant) end;

if ."схема" != "fum.различия-выбора-перегрузок-Swift.1" or (."различия"|length)==0
then error("Нужны различия выбора Swift") else . end |
."различия" | to_entries[] | . as $row |
range(0;2) as $variant |
"\($row.key)-\($variant)" as $id |
sample($row.value."ключ"; $variant) as $sample |
{"вход":{id:$id,"операция":$row.value."ключ","аргументы":$sample.args},
 "ожидание":{id:$id,"результат":($sample.lanes|tojson)}}
