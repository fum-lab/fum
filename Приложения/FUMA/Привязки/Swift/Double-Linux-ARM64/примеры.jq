def sample($type; $id; $op; $a; $b; $result):
  {id:($type + "-" + $id), "операция":("Swift." + $type + "." + $op + "(" + $type + "," + $type + ")"),
   "аргументы":{"1":$a,"2":$b}, "результат":$result};
def unary($type; $id; $op; $value; $result):
  {id:($type + "-" + $id), "операция":("Swift." + $type + "." + $op + "(" + $type + ")"),
   "аргументы":{"1":$value}, "результат":$result};
([{type:"Double", smallest:"5e-324", large:"1e308"},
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
sample($type; "quotient"; "/"; "1.25"; "-2.5"; "-0.5"),
([{op:"==", results:["false","true","false"]},
  {op:"!=", results:["true","false","true"]},
  {op:"<",  results:["true","false","false"]},
  {op:"<=", results:["true","true","false"]},
  {op:">",  results:["false","false","true"]},
  {op:">=", results:["false","true","true"]}][] as $comparison |
 sample($type; ($comparison.op + "-less"); $comparison.op; "-1.25"; "2.5"; $comparison.results[0]),
 sample($type; ($comparison.op + "-zero"); $comparison.op; "-0"; "0"; $comparison.results[1]),
 sample($type; ($comparison.op + "-greater"); $comparison.op; "2.5"; "-1.25"; $comparison.results[2])),
unary($type; "finite"; "isFinite"; "1.25"; "true"),
unary($type; "normal"; "isNormal"; "1.25"; "true"),
unary($type; "normal-zero"; "isNormal"; "0"; "false"),
unary($type; "normal-smallest"; "isNormal"; $profile.smallest; "false"),
unary($type; "subnormal-smallest"; "isSubnormal"; $profile.smallest; "true"),
unary($type; "subnormal-zero"; "isSubnormal"; "0"; "false"),
unary($type; "zero-negative"; "isZero"; "-0"; "true"),
unary($type; "zero-nonzero"; "isZero"; "1.25"; "false"),
unary($type; "magnitude-negative"; "magnitude"; "-1.25"; "1.25"),
unary($type; "magnitude-negative-zero"; "magnitude"; "-0"; "0"),
unary($type; "sqrt-positive"; "squareRoot"; "2.25"; "1.5"),
(unary($type; "sqrt-negative"; "squareRoot"; "-1"; null) |
  del(.["результат"]) + {"ошибка":"недопустимый-результат"}),
unary($type; "sqrt-zero"; "squareRoot"; "0"; "0"),
unary($type; "rounded-positive-half"; "rounded"; "2.5"; "3"),
unary($type; "rounded-negative-half"; "rounded"; "-2.5"; "-3"),
unary($type; "rounded-fraction"; "rounded"; "2.25"; "2")),
([{mode:"awayFromZero",            results:["3","-3","4","-4","3"]},
  {mode:"down",                    results:["2","-3","3","-4","2"]},
  {mode:"toNearestOrAwayFromZero", results:["3","-3","4","-4","2"]},
  {mode:"toNearestOrEven",         results:["2","-2","4","-4","2"]},
  {mode:"towardZero",              results:["2","-2","3","-3","2"]},
  {mode:"up",                      results:["3","-2","4","-3","3"]}][] as $rule |
 {id:("rule-" + $rule.mode),
  "операция":("Swift.FloatingPointRoundingRule." + $rule.mode + "()"),
  "аргументы":{"сохранить":$rule.mode},
  "результат":(("@" + $rule.mode) | tojson)},
 (["Double","Float","Float16"][] as $type |
  ["2.5","-2.5","3.5","-3.5","2.25"] | to_entries[] as $input |
  {id:($type + "-round-" + $rule.mode + "-" + ($input.key | tostring)),
   "операция":("Swift." + $type + ".rounded(" + $type + ",FloatingPointRoundingRule)"),
   "аргументы":{"1":$input.value,"2":("@" + $rule.mode)},
   "результат":$rule.results[$input.key]}))
,
(["Double","Float","Float16"][] as $type |
 def step($id; $method; $args; $result):
   {id:($type + "-cell-" + $id), "операция":("Swift." + $type + "." + $method),
    "аргументы":$args, "результат":$result};
 def seed($slot; $value):
   ($type + "-" + $slot) as $name |
   step($slot + "-seed"; "+(" + $type + "," + $type + ")";
        {"1":$value,"2":"0","сохранить":$name}; (("@" + $name) | tojson));
 def ref($slot): "@" + $type + "-" + $slot;
 def change($slot; $id; $method):
   step($id; $method + "(" + $type + ") mutating"; {"1":ref($slot)}; "null");
 def read($slot; $id; $method; $result):
   step($id; $method + "(" + $type + ")"; {"1":ref($slot)}; $result);
 seed("default"; "2.5"), change("default"; "default-round"; "round"), read("default"; "default-read"; "magnitude"; "3"),
 seed("down"; "-2.25"),
 step("down-round"; "round(" + $type + ",FloatingPointRoundingRule) mutating"; {"1":ref("down"),"2":"@down"}; "null"),
 read("down"; "down-read"; "rounded"; "-3"),
 seed("zero"; "0"), change("zero"; "negate"; "negate"), read("zero"; "negative-zero"; "rounded"; "-0"),
 seed("root"; "2.25"), change("root"; "root"; "formSquareRoot"), read("root"; "root-read"; "magnitude"; "1.5"),
 seed("nan"; "-1"), change("nan"; "nan-root"; "formSquareRoot"), read("nan"; "nan-read"; "isNaN"; "true"),
 read("nan"; "nan-finite"; "isFinite"; "false"),
 (read("nan"; "nan-output"; "magnitude"; null) | del(.["результат"]) + {"ошибка":"недопустимый-результат"}))
