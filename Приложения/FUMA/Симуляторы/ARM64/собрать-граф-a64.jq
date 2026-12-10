include "кодировка-a64";

def uint($n; $width):
    if $n < 0 or $n >= pow(2; $width) or $n != ($n | floor)
    then error("Поле вне диапазона: \($n), ширина \($width)")
    else [range($width - 1; -1; -1) | ($n / pow(2; .) | floor % 2 | tostring)] | join("")
    end;
def reg: if test("^x([0-9]|[12][0-9]|30)$") then .[1:] | tonumber else error("Ожидался регистр X: \(.)") end;
def regOrZero: if . == "xzr" then 31 else reg end;
def imm:
    if test("^#[0-9]+$") then .[1:] | tonumber
    elif test("^#0x[0-9a-f]+$") then
        reduce (.[3:] | explode[]) as $digit (0; . * 16 + ("0123456789abcdef" | explode | index($digit)))
    else error("Ожидалась константа: \(.)") end;
def shifted($rd; $rn; $rm):
    {Rd:uint($rd;5), Rn:uint($rn;5), Rm:uint($rm;5), shift:"00", imm6:"000000"};
def wide($rd; $value; $shift):
    if $shift % 16 != 0 then error("Недопустимый сдвиг MOV")
    else {Rd:uint($rd;5), imm16:uint($value;16), hw:uint($shift / 16;2)} end;
