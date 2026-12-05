def sample($type; $id; $op; $a; $b; $result):
  {id:($type + "-" + $id), "операция":("Swift." + $type + "." + $op + "(" + $type + "," + $type + ")"),
   "аргументы":{"1":$a,"2":$b}, "результат":$result};
[{type:"Double", smallest:"5e-324", large:"1e308"},
 {type:"Float", smallest:"1e-45", large:"3e38"},
 {type:"Float16", smallest:"5.960464477539063e-8", large:"65504"}][] as $profile |
$profile.type as $type |
sample($type; "sum"; "+"; "1.25"; "2.5"; "3.75"),
sample($type; "difference"; "-"; "1.25"; "2.5"; "-1.25"),
sample($type; "product"; "*"; "-1.25"; "2.5"; "-3.125"),
sample($type; "negative-zero"; "/"; "0"; "-2"; "-0"),
sample($type; "underflow"; "/"; $profile.smallest; "2"; "0"),
(if $type == "Double" then sample($type; "subnormal"; "/"; "1e-323"; "2"; "5e-324") else empty end),
([sample($type; "infinity"; "/"; "1"; "0"; null),
  sample($type; "nan"; "/"; "0"; "0"; null),
  sample($type; "overflow"; "*"; $profile.large; "2"; null)][] |
  del(.["результат"]) + {"ошибка":"недопустимый-результат"}),
sample($type; "quotient"; "/"; "1.25"; "-2.5"; "-0.5")
