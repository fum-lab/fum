def operand:
    if . == "а" then "%rdi"
    elif . == "б" then "%rsi"
    elif . == "в" then "%rdx"
    elif . == "узел" then "%r8"
    else error("Неизвестный операнд x86-64") end;

def instruction:
    if . == "сложить" then "addq"
    elif . == "вычесть" then "subq"
    elif . == "умножить" then "imulq"
    else error("Неподдерживаемая операция x86-64") end;

def expression:
    if type == "string" then ["    movq \(operand), %rax"]
    elif type == "array" and length == 3 then
        . as [$operation, $left, $right] |
        ["    movq \($left | operand), %rax",
         "    \($operation | instruction) \($right | operand), %rax",
         "    jo .Linvalid"]
    else error("Неподдерживаемое выражение x86-64") end;

if ."ветви" != [null, null] or ."квадрат" != false then
    error("Профиль x86-64 поддерживает арифметику без ветвей")
else
    [".text"] +
    ([ "%rdi", "%rsi", "%rdx" ] | map([
        "    cmpq $-1000000, \(.)", "    jl .Linvalid",
        "    cmpq $1000000, \(.)", "    jg .Linvalid"]) | add) +
    (."узел" | expression) + ["    movq %rax, %r8"] +
    (."результат" | expression) +
    ["    movl $1, %edx", "    ret", ".Linvalid:", "    xorl %eax, %eax",
     "    xorl %edx, %edx", "    ret"] | join("\n")
end
