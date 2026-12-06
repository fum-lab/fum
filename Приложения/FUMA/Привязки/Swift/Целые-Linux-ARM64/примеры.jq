# Границы заданы десятичными строками, включая числа вне точности JSON.
def widths:
  [{width:8, umax:"255", max:"127", min:"-128"},
   {width:16, umax:"65535", max:"32767", min:"-32768"},
   {width:32, umax:"4294967295", max:"2147483647", min:"-2147483648"},
   {width:64, umax:"18446744073709551615", max:"9223372036854775807", min:"-9223372036854775808"},
   {width:128, umax:"340282366920938463463374607431768211455",
    max:"170141183460469231731687303715884105727", min:"-170141183460469231731687303715884105728"}];
def caseFor($type; $op; $args; $result):
  {id:($type+"-"+$op), "операция":("Swift."+$type+"."+$op), "аргументы":$args, "результат":$result};
def assignment($type; $pair; $slot; $spec):
  (caseFor($type; ("|("+$pair+")"); {"1":$spec.left,"2":"0","сохранить":$slot}; (("@"+$slot)|tojson)) | .id = ($slot+"-начало")),
  (caseFor($type; ($spec.op+"("+$pair+") mutating"); {"1":("@"+$slot),"2":$spec.right}; "null") | .id = $slot),
  (caseFor($type; ("|("+$pair+")"); {"1":("@"+$slot),"2":"0"}; $spec.result) | .id = ($slot+"-итог"));
