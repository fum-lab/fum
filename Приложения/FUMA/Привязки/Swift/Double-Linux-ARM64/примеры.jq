def sample($id; $op; $a; $b; $result):
  {id:$id, "операция":("Swift.Double." + $op + "(Double,Double)"),
   "аргументы":{"1":$a,"2":$b}, "результат":$result};
sample("sum"; "+"; "1.25"; "2.5"; "3.75"),
sample("difference"; "-"; "1.25"; "2.5"; "-1.25"),
sample("product"; "*"; "-1.25"; "2.5"; "-3.125"),
sample("quotient"; "/"; "1.25"; "-2.5"; "-0.5")