def displacement($labels; $pc; $label; $width):
    (($labels[$label] // error("Неизвестная метка: " + $label)) - $pc) as $offset
    | pow(2; $width - 1) as $limit
    | if $offset < -$limit or $offset >= $limit then error("Дальний переход")
      else uint(($offset + 2 * $limit) % (2 * $limit); $width) end;
def localPCAddress($labels; $pc; $wordCount; $op; $args; $pageOffset):
    ($op | ascii_upcase) as $mnemonic
    | if ($args|length) != 2 then error($mnemonic + " требует регистр и локальную метку") else . end
    | ($labels[$args[1]] // error("Неизвестная метка: " + $args[1])) as $target
    | if $target >= $wordCount then error("Метка " + $mnemonic + " вне машинных слов графа: " + $args[1]) else . end
    | (if $op == "adr" then ($target - $pc) * 4
       elif $pageOffset == null then error("ADRP требует смещение функции внутри страницы образа")
       else ((($pageOffset + $target * 4) / 4096 | floor) - (($pageOffset + $pc * 4) / 4096 | floor))
       end) as $delta
    | if $delta < -1048576 or $delta >= 1048576 then error("Смещение " + $mnemonic + " вне знаковых 21 бита") else . end
    | (($delta + 2097152) % 2097152) as $encoded
    | [$mnemonic + "_only_pcreladdr", {Rd:uint($args[0]|reg;5),
                                     immhi:uint(($encoded/4|floor);19), immlo:uint($encoded%4;2)}];

def condition:
    . as $name
    | ["eq","ne","hs","lo","mi","pl","vs","vc","hi","ls","ge","lt","gt","le"] | index($name)
    // error("Неизвестное условие: " + $name);
def registers($args):
    {Rd:uint($args[0]|reg;5), Rn:uint($args[1]|reg;5), Rm:uint($args[2]|reg;5)};
def variableShiftInstruction($op; $args):
    if ($args|length) != 3 or
       any($args[]; test("^[xw](?:[0-9]|[12][0-9]|30|zr)$") | not) or
       ($args | map(.[0:1]) | unique | length) != 1
    then error("Переменный сдвиг требует три регистра одной ширины") else . end
    | (if $args[0][0:1] == "x" then "64" else "32" end) as $width
    | ($args | map(.[1:] | if . == "zr" then 31 else tonumber end | uint(.; 5))) as [$d,$n,$m]
    | [($op|ascii_upcase) + "_" + $width + "_dp_2src", {Rd:$d,Rn:$n,Rm:$m}];

def generalRegisterBits($prefix):
    if test("^" + $prefix + "(?:[0-9]|[12][0-9]|30|zr)$")
    then .[1:] | if . == "zr" then "11111" else uint(tonumber; 5) end
    else error("Ожидался регистр " + $prefix + ": " + .) end;

def conversionRegister:
    if test("^[wx]") then
        .[0:1] as $prefix | {width:(if $prefix=="w" then "32" else "64" end), bits:generalRegisterBits($prefix)}
    elif test("^[hsd]([0-9]|[12][0-9]|3[01])$") then
        {width:(.[0:1]|ascii_upcase),bits:uint(.[1:]|tonumber;5)}
    elif test("^v([0-9]|[12][0-9]|3[01])[.]d\\[1\\]$") then
        {width:"V",bits:uint(.[1:]|split(".")[0]|tonumber;5)}
    else error("Неверный регистр преобразования FP: " + .) end;

def floatIntegerInstruction($op; $args):
    if ($args|length)!=2 then error("Преобразование FP требует два регистра") else . end
    | ($args|map(conversionRegister)) as [$dst,$src]
    | (if $dst.width=="V" and $src.width=="64" then "V64I"
       elif $dst.width=="64" and $src.width=="V" then "64VX"
       else $dst.width+$src.width end) as $width
    | [($op|ascii_upcase) + "_" + $width + "_float2int", {Rd:$dst.bits,Rn:$src.bits}];

def vectorRegisters($args):
    ($args | map(capture("^v(?<n>[0-9]|[12][0-9]|3[01])[.](?<width>8b|16b|4h|8h|2s|4s|2d)$")
                   // error("Неверный векторный регистр SIMD-команды"))) as [$d,$n,$m]
    | if $d.width!=$n.width or $d.width!=$m.width then error("Разная ширина SIMD-регистров") else [$d,$n,$m] end;

def vectorRegisterFields($d; $n; $m):
    {Q:(if $d.width|IN("16b","8h","4s","2d") then "1" else "0" end),
     Rd:uint($d.n|tonumber;5), Rn:uint($n.n|tonumber;5), Rm:uint($m.n|tonumber;5)};

def vectorSize($width): {"b":"00","h":"01","s":"10","d":"11"}[$width[-1:]];

def vectorTableInstruction($op; $args):
    (($args | length) - 2) as $count
    | if $count < 1 or $count > 4 then error("TBL и TBX требуют таблицу из 1–4 регистров") else . end
    | vectorRegisters([$args[0],$args[0],$args[-1]]) as [$d,$ignored,$m]
    | if ($d.width|IN("8b","16b")|not) then error("TBL и TBX требуют байтовую ширину") else . end
    | ($args[1:-1] | map(capture("^v(?<n>[0-9]|[12][0-9]|3[01])[.]16b$")
         // error("Регистр таблицы TBL или TBX должен иметь ширину 16B") | .n | tonumber)) as $table
    | if $table != [range($count) | ($table[0]+.)%32]
      then error("Регистры таблицы TBL или TBX должны идти подряд") else . end
    | ($count|tostring) as $length
    | [($op|ascii_upcase)+"_asimdtbl_L"+$length+"_"+$length,
       vectorRegisterFields($d; {n:$table[0]}; $m) + {len:uint($count-1;2)}];

def vectorUnaryInstruction($op; $args):
    if ($args|length)!=2 then error("Унарная команда SIMD требует два регистра") else . end
    | vectorRegisters([$args[0],$args[1],$args[1]]) as [$d,$n,$unused]
    | (if $op=="mvn" then "not" else $op end) as $name
    | {rev16:8,rev32:16,rev64:32,not:8,cnt:8,rbit:8,cls:32,clz:32}[$name] as $limit
    | ({"b":8,"h":16,"s":32,"d":64}[$d.width[-1:]]) as $bits
    | if $bits>$limit then error("Недопустимый размер элемента для " + $op) else . end
    | [($name|ascii_upcase)+"_asimdmisc_R",
       (vectorRegisterFields($d; $n; $n) | del(.Rm))
       + {size:(if $name=="rbit" then "01" else vectorSize($d.width) end)}];

def vectorWidthChangeInstruction($op; $args):
    ($op|endswith("2")) as $upper
    | ($op|rtrimstr("2")) as $name
    | ($name=="shll") as $widen
    | if ($args|length)!=(if $widen then 3 else 2 end)
      then error("Неверное число операндов преобразования SIMD") else . end
    | ($args[:2] | map(capture("^v(?<n>[0-9]|[12][0-9]|3[01])[.](?<count>[0-9]+)(?<kind>[bhsd])$")
         // error("Неверный векторный регистр преобразования SIMD"))) as [$d,$n]
    | ({"b":8,"h":16,"s":32,"d":64}) as $bits
    | (if $widen then [$n,$d] else [$d,$n] end) as [$small,$large]
    | $bits[$small.kind] as $width
    | if $width>=64 or $bits[$large.kind]!=2*$width or
         ($large.count|tonumber)*$bits[$large.kind]!=128 or
         ($small.count|tonumber)*$width!=(if $upper then 128 else 64 end) or
         ($widen and ($args[2]|imm)!=$width)
      then error("Недопустимый размер или сдвиг преобразования SIMD") else . end
    | [($name|ascii_upcase)+"_asimdmisc_"+(if $widen then "S" else "N" end),
       {Q:(if $upper then "1" else "0" end),size:vectorSize($small.kind),
        Rd:uint($d.n|tonumber;5),Rn:uint($n.n|tonumber;5)}];

def vectorSignedUnaryInstruction($op; $args):
    ($op|startswith("cm")) as $compare
    | if $compare then
        if ($args|length)!=3 or ($args[2]|imm)!=0
        then error("Векторное сравнение с непосредственным операндом требует нуль") else . end
      elif ($args|length)!=2 then error("Векторная операция требует два регистра") else . end
    | vectorRegisters([$args[0],$args[1],$args[1]]) as [$d,$n,$unused]
    | [($op|ascii_upcase)+"_asimdmisc_"+(if $compare then "Z" else "R" end),
       (vectorRegisterFields($d; $n; $n) | del(.Rm)) + {size:vectorSize($d.width)}];

def vectorPairAccumulateInstruction($op; $args):
    if ($args|length)!=2 then error("Попарное сложение SIMD требует два регистра") else . end
    | ($args | map(capture("^v(?<n>[0-9]|[12][0-9]|3[01])[.](?<width>8b|16b|4h|8h|2s|4s|1d|2d)$")
         // error("Неверный векторный регистр попарного сложения SIMD"))) as [$d,$n]
    | {"8b":"4h","16b":"8h","4h":"2s","8h":"4s","2s":"1d","4s":"2d"}[$n.width] as $expected
    | if $expected==null or $d.width!=$expected then error("Недопустимые размеры попарного сложения SIMD") else . end
    | [($op|ascii_upcase)+"_asimdmisc_P",
       {Q:(if $n.width|IN("16b","8h","4s") then "1" else "0" end),size:vectorSize($n.width),
        Rd:uint($d.n|tonumber;5),Rn:uint($n.n|tonumber;5)}];

def vectorReduceInstruction($op; $args):
    if ($args|length)!=2 then error("Свёртка SIMD требует скаляр и вектор") else . end
    | ($args[0]|capture("^(?<kind>[bhsd])(?<n>[0-9]|[12][0-9]|3[01])$")
         // error("Неверный скалярный регистр свёртки SIMD")) as $d
    | vectorRegisters([$args[1],$args[1],$args[1]]) as [$n,$unused1,$unused2]
    | (if $op|endswith("lv") then {"b":"h","h":"s","s":"d"}[$n.width[-1:]] else $n.width[-1:] end) as $kind
    | if ($n.width|IN("8b","16b","4h","8h","4s")|not) or $d.kind!=$kind
      then error("Недопустимый размер результата или входа свёртки SIMD") else . end
    | [($op|ascii_upcase)+"_asimdall_only",
       {Q:(if $n.width|IN("16b","8h","4s") then "1" else "0" end),size:vectorSize($n.width),
        Rd:uint($d.n|tonumber;5),Rn:uint($n.n|tonumber;5)}];

def vectorFPReduceInstruction($op; $args):
    if ($args|length)!=2 then error("Вещественная свёртка SIMD требует скаляр и вектор") else . end
    | ($args[0]|capture("^(?<kind>[hs])(?<n>[0-9]|[12][0-9]|3[01])$")
         // error("Неверный скалярный регистр вещественной свёртки SIMD")) as $d
    | vectorRegisters([$args[1],$args[1],$args[1]]) as [$n,$unused1,$unused2]
    | if ($n.width|IN("4h","8h","4s")|not) or $d.kind!=$n.width[-1:]
      then error("Недопустимый размер вещественной свёртки SIMD") else . end
    | ($d.kind=="h") as $half
    | [($op|ascii_upcase)+"_asimdall_only_"+(if $half then "H" else "SD" end),
       ({Q:(if $n.width=="4h" then "0" else "1" end),Rd:uint($d.n|tonumber;5),Rn:uint($n.n|tonumber;5)}
         + if $half then {} else {sz:"0"} end)];

def scalarFPRegister:
    capture("^(?<kind>[hsd])(?<n>[0-9]|[12][0-9]|3[01])$")
    // error("Неверный скалярный вещественный регистр");

def scalarFPBinaryInstruction($op; $args):
    if ($args|length)!=3 then error("Скалярная вещественная операция требует три регистра") else . end
    | ($args | map(scalarFPRegister)) as [$d,$n,$m]
    | if $d.kind!=$n.kind or $d.kind!=$m.kind
      then error("Разная ширина скалярных вещественных регистров") else . end
    | [($op|ascii_upcase)+"_"+($d.kind|ascii_upcase)+"_floatdp2",
       {Rd:uint($d.n|tonumber;5),Rn:uint($n.n|tonumber;5),Rm:uint($m.n|tonumber;5)}];

def scalarFPFusedInstruction($op; $args):
    if ($args|length)!=4 then error("Слитая вещественная операция требует четыре регистра") else . end
    | ($args | map(scalarFPRegister)) as [$d,$n,$m,$a]
    | if $d.kind!=$n.kind or $d.kind!=$m.kind or $d.kind!=$a.kind
      then error("Разная ширина скалярных вещественных регистров") else . end
    | [($op|ascii_upcase)+"_"+($d.kind|ascii_upcase)+"_floatdp3",
       {Rd:uint($d.n|tonumber;5),Rn:uint($n.n|tonumber;5),Rm:uint($m.n|tonumber;5),Ra:uint($a.n|tonumber;5)}];

def scalarScaledFPInstruction($op; $args):
    ($op|IN("scvtf","ucvtf")) as $toFP
    | (if $toFP then $args[0] else $args[1] end | scalarFPRegister) as $fp
    | (if $toFP then $args[1] else $args[0] end) as $gp
    | ($gp[0:1]) as $prefix
    | ({"w":32,"x":64}[$prefix] // error("Ожидался целый регистр W или X")) as $width
    | ($gp|generalRegisterBits($prefix)) as $integer
    | ($args[2]|imm) as $shift
    | if $shift<1 or $shift>$width then error("Недопустимый масштаб вещественного преобразования") else . end
    | ($fp.kind|ascii_upcase) as $kind
    | ($width|tostring) as $size
    | ($op|ascii_upcase) as $name
    | ($fp.n|tonumber|uint(.;5)) as $floating
    | [($name+"_"+(if $toFP then $kind+$size else $size+$kind end)+"_float2fix"),
       {scale:uint(64-$shift;6)}
        + (if $toFP then {Rd:$floating,Rn:$integer} else {Rd:$integer,Rn:$floating} end)];

def scalarFPCondition:
    if .=="al" then 14 elif .=="nv" then 15 else condition end;

def scalarFPComparison($op; $args):
    ($op|IN("fccmp","fccmpe")) as $conditional
    | if ($args|length)!=(if $conditional then 4 else 2 end)
      then error("Неверное число операндов вещественного сравнения") else . end
    | ($args[0]|scalarFPRegister) as $n
    | (($conditional|not) and ($args[1]|IN("#0.0","#0"))) as $zero
    | (if $zero then {kind:$n.kind,n:"0"} else ($args[1]|scalarFPRegister) end) as $m
    | if $n.kind!=$m.kind then error("Разная ширина скалярных вещественных регистров") else . end
    | (if $zero then "Z" else "" end) as $suffix
    | [($op|ascii_upcase)+"_"+($n.kind|ascii_upcase)+$suffix+(if $conditional then "_floatccmp" else "_floatcmp" end),
       ({Rn:uint($n.n|tonumber;5)}
        + (if $zero then {} else {Rm:uint($m.n|tonumber;5)} end)
        + (if $conditional then {nzcv:uint($args[2]|imm;4),cond:uint($args[3]|scalarFPCondition;4)} else {} end))];

def scalarFPSelect($args):
    if ($args|length)!=4 then error("FCSEL требует три регистра и условие") else . end
    | ($args[0:3]|map(scalarFPRegister)) as [$d,$n,$m]
    | if $d.kind!=$n.kind or $d.kind!=$m.kind
      then error("Разная ширина скалярных вещественных регистров") else . end
    | ["FCSEL_"+($d.kind|ascii_upcase)+"_floatsel",
       {Rd:uint($d.n|tonumber;5),Rn:uint($n.n|tonumber;5),Rm:uint($m.n|tonumber;5),
        cond:uint($args[3]|scalarFPCondition;4)}];

def scalarFPUnaryInstruction($op; $args):
    if ($args|length)!=2 then error("Скалярная вещественная операция требует два регистра") else . end
    | ($args | map(scalarFPRegister)) as [$d,$n]
    | (if $op=="fcvt" then
        if $d.kind==$n.kind then error("FCVT требует разную ширину регистров") else $d.kind+$n.kind end
      elif $d.kind!=$n.kind then error("Разная ширина скалярных вещественных регистров")
      elif ($op|test("^frint(32|64)[xz]$")) and $d.kind=="h"
      then error("FRINT32/64 требует FP32 или FP64")
      else $d.kind end) as $variant
    | [($op|ascii_upcase)+"_"+($variant|ascii_upcase)+"_floatdp1",
       {Rd:uint($d.n|tonumber;5),Rn:uint($n.n|tonumber;5)}];

def vectorPermuteInstruction($op; $args):
    if ($args|length)!=(if $op=="ext" then 4 else 3 end)
    then error("Неверное число операндов перестановки SIMD") else . end
    | vectorRegisters($args[:3]) as [$d,$n,$m]
    | vectorRegisterFields($d; $n; $m) as $registers
    | if $op=="ext" then
        ($args[3] | imm) as $offset
        | if ($d.width|IN("8b","16b")|not) or $offset>=($d.width[:-1]|tonumber)
          then error("Недопустимый размер или смещение EXT")
          else ["EXT_asimdext_only",$registers + {imm4:uint($offset;4)}] end
      else [($op|ascii_upcase)+"_asimdperm_only",$registers + {size:vectorSize($d.width)}] end;

def vectorSameInstruction($op; $args):
    if ($args|length)!=3 then error("SIMD-команда требует три регистра") else . end
    | vectorRegisters($args) as [$d,$n,$m]
    | ($op|IN("add","sub","sqadd","sqsub","uqadd","uqsub","smax","smin","umax","umin","cmgt","cmge","cmhi","cmhs","cmeq","cmtst","sshl","srshl","sqshl","sqrshl","ushl","urshl","uqshl","uqrshl","mul","mla","mls","pmul","sabd","uabd","saba","uaba","sqdmulh","sqrdmulh","shadd","srhadd","shsub","uhadd","urhadd","uhsub","smaxp","sminp","umaxp","uminp","addp")) as $arithmetic
    | if ($arithmetic|not) and ($d.width|IN("8b","16b")|not)
      then error("Логическая SIMD-команда требует 8B или 16B") else . end
    | if ($op|IN("smax","smin","umax","umin")) and $d.width=="2d"
      then error("Минимум и максимум SIMD требуют 8-, 16- или 32-битные элементы") else . end
    | if ($op|IN("mul","mla","mls","pmul","sabd","uabd","saba","uaba","sqdmulh","sqrdmulh")) and
         ($d.width=="2d" or ($op=="pmul" and ($d.width|endswith("b")|not)) or
          (($op|IN("sqdmulh","sqrdmulh")) and ($d.width|endswith("b"))))
      then error("Недопустимый размер элемента для " + $op) else . end
    | if ($op|IN("shadd","srhadd","shsub","uhadd","urhadd","uhsub","smaxp","sminp","umaxp","uminp")) and $d.width=="2d"
      then error("Недопустимый размер элемента для " + $op) else . end
    | [($op|ascii_upcase) + "_asimdsame_only",
       (vectorRegisterFields($d; $n; $m)
        + if $arithmetic then {size:vectorSize($d.width)} else {} end)];

def extractInstruction($args):
    if ($args | length) != 4 then error("EXTR требует три регистра и смещение") else . end
    | (if $args[0] | startswith("x") then "x" else "w" end) as $prefix
    | (if $prefix == "x" then 6 else 5 end) as $bits
    | uint($args[3] | imm; $bits) as $offset
    | [(if $prefix == "x" then "EXTR_64_extract" else "EXTR_32_extract" end),
       {Rd:($args[0] | generalRegisterBits($prefix)),
        Rn:($args[1] | generalRegisterBits($prefix)),
        Rm:($args[2] | generalRegisterBits($prefix)),
        imms:(if $bits == 5 then "0" + $offset else $offset end)}];

def crcInstruction($op; $args):
    if ($args | length) != 3 then error("CRC требует три регистра") else . end
    | ($op | endswith("x")) as $wide
    | [($op | ascii_upcase) + (if $wide then "_64C_dp_2src" else "_32C_dp_2src" end),
       {Rd:($args[0] | generalRegisterBits("w")), Rn:($args[1] | generalRegisterBits("w")),
        Rm:($args[2] | generalRegisterBits(if $wide then "x" else "w" end))}];

def flagManipulationInstruction($op; $args):
    if $op == "rmif" then
        if ($args | length) != 3 then error("RMIF требует регистр, смещение и маску") else . end
        | ["RMIF_only_rmif", {Rn:($args[0] | generalRegisterBits("x")),
           imm6:uint($args[1] | imm; 6), mask:uint($args[2] | imm; 4)}]
    else
        if ($args | length) != 1 then error("SETF требует один регистр W") else . end
        | [($op | ascii_upcase) + "_only_setf", {Rn:($args[0] | generalRegisterBits("w"))}]
    end;

def baseRegisterBits:
    if . == "sp" then "11111" else uint(reg; 5) end;

def pointerAuthenticationInstruction($op; $args):
    ($op | ascii_upcase) as $mnemonic
    | if $op == "pacga" then
        if ($args | length) != 3 then error("PACGA требует три регистра") else . end
        | ["PACGA_64P_dp_2src", {Rd:($args[0] | generalRegisterBits("x")),
           Rn:($args[1] | generalRegisterBits("x")), Rm:($args[2] | baseRegisterBits)}]
      elif ($op | test("^(pac|aut)[id][ab]$")) then
        if ($args | length) != 2 then error($mnemonic + " требует адрес и модификатор") else . end
        | [$mnemonic + "_64P_dp_1src", {Rd:($args[0] | generalRegisterBits("x")), Rn:($args[1] | baseRegisterBits)}]
      else
        if ($args | length) != 1 then error($mnemonic + " требует один регистр X") else . end
        | [$mnemonic + "_64Z_dp_1src", {Rd:($args[0] | generalRegisterBits("x"))}]
      end;

def orderedMemoryInstruction($op; $args):
    ($op | ascii_upcase) as $mnemonic
    | if ($args | length) != 2 or ($args[1] | test("^\\[[^\\[\\]]+\\]$") | not)
      then error($mnemonic + " требует регистр данных и адрес без смещения") else . end
    | (($op | test("[bh]$") | not) and ($args[0] | startswith("x"))) as $wide
    | ($mnemonic + (if $op | startswith("ld") then "_LR" else "_SL" end)
       + (if $wide then "64" else "32" end) + "_ldstord") as $form
    | [$form, {Rt:($args[0] | generalRegisterBits(if $wide then "x" else "w" end)),
               Rn:($args[1][1:-1] | baseRegisterBits)}];

def atomicMemoryInstruction($op; $args):
    ($op | ascii_upcase) as $mnemonic
    | if ($args | length) != 3 or ($args[2] | test("^\\[[^\\[\\]]+\\]$") | not)
      then error($mnemonic + " требует два регистра данных и адрес без смещения") else . end
    | (($op | test("[bh]$") | not) and ($args[0] | startswith("x"))) as $wide
    | (if $wide then "x" else "w" end) as $prefix
    | (if $op|startswith("cas") then if $wide then "_C64_comswap" else "_C32_comswap" end
       elif $wide then "_64_memop" else "_32_memop" end) as $suffix
    | [$mnemonic + $suffix,
       {Rs:($args[0] | generalRegisterBits($prefix)), Rt:($args[1] | generalRegisterBits($prefix)),
        Rn:($args[2][1:-1] | baseRegisterBits)}];

def registerPairBits($prefix):
    map(generalRegisterBits($prefix)) as [$first,$second]
    | if ($first | endswith("0")) and $second == ($first[0:4] + "1")
      then $first else error("CASP требует чётное начало и смежный второй регистр") end;

def compareSwapPairInstruction($op; $args):
    ($op | ascii_upcase) as $mnemonic
    | if ($args | length) != 5 or ($args[4] | test("^\\[[^\\[\\]]+\\]$") | not)
      then error($mnemonic + " требует две пары регистров и адрес без смещения") else . end
    | ($args[0] | startswith("x")) as $wide
    | (if $wide then "x" else "w" end) as $prefix
    | [$mnemonic + (if $wide then "_CP64_comswappr" else "_CP32_comswappr" end),
       {Rs:($args[0:2] | registerPairBits($prefix)), Rt:($args[2:4] | registerPairBits($prefix)),
        Rn:($args[4][1:-1] | baseRegisterBits)}];

def exclusiveMemoryInstruction($op; $args):
    ($op | ascii_upcase) as $mnemonic
    | ($op | startswith("st")) as $store
    | (if $store then 1 else 0 end) as $data
    | if ($args | length) != ($data + 2) or
         ($args[$data + 1] | test("^\\[[^\\[\\]]+\\]$") | not)
      then error($mnemonic + " требует регистры и адрес без смещения") else . end
    | (($op | test("[bh]$") | not) and ($args[$data] | startswith("x"))) as $wide
    | ($args[$data] | generalRegisterBits(if $wide then "x" else "w" end)) as $rt
    | ($args[$data + 1][1:-1] | baseRegisterBits) as $rn
    | (if $store then
        ($args[0] | generalRegisterBits("w")) as $rs
        | if $rs == $rt or ($rn != "11111" and $rs == $rn)
          then error($mnemonic + " требует непересекающийся регистр статуса")
          else {Rs:$rs} end
       else {} end) as $status
    | [$mnemonic + (if $store then "_SR" else "_LR" end) +
        (if $wide then "64" else "32" end) + "_ldstexclr",
       {Rt:$rt,Rn:$rn} + $status];

def exclusivePairInstruction($op; $args):
    ($op | ascii_upcase) as $mnemonic
    | ($op | startswith("st")) as $store
    | (if $store then 1 else 0 end) as $data
    | if ($args | length) != ($data + 3) or
         ($args[$data + 2] | test("^\\[[^\\[\\]]+\\]$") | not)
      then error($mnemonic + " требует два регистра данных и адрес без смещения") else . end
    | ($args[$data] | startswith("x")) as $wide
    | (if $wide then "x" else "w" end) as $prefix
    | ($args[$data:$data + 2] | map(generalRegisterBits($prefix))) as [$rt,$rt2]
    | ($args[$data + 2][1:-1] | baseRegisterBits) as $rn
    | (if $store then
        ($args[0] | generalRegisterBits("w")) as $rs
        | if $rs == $rt or $rs == $rt2 or ($rn != "11111" and $rs == $rn)
          then error($mnemonic + " требует непересекающийся регистр статуса")
          else {Rs:$rs} end
       elif $rt == $rt2 then error($mnemonic + " требует разные регистры назначения")
       else {} end) as $status
    | [$mnemonic + (if $store then "_SP" else "_LP" end) +
        (if $wide then "64" else "32" end) + "_ldstexclp",
       {Rt:$rt,Rt2:$rt2,Rn:$rn} + $status];

def signedMemoryImmediate:
    if startswith("#-") then ("#" + .[2:] | imm | -.) else imm end;

def simdRegisterMemory($op; $args):
    if ($args|length)|IN(2,3)|not then error("Неверное число операндов памяти SIMD") else . end
    | ($args[0]|capture("^(?<kind>[bhsdq])(?<n>[0-9]|[12][0-9]|3[01])$")
        // error("Неверный регистр данных SIMD")) as $rt
    | {"b":0,"h":1,"s":2,"d":3,"q":4}[$rt.kind] as $shift
    | ($args[1]|capture("^\\[(?<base>[^,\\[\\] ]+)(?:, *(?<index>[^,\\[\\] ]+)(?:, *(?<extend>uxtw|sxtw|sxtx|lsl)(?: +(?<shift>#[0-9]+))?)?)?\\](?<pre>!?)$")
       // error("Неверный адрес памяти SIMD")) as $address
    | ($op|IN("ldur","stur")) as $unscaled
    | (($address.index // "")|test("^[wx]")) as $registerOffset
    | (if $registerOffset then "regoff"
       elif $unscaled then "unscaled"
       elif ($args|length)==3 then "immpost"
       elif $address.pre=="!" then "immpre"
       else "pos" end) as $family
    | if ($args|length)==3 and ($family!="immpost" or $address.index!=null or $address.pre=="!")
         or $address.pre=="!" and ($family!="immpre" or $address.index==null)
         or $unscaled and $registerOffset
         or $address.extend!=null and ($registerOffset|not)
      then error("Несовместимые признаки адреса памяти SIMD") else . end
    | (if $registerOffset then
         ($address.index[0:1]) as $prefix
         | ($address.extend // "lsl") as $extend
         | ({lsl:["x","011"],uxtw:["w","010"],sxtw:["w","110"],sxtx:["x","111"]}[$extend]) as [$required,$option]
         | (($address.shift // "#0")|imm) as $amount
         | if $required!=$prefix or ($amount!=0 and $amount!=$shift)
           then error("Неверное расширение или сдвиг индекса SIMD") else . end
         | {Rm:($address.index|generalRegisterBits($prefix)),option:$option,
            S:(if $address.shift!=null and $amount==$shift then "1" else "0" end)}
       else
         (($args[2] // $address.index // "#0")|signedMemoryImmediate) as $offset
         | if $family=="pos" then
             (pow(2;$shift)) as $bytes
             | if $offset<0 or $offset%$bytes!=0 then error("Смещение SIMD должно быть неотрицательным и кратным размеру") else . end
             | {imm12:uint($offset/$bytes;12)}
           elif $offset < -256 or $offset > 255 then error("Смещение SIMD вне знаковых 9 бит")
           else {imm9:uint(($offset+512)%512;9)} end
       end) as $offsetFields
    | ($rt.kind|ascii_upcase) as $kind
    | (if $kind=="B" and $family=="regoff" and $offsetFields.option=="011" then "BL" else $kind end) as $variant
    | [($op|ascii_upcase)+"_"+$variant+"_ldst_"+$family,
       {Rn:($address.base|baseRegisterBits),Rt:uint($rt.n|tonumber;5)}+$offsetFields];

def rcpcUnscaledInstruction($op; $args):
    ($op | ascii_upcase) as $mnemonic
    | if ($args|length)!=2 then error($mnemonic + " требует регистр данных и адрес") else . end
    | "^\\[(?<base>[^,\\[\\] ]+)(?:, *(?<offset>#-?(?:[0-9]+|0x[0-9a-f]+)))?\\]$" as $syntax
    | if ($args[1]|test($syntax)|not)
      then error($mnemonic + " требует адрес с необязательным знаковым смещением") else . end
    | ($args[1] | capture($syntax)) as $address
    | (($address.offset // "#0") | if startswith("#-") then ("#" + .[2:] | imm | -.) else imm end) as $offset
    | if $offset < -256 or $offset > 255 then error($mnemonic + " требует смещение от −256 до 255") else . end
    | (if ($op|IN("ldapurb","ldapurh","stlurb","stlurh")) then "w"
       elif $op=="ldapursw" or ($args[0]|startswith("x")) then "x" else "w" end) as $prefix
    | [$mnemonic + (if $prefix=="x" then "_64" else "_32" end) + "_ldapstl_unscaled",
       {Rn:($address.base|baseRegisterBits), Rt:($args[0]|generalRegisterBits($prefix)),
        imm9:uint(($offset + 512) % 512;9)}];

def instruction($labels; $pc; $wordCount; $pageOffset):
    .[0] as $op | .[1:] as $args
    | if $op == "ret" and ($args|length) == 0 then ["RET_64R_branch_reg", {Rn:"11110"}]
      elif ($op | IN("adr","adrp")) then localPCAddress($labels; $pc; $wordCount; $op; $args; $pageOffset)
      elif ($op|startswith("b.")) and ($args|length) == 1 then
        ["B_only_condbranch", {cond:uint($op[2:]|condition;4), imm19:displacement($labels;$pc;$args[0];19)}]
      elif ($op|IN("cbz","cbnz")) and ($args|length) == 2 then
        [($op|ascii_upcase) + "_64_compbranch", {Rt:uint($args[0]|reg;5), imm19:displacement($labels;$pc;$args[1];19)}]
      elif $op == "tbnz" and ($args|length) == 3 then
        ($args[1]|imm) as $bit
        | ["TBNZ_only_testbranch", {Rt:uint($args[0]|reg;5), b5:uint(($bit/32|floor);1),
            b40:uint($bit%32;5), imm14:displacement($labels;$pc;$args[2];14)}]
      elif $op == "cmp" and ($args|length) == 2 and ($args[1]|startswith("#")) then
        ["SUBS_64S_addsub_imm", {Rd:"11111", Rn:uint($args[0]|reg;5), imm12:uint($args[1]|imm;12), sh:"0"}]
      elif $op == "cmp" and ($args|length) == 2 then
        ["SUBS_64_addsub_shift", shifted(31; $args[0]|reg; $args[1]|reg)]
      elif (($args[0] // "")|startswith("v")) and
        (($op|IN("abs","neg","sqabs","sqneg","suqadd","usqadd")) or
         (($op|IN("cmgt","cmge","cmeq","cmle","cmlt")) and
          (($args[2] // "")|startswith("#"))))
        then vectorSignedUnaryInstruction($op; $args)
      elif ($op|IN("saddlp","uaddlp","sadalp","uadalp")) then vectorPairAccumulateInstruction($op; $args)
      elif ($op|IN("and","bic","orr","orn","eor","bsl","bit","bif","add","sub","sqadd","sqsub","uqadd","uqsub","smax","smin","umax","umin","cmgt","cmge","cmhi","cmhs","cmeq","cmtst","sshl","srshl","sqshl","sqrshl","ushl","urshl","uqshl","uqrshl","mul","mla","mls","pmul","sabd","uabd","saba","uaba","sqdmulh","sqrdmulh","shadd","srhadd","shsub","uhadd","urhadd","uhsub","smaxp","sminp","umaxp","uminp","addp")) and ($args[0]|startswith("v"))
        then vectorSameInstruction($op; $args)
      elif ($op|IN("uzp1","uzp2","trn1","trn2","zip1","zip2","ext"))
        then vectorPermuteInstruction($op; $args)
      elif ($op|IN("tbl","tbx")) then vectorTableInstruction($op; $args)
      elif ($op|IN("addv","saddlv","uaddlv","smaxv","sminv","umaxv","uminv")) then vectorReduceInstruction($op; $args)
      elif ($op|IN("fcmp","fcmpe","fccmp","fccmpe")) then scalarFPComparison($op; $args)
      elif $op=="fcsel" then scalarFPSelect($args)
      elif ($op|IN("fmadd","fmsub","fnmadd","fnmsub")) then scalarFPFusedInstruction($op; $args)
      elif ($op|IN("fmul","fdiv","fadd","fsub","fmax","fmin","fmaxnm","fminnm","fnmul")) then scalarFPBinaryInstruction($op; $args)
      elif ($op|IN("fmaxv","fminv","fmaxnmv","fminnmv")) then vectorFPReduceInstruction($op; $args)
      elif ($op|test("^(xtn|sqxtn|sqxtun|uqxtn|shll)2?$")) and ($args[0]|startswith("v"))
        then vectorWidthChangeInstruction($op; $args)
      elif ($op|IN("rev16","rev32","rev64","cnt","rbit","not","mvn","cls","clz")) and ($args[0]|startswith("v"))
        then vectorUnaryInstruction($op; $args)
      elif ($op|IN("add","sub")) and ($args|length) == 3 and ($args[2]|startswith("#")) then
        [($op|ascii_upcase) + "_64_addsub_imm",
         {Rd:uint($args[0]|reg;5), Rn:uint($args[1]|reg;5), imm12:uint($args[2]|imm;12), sh:"0"}]
      elif ($op|IN("add","sub","and","eor","orr")) and ($args|length) == 3 then
        [{add:"ADD_64_addsub_shift", sub:"SUB_64_addsub_shift",
          and:"AND_64_log_shift", eor:"EOR_64_log_shift", orr:"ORR_64_log_shift"}[$op],
         shifted($args[0]|reg; $args[1]|reg; $args[2]|reg)]
      elif $op == "neg" and ($args|length) == 2 then
        ["SUB_64_addsub_shift", shifted($args[0]|reg; 31; $args[1]|reg)]
      elif ($op|IN("lslv","lsrv","asrv","rorv")) then variableShiftInstruction($op; $args)
      elif $op == "extr" then extractInstruction($args)
      elif ($op|IN("crc32b","crc32h","crc32w","crc32x","crc32cb","crc32ch","crc32cw","crc32cx"))
        then crcInstruction($op; $args)
      elif ($op|test("^(pacga|(pac|aut)[id]z?[ab]|xpac[id])$")) then pointerAuthenticationInstruction($op; $args)
      elif ($op|IN("ldr","str","ldur","stur")) and (($args[0] // "")|test("^[bhsdq][0-9]+$"))
        then simdRegisterMemory($op; $args)
      elif ($op|test("^(ldapur(s[bhw]|[bh])?|stlur[bh]?)$")) then rcpcUnscaledInstruction($op; $args)
      elif ($op|test("^(ldl?ar|stl?lr)[bh]?$")) then orderedMemoryInstruction($op; $args)
      elif ($op|IN("ldxp","ldaxp","stxp","stlxp")) then exclusivePairInstruction($op; $args)
      elif ($op|test("^(ldaxr|ldxr|stlxr|stxr)[bh]?$")) then exclusiveMemoryInstruction($op; $args)
      elif $op == "clrex" and ($args|length) <= 1 then
        ["CLREX_BN_barriers", {CRm:(if ($args|length) == 0 then "1111" else uint($args[0]|imm;4) end)}]
      elif ($op|test("^(fabs|fneg|fsqrt|fcvt|frint([npmzaxi]|(32|64)[xz]))$"))
          or ($op=="fmov" and ($args|length)==2 and all($args[]; test("^[hsd][0-9]+$")))
        then scalarFPUnaryInstruction($op; $args)
      elif ($op|IN("scvtf","ucvtf","fcvtzs","fcvtzu")) and ($args|length)==3
        then scalarScaledFPInstruction($op; $args)
      elif ($op|test("^(fcvt[amnpz][su]|[su]cvtf|fjcvtzs|fmov)$")) then floatIntegerInstruction($op; $args)
      elif ($op|test("^(cas|swp|ldadd|ldclr|ldeor|ldset|ldsmax|ldsmin|ldumax|ldumin)(a|al|l)?[bh]?$")) then atomicMemoryInstruction($op; $args)
      elif ($op|test("^casp(a|al|l)?$")) then compareSwapPairInstruction($op; $args)
      elif ($op|IN("rmif","setf8","setf16")) then flagManipulationInstruction($op; $args)
      elif ($op|IN("sdiv","udiv")) and ($args|length) == 3 then
        [($op|ascii_upcase) + "_64_dp_2src", registers($args)]
      elif $op == "mul" and ($args|length) == 3 then
        ["MADD_64A_dp_3src", registers($args) + {Ra:"11111"}]
      elif ($op|IN("madd","msub")) and ($args|length) == 4 then
        [($op|ascii_upcase) + "_64A_dp_3src", registers($args) + {Ra:uint($args[3]|reg;5)}]
      elif ($op|IN("csel","csinc")) and ($args|length) == 4 then
        [($op|ascii_upcase) + "_64_condsel",
         {Rd:uint($args[0]|regOrZero;5), Rn:uint($args[1]|regOrZero;5),
          Rm:uint($args[2]|regOrZero;5), cond:uint($args[3]|condition;4)}]
      elif $op == "cset" and ($args|length) == 2 then
        ($args[1]|condition) as $cond
        | ["CSINC_64_condsel", {Rd:uint($args[0]|reg;5), Rn:"11111", Rm:"11111",
            cond:uint(if $cond % 2 == 0 then $cond + 1 else $cond - 1 end;4)}]
      elif $op == "mov" and ($args|length) == 2 and ($args[1]|startswith("x")) then
        ["ORR_64_log_shift", shifted($args[0]|reg; 31; $args[1]|reg)]
      elif $op == "lsl" and ($args|length) == 3 then
        ($args[2]|imm) as $shift
        | ["UBFM_64M_bitfield", {Rd:uint($args[0]|reg;5), Rn:uint($args[1]|reg;5),
            immr:uint((64 - $shift) % 64;6), imms:uint(63 - $shift;6)}]
      elif ($op|IN("mov","movz")) and ($args|length) == 2 then
        ["MOVZ_64_movewide", wide($args[0]|reg; $args[1]|imm; 0)]
      elif $op == "movk" and ($args|length) == 3 and ($args[2]|startswith("lsl ")) then
        ["MOVK_64_movewide", wide($args[0]|reg; $args[1]|imm; $args[2][4:]|imm)]
      else error("Неподдерживаемая инструкция графа: \(join(" "))") end;

def registerOperands($operation):
    ($operation[0]) as $op | $operation[1:] as $args
    | if (($op | IN("add","sub","mul")) and ($args|length)==3
          or ($op | IN("madd","msub")) and ($args|length)==4)
         and all($args[]; test("^x([0-9]|[12][0-9]|30)$"))
      then [$args[] | reg]
      else [] end;

def branchField($labelIDs; $operation):
    ($operation[0]) as $op
    | if $op | startswith("b.") then {name:"imm19", target:$labelIDs[$operation[1]]}
      elif $op | IN("cbz","cbnz") then {name:"imm19", target:$labelIDs[$operation[2]]}
      elif $op == "tbnz" then {name:"imm14", target:$labelIDs[$operation[3]]}
      else null end;

."источник" as $source
| ."формы" | map(select(."тип" == "Instruction.Instruction")) | group_by(."путь"[-1])
| INDEX(.[]; .[0]."путь"[-1]) as $forms
| if ($program | length) != 1 or ($program[0] | type) != "array"
  then error("Нужен массив инструкций ARM64") else . end
| reduce $program[0][] as $row
    ({labels:{}, instructions:[]};
     if ($row|type) != "object" then error("Нужна запись инструкции ARM64")
     elif ($row|keys) == ["метка"] and ($row."метка" | type == "string" and test("^[A-Za-z_][A-Za-z0-9_]*$")) then
        $row."метка" as $label
        | if .labels|has($label) then error("Повтор метки: \($label)")
          else .labels[$label] = (.instructions|length) end
     elif ($row|keys) == ["операнды","операция"] and ($row."операция"|type) == "string"
          and ($row."операнды" | type == "array" and all(.[]; type == "string")) then
        .instructions += [([$row."операция"] + $row."операнды")]
     else error("Некорректная запись инструкции ARM64") end)
| if (.instructions|length) == 0 then error("Пустое тело графа") else . end
| $ARGS.named.pageOffset as $pageOffset
| if $pageOffset == null or ($pageOffset | type == "number" and . >= 0 and . < 4096 and . == floor and . % 4 == 0)
     then . else error("Неверное смещение функции внутри страницы образа") end
| .labels as $labels
| ($labels | keys | to_entries | map({key:.value, value:(.key+1)}) | from_entries) as $labelIDs
| .instructions | length as $wordCount | to_entries[]
| .key as $pc | .value as $operation
| $operation | instruction($labels; $pc; $wordCount; $pageOffset) as [$form, $fields]
| $forms[$form] | if length == 1 then .[0] else error("Неоднозначная или отсутствующая форма: \($form)") end
| if $ARGS.named.fieldRecipe == true then
    ($labels | to_entries[] | select(.value == $pc) | {label:$labelIDs[.key]}),
    fieldRecipe($fields; branchField($labelIDs; $operation); registerOperands($operation))
  else
    encodedForm($fields)
    | if $ARGS.named.provenance == true then
        . + {"смещениеВФункции":($pc * 4), "операция":$operation[0],
             "операнды":$operation[1:], "источник":$source}
      else ."слово" end
  end