widths as $widths |
["Int","UInt"][] as $base | ($widths + [($widths[3] + {native:true})])[] as $w |
($base + (if $w.native then "" else ($w.width|tostring) end)) as $type |
($type + "," + $type) as $pair |
($base == "Int") as $signed |
caseFor($type; "bitWidth()"; {}; ($w.width|tostring)),
caseFor($type; "isSigned()"; {}; ($signed|tostring)),
caseFor($type; "zero()"; {}; "0"),
caseFor($type; ("&+("+$pair+")"); {"1":(if $signed then $w.max else $w.umax end),"2":"1"}; (if $signed then $w.min else "0" end)),
caseFor($type; ("&-("+$pair+")"); {"1":(if $signed then $w.min else "0" end),"2":"1"}; (if $signed then $w.max else $w.umax end)),
caseFor($type; ("&*("+$pair+")"); {"1":(if $signed then $w.min else $w.umax end),"2":"2"}; (if $signed then "0" else ($w.umax | sub("5$";"4")) end))
,
(({op:"!=", yes:["0","1"], no:["0","0"]},
 {op:"==", yes:["1","1"], no:["1","0"]},
 {op:"<",  yes:["0","1"], no:["1","0"]},
 {op:"<=", yes:["1","1"], no:["1","0"]},
 {op:">",  yes:["1","0"], no:["0","1"]},
 {op:">=", yes:["1","1"], no:["0","1"]}) as $compare |
(
  caseFor($type; ($compare.op+"("+$pair+")"); {"1":$compare.yes[0],"2":$compare.yes[1]}; "true") | .id += "-true"
),
(
  caseFor($type; ($compare.op+"("+$pair+")"); {"1":$compare.no[0],"2":$compare.no[1]}; "false") | .id += "-false"
))
,
caseFor($type; ("&("+$pair+")"); {"1":"10","2":"12"}; "8"),
caseFor($type; ("|("+$pair+")"); {"1":"10","2":"12"}; "14"),
caseFor($type; ("^("+$pair+")"); {"1":"10","2":"12"}; "6"),
caseFor($type; ("~("+$type+")"); {"1":"0"}; (if $signed then "-1" else $w.umax end))
,
caseFor($type; "min()"; {}; (if $signed then $w.min else "0" end)),
caseFor($type; "max()"; {}; (if $signed then $w.max else $w.umax end)),
caseFor($type; ("bitWidth("+$type+")"); {"1":"1"}; ($w.width|tostring)),
caseFor($type; ("&<<("+$pair+")"); {"1":"1","2":(($w.width+1)|tostring)}; "2"),
caseFor($type; ("&>>("+$pair+")"); {"1":(if $signed then "-2" else "32" end),"2":(($w.width+1)|tostring)}; (if $signed then "-1" else "16" end)),
caseFor($type; ("leadingZeroBitCount("+$type+")"); {"1":"0"}; ($w.width|tostring)),
(caseFor($type; ("leadingZeroBitCount("+$type+")"); {"1":"1"}; (($w.width-1)|tostring)) | .id += "-one"),
caseFor($type; ("trailingZeroBitCount("+$type+")"); {"1":"0"}; ($w.width|tostring)),
(caseFor($type; ("trailingZeroBitCount("+$type+")"); {"1":"8"}; "3") | .id += "-eight"),
caseFor($type; ("nonzeroBitCount("+$type+")"); {"1":"0"}; "0"),
(caseFor($type; ("nonzeroBitCount("+$type+")"); {"1":"5"}; "2") | .id += "-five")
,
(({"8":"1","16":"256","32":"16777216","64":"72057594037927936","128":"1329227995784915872903807060280344576"}[($w.width|tostring)]) as $swapped |
(
  ("byteSwapped("+$type+")", "bigEndian("+$type+")", "init(bigEndian:"+$type+")") as $op |
  caseFor($type; $op; {"1":"1"}; $swapped)
),
(
  ("littleEndian("+$type+")", "init(littleEndian:"+$type+")") as $op |
  caseFor($type; $op; {"1":"1"}; "1")
),
(caseFor($type; ("byteSwapped("+$type+")"); {"1":$swapped}; "1") | .id += "-reverse"),
((if $signed then "UInt" else "Int" end) +
  (if $w.native then "" else ($w.width|tostring) end)) as $other |
caseFor($type; ("init(bitPattern:"+$other+")"); {"1":(if $signed then $w.umax else $w.min end)};
  (if $signed then "-1" else ($w.min | ltrimstr("-")) end)),
caseFor($type; ("magnitude("+$type+")"); {"1":(if $signed then $w.min else $w.umax end)};
  (if $signed then ($w.min | ltrimstr("-")) else $w.umax end)),
caseFor($type; ("signum("+$type+")"); {"1":(if $signed then $w.min else $w.umax end)};
  (if $signed then "-1" else "1" end)),
(caseFor($type; ("signum("+$type+")"); {"1":"0"}; "0") | .id += "-zero"))
,
((
  {op:"adding", ordinary:"10", input:[(if $signed then $w.max else $w.umax end),"1"],
   overflow:(if $signed then $w.min else "0" end)},
  {op:"subtracting", ordinary:"4", input:[(if $signed then $w.min else "0" end),"1"],
   overflow:(if $signed then $w.max else $w.umax end)},
  {op:"multiplied", ordinary:"21", input:[(if $signed then $w.min else $w.umax end),"2"],
   overflow:(if $signed then "0" else ($w.umax | sub("5$";"4")) end)},
  {op:"divided", ordinary:"2", input:["7","0"], overflow:"7"},
  {op:"remainder", ordinary:"1", input:["7","0"], overflow:"7"}
) as $spec |
(
  {label:"обычный", input:["7","3"], result:$spec.ordinary, overflow:false},
  {label:"граница", input:$spec.input, result:$spec.overflow, overflow:true}
) as $example |
($type + "-" + $spec.op + "-" + $example.label) as $slot |
("((partialValue: " + $type + ", overflow: Bool))") as $tuple |
(
  {id:$slot, "операция":("Swift."+$type+"."+$spec.op+"ReportingOverflow("+$pair+")"),
   "аргументы":{"1":$example.input[0],"2":$example.input[1],"сохранить":$slot}, "результат":("@" + $slot | tojson)},
  {id:($slot+"-значение"), "операция":("FUMA.Tuple.partialValue"+$tuple),
   "аргументы":{"1":("@"+$slot)}, "результат":$example.result},
  {id:($slot+"-переполнение"), "операция":("FUMA.Tuple.overflow"+$tuple),
   "аргументы":{"1":("@"+$slot)}, "результат":($example.overflow|tostring)}
) | .["штатныйКортеж"] = true)
,
(
  ("Swift."+$type+".quotientAndRemainder("+$pair+")") as $op |
  ("((quotient: "+$type+", remainder: "+$type+"))") as $tuple |
  ($type+"-деление") as $slot |
  (
    {id:$slot, "операция":$op, "аргументы":{"1":(if $signed then "-7" else "7" end),"2":"3","сохранить":$slot},
     "результат":("@"+$slot|tojson)},
    {id:($slot+"-частное"), "операция":("FUMA.Tuple.quotient"+$tuple), "аргументы":{"1":("@"+$slot)},
     "результат":(if $signed then "-2" else "2" end)},
    {id:($slot+"-остаток"), "операция":("FUMA.Tuple.remainder"+$tuple), "аргументы":{"1":("@"+$slot)},
     "результат":(if $signed then "-1" else "1" end)},
    (
      ({label:"ноль", input:["7","0"], code:33},
       (if $signed then {label:"переполнение", input:[$w.min,"-1"], code:34} else empty end)) as $failure |
      ($slot+"-"+$failure.label) as $failed |
      {id:$failed, "операция":$op, "аргументы":{"1":$failure.input[0],"2":$failure.input[1],"сохранить":$failed},
       "ошибка":"ошибка-api","сбой":{"домен":"NSPOSIXErrorDomain","код":$failure.code}},
      {id:($failed+"-частное"), "операция":("FUMA.Tuple.quotient"+$tuple), "аргументы":{"1":("@"+$failed)},
       "ошибка":"неизвестная-ссылка"}
    )
  ) | .["штатныйКортеж"] = true
)
,
(
  ({op:"&=", left:"10", right:"12", result:"8"},
   {op:"|=", left:"10", right:"12", result:"14"},
   {op:"^=", left:"10", right:"12", result:"6"},
   {op:"&<<=", left:"1", right:(($w.width+1)|tostring), result:"2"},
   {op:"&>>=", left:(if $signed then "-2" else "32" end), right:(($w.width+1)|tostring),
    result:(if $signed then "-1" else "16" end)}) as $bit |
  ($type + "-бит-" + ({"&=":"и","|=":"или","^=":"исключающее","&<<=":"влево","&>>=":"вправо"}[$bit.op])) as $slot |
  assignment($type; $pair; $slot; $bit)
)
,
(
  ({name:"сложение", op:"&+=", left:(if $signed then $w.max else $w.umax end), right:"1",
    result:(if $signed then $w.min else "0" end)},
   {name:"вычитание", op:"&-=", left:(if $signed then $w.min else "0" end), right:"1",
    result:(if $signed then $w.max else $w.umax end)},
   {name:"умножение", op:"&*=", left:(if $signed then $w.min else $w.umax end), right:"2",
    result:(if $signed then "0" else ($w.umax | sub("5$";"4")) end)}) as $wrap |
  ($type + "-переполнение-" + $wrap.name) as $slot |
  assignment($type; $pair; $slot; $wrap)
)
,
(
  ("0", (if $signed then $w.min else $w.umax end)) as $value |
  caseFor($type; ("+("+$type+")"); {"1":$value}; $value) |
  .id += (if $value == "0" then "-ноль" else "-граница" end)
)
,
(
  ({op:"+", normal:"10", left:(if $signed then $w.max else $w.umax end), right:"1"},
   {op:"-", normal:"4", left:(if $signed then $w.min else "0" end), right:"1"},
   {op:"*", normal:"21", left:(if $signed then $w.min else $w.umax end), right:"2"}) as $checked |
  ($checked.op+"("+$pair+")") as $key |
  (caseFor($type; $key; {"1":"7","2":"3"}; $checked.normal) | .id += "-обычный"),
  (caseFor($type; $key; {"1":$checked.left,"2":$checked.right}; null) |
    .id += "-переполнение" | del(.["результат"]) |
    . + {"ошибка":"неверные-аргументы"})
)
,
(
  ({name:"частное", op:"/", normal:"2"}, {name:"остаток", op:"%", normal:"1"}) as $division |
  ($division.op+"("+$pair+")") as $key |
  ($type + "-деление-" + $division.name) as $slot |
  (caseFor($type; $key; {"1":"7","2":"3"}; $division.normal) | .id += "-обычный"),
  (
    ({name:"ноль", left:"7", right:"0"},
     (if $signed then {name:"переполнение", left:$w.min, right:"-1"} else empty end)) as $failure |
    (caseFor($type; $key; {"1":$failure.left,"2":$failure.right}; null) |
      .id += ("-"+$failure.name) | del(.["результат"]) | . + {"ошибка":"неверные-аргументы"})
  ),
  (assignment($type; $pair; $slot; {op:($division.op+"="), left:"7", right:"3", result:$division.normal})),
  (caseFor($type; ($division.op+"=("+$pair+") mutating"); {"1":("@"+$slot),"2":"0"}; null) |
    .id = ($slot+"-отказ") | del(.["результат"]) | . + {"ошибка":"неверные-аргументы"}),
  (caseFor($type; ("|("+$pair+")"); {"1":("@"+$slot),"2":"0"}; $division.normal) | .id = ($slot+"-после-отказа"))
)
,
(
  ({name:"сложение", op:"+=", normal:"10", left:(if $signed then $w.max else $w.umax end), right:"1"},
   {name:"вычитание", op:"-=", normal:"4", left:(if $signed then $w.min else "0" end), right:"1"},
   {name:"умножение", op:"*=", normal:"21", left:(if $signed then $w.min else $w.umax end), right:"2"}) as $checked |
  ($type + "-присваивание-" + $checked.name) as $slot |
  ($slot + "-граница") as $edge |
  assignment($type; $pair; $slot; {op:$checked.op, left:"7", right:"3", result:$checked.normal}),
  {id:($slot+"-освободить"), "операция":"освободить-значение", "аргументы":{"имя":$slot}, "результат":"true"},
  (caseFor($type; ("|("+$pair+")"); {"1":$checked.left,"2":"0","сохранить":$edge}; (("@"+$edge)|tojson)) | .id = $edge),
  (caseFor($type; ($checked.op+"("+$pair+") mutating"); {"1":("@"+$edge),"2":$checked.right}; null) |
    .id = ($edge+"-отказ") | del(.["результат"]) | . + {"ошибка":"неверные-аргументы"}),
  (caseFor($type; ("|("+$pair+")"); {"1":("@"+$edge),"2":"0"}; $checked.left) | .id = ($edge+"-после-отказа")),
  {id:($edge+"-освободить"), "операция":"освободить-значение", "аргументы":{"имя":$edge}, "результат":"true"}
)
,
(
  (if $signed then $w.min else $w.umax end) as $limit |
  caseFor($type; ("description("+$type+")"); {"1":$limit}; ($limit|tojson)),
  (caseFor($type; "init(String)"; {"1":($limit|tojson)}; $limit) | .id += "-граница"),
  (caseFor($type; "init(String)"; {"1":(($limit+"0")|tojson)}; "null") | .id += "-вне-диапазона"),
  (caseFor($type; "init(String)"; {"1":(" 1"|tojson)}; "null") | .id += "-пробел"),
  (caseFor($type; ("isMultiple("+$pair+")"); {"1":"12","2":"3"}; "true") | .id += "-кратно"),
  (caseFor($type; ("isMultiple("+$pair+")"); {"1":"13","2":"3"}; "false") | .id += "-не-кратно"),
  (caseFor($type; ("isMultiple("+$pair+")"); {"1":"0","2":"0"}; "true") | .id += "-два-нуля"),
  (caseFor($type; ("isMultiple("+$pair+")"); {"1":"1","2":"0"}; "false") | .id += "-делитель-ноль"),
  (if $signed then
    (caseFor($type; ("-("+$type+")"); {"1":"-1"}; "1") | .id += "-обычный"),
    (caseFor($type; ("-("+$type+")"); {"1":$w.min}; null) | .id += "-переполнение" |
      del(.["результат"]) | . + {"ошибка":"неверные-аргументы"}),
    (caseFor($type; ("isMultiple("+$pair+")"); {"1":$w.min,"2":"-1"}; "true") | .id += "-минимум")
   else empty end)
)
,
(
  ({name:"влево", op:"<<", left:"8", within:"16", outside:"0", negative:"4"},
   {name:"вправо", op:">>", left:(if $signed then "-8" else "8" end),
    within:(if $signed then "-4" else "4" end), outside:(if $signed then "-1" else "0" end), negative:"-16"}) as $shift |
  ($shift.op+"("+$pair+")") as $key |
  ($type + "-сдвиг-" + $shift.name) as $slot |
  (caseFor($type; $key; {"1":$shift.left,"2":"1"}; $shift.within) | .id += "-один"),
  (caseFor($type; $key; {"1":$shift.left,"2":($w.width|tostring)}; $shift.outside) | .id += "-ширина"),
  (caseFor($type; $key; {"1":$shift.left,"2":(if $signed then $w.max else $w.umax end)}; $shift.outside)
    | .id += "-максимум"),
  (if $signed then
    (caseFor($type; $key; {"1":$shift.left,"2":"-1"}; $shift.negative) | .id += "-отрицательный"),
    (caseFor($type; $key; {"1":$shift.left,"2":$w.min}; "0") | .id += "-минимум"),
    assignment($type; $pair; ($slot+"-минимум");
      {op:($shift.op+"="), left:$shift.left, right:$w.min, result:"0"}),
    {id:($slot+"-минимум-освободить"), "операция":"освободить-значение",
      "аргументы":{"имя":($slot+"-минимум")}, "результат":"true"}
   else empty end),
  assignment($type; $pair; $slot; {op:($shift.op+"="), left:$shift.left, right:($w.width|tostring), result:$shift.outside}),
  {id:($slot+"-освободить"), "операция":"освободить-значение", "аргументы":{"имя":$slot}, "результат":"true"}
)
