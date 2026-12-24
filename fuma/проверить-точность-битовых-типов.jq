# Значения 0, 1, 2, 3 обозначают 00, 01, 10, 11.
def states($m):
  [range(4) as $x | select(($m/pow(2;$x)|floor)%2==1) | $x];
def output($t): map(($t/pow(4;.)|floor)%4)|unique;
# Предикат задан маской. Оставляем состояния, допустимые по каждому признаку.
def hull($features):
  . as $s | reduce $features[] as $p ([0,1,2,3];
    states($p) as $yes |
    if ($s-$yes)==[] then .-(.-$yes)
    elif ($s-$yes)==$s then .-$yes else . end);
[range(16)|states(.)] as $sets |
[10,12] as $bits | ($bits+[6]) as $parity | [1,2,4,8] as $single |
[$sets[] | select(length>0 and .==hull($bits)) | . as $s |
 range(256) as $t | $s | output($t) |
 if .==hull($bits) then 0 elif .==hull($parity) then 1
 elif length==3 then 2 else error("Неожиданная форма") end] as $cases |
# Для каждой тройки определяем все одиночные признаки, способные отсечь четвёртый элемент.
[$sets[] | select(length==3) | . as $s |
 [range(16) as $p | select(($s|hull([$p]))==$s) | $p]] as $cuts |
if ($cases|group_by(.)|map(length))==[1876,284,144] and
   ($cuts|sort)==[[1,14],[2,13],[4,11],[7,8]] and
   all($sets[]; .==hull($single)) and
   ([0,3]|hull($bits))==[0,1,2,3] and ([0,3]|hull($parity))==[0,3]
then {independent:1876,additionalParity:284,remaining:144,cuts:$cuts}
else error("Нарушена граница точности") end
