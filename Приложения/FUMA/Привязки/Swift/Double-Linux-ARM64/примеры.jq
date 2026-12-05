def sample($id; $op; $a; $b; $result):
  {id:$id, "операция":("Swift.Double." + $op + "(Double,Double)"),
   "аргументы":{"1":$a,"2":$b}, "результат":$result};
sample("sum"; "+"; "1.25"; "2.5"; "3.75"),
sample("difference"; "-"; "1.25"; "2.5"; "-1.25"),
sample("product"; "*"; "-1.25"; "2.5"; "-3.125"),
sample("negative-zero"; "/"; "0"; "-2"; "-0"),
sample("underflow"; "/"; "5e-324"; "2"; "0"),
sample("subnormal"; "/"; "1e-323"; "2"; "5e-324"),
([sample("infinity"; "/"; "1"; "0"; null),
  sample("nan"; "/"; "0"; "0"; null),
  sample("overflow"; "*"; "1e308"; "2"; null)][] |
  del(.["результат"]) + {"ошибка":"недопустимый-результат"}),
sample("quotient"; "/"; "1.25"; "-2.5"; "-0.5")
