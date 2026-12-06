include "кодировка-a64";

def uint($n; $width):
    if $n < 0 or $n >= pow(2; $width) or $n != ($n | floor)
    then error("Поле вне диапазона: \($n), ширина \($width)")
    else [range($width - 1; -1; -1) | ($n / pow(2; .) | floor % 2 | tostring)] | join("")
    end;
def reg: if test("^x([0-9]|[12][0-9]|30)$") then .[1:] | tonumber else error("Ожидался регистр X: \(.)") end;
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
def instruction($labels; $pc):
    .[0] as $op | .[1:] as $args
    | if $op == "ret" and ($args|length) == 0 then ["RET_64R_branch_reg", {Rn:"11110"}]
      elif $op == "b.hi" and ($args|length) == 1 then
        (($labels[$args[0]] // error("Неизвестная метка: " + $args[0])) - $pc) as $offset
        | if $offset < -262144 or $offset >= 262144 then error("Дальний переход")
          else ["B_only_condbranch", {cond:"1000", imm19:uint(($offset + 524288) % 524288;19)}] end
      elif $op == "cmp" and ($args|length) == 2 then
        ["SUBS_64_addsub_shift", shifted(31; $args[0]|reg; $args[1]|reg)]
      elif ($op|IN("add","and","eor")) and ($args|length) == 3 then
        [{add:"ADD_64_addsub_shift", and:"AND_64_log_shift", eor:"EOR_64_log_shift"}[$op],
         shifted($args[0]|reg; $args[1]|reg; $args[2]|reg)]
      elif $op == "mul" and ($args|length) == 3 then
        ["MADD_64A_dp_3src", {Rd:uint($args[0]|reg;5), Rn:uint($args[1]|reg;5), Rm:uint($args[2]|reg;5), Ra:"11111"}]
      elif $op == "lsl" and ($args|length) == 3 then
        ($args[2]|imm) as $shift
        | ["UBFM_64M_bitfield", {Rd:uint($args[0]|reg;5), Rn:uint($args[1]|reg;5),
            immr:uint((64 - $shift) % 64;6), imms:uint(63 - $shift;6)}]
      elif ($op|IN("mov","movz")) and ($args|length) == 2 then
        ["MOVZ_64_movewide", wide($args[0]|reg; $args[1]|imm; 0)]
      elif $op == "movk" and ($args|length) == 4 and $args[2] == "lsl" then
        ["MOVK_64_movewide", wide($args[0]|reg; $args[1]|imm; $args[3]|imm)]
      else error("Неподдерживаемая инструкция графа: \(join(" "))") end;

."формы" | map(select(."тип" == "Instruction.Instruction")) | group_by(."путь"[-1])
| INDEX(.[]; .[0]."путь"[-1]) as $forms
| reduce ($assembly | split("\n")[] | sub("//.*$"; "") | gsub("^\\s+|\\s+$"; "") | select(length > 0)) as $line
    ({labels:{}, instructions:[]};
     if ($line|IN(".text",".p2align 2",".globl _fum_arithmetic")) and (.labels|length) == 0 then .
     elif ($line|test("^[A-Za-z_][A-Za-z0-9_]*:$")) then
        $line[:-1] as $label
        | if .labels|has($label) then error("Повтор метки: \($label)")
          else .labels[$label] = (.instructions|length) end
     elif .labels._fum_arithmetic == 0 then
        .instructions += [($line | gsub("[,\\s]+"; " ") | split(" "))]
     else error("Ожидалась метка _fum_arithmetic") end)
| if (.instructions|length) == 0 then error("Пустое тело графа") else . end
| .labels as $labels
| .instructions | to_entries[]
| .key as $pc | .value | instruction($labels; $pc) as [$form, $fields]
| $forms[$form] | if length == 1 then .[0] else error("Неоднозначная или отсутствующая форма: \($form)") end
| encodedForm($fields) | ."слово"
