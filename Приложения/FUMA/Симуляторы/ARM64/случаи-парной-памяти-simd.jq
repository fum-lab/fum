include "кодировка-a64" {search:"./"};

[."формы"[]
 | select(."тип" == "Instruction.Instruction" and ."путь"[0:2] == ["A64","ldst"])
 | ."путь"[-1] as $name
 | select($name | test("^(LD|ST)(P_[SDQ]_ldstpair_(off|post|pre)|NP_[SDQ]_ldstnapair_offs)$"))
 | ($name | capture("^(?<op>[A-Z]+)_(?<r>[SDQ])_ldst(na)?pair_(?<mode>[a-z]+)$")) as $kind
 | {"S":4,"D":8,"Q":16}[$kind.r] as $width
 | (encodedForm({"imm7":"0000010","Rt2":"11111","Rn":"00011","Rt":"11110"}) | ."слово") as $word
 | [range(2) as $register | [range($width) | .+16*$register]] as $data
 | {name:$name,word:$word,read:($kind.op | startswith("LD")),registerNumbers:[30,31],
    registers:($data | map(. + [range(16-$width) | 0])),
    memory:[$data[][]],
    baseStart:(if $kind.mode == "post" then 0 else -2*$width end),
    baseDelta:(if $kind.mode | IN("pre","post") then 2*$width else 0 end)}]
| sort_by(.name)
| if length == 24 and (map(.word)|unique|length) == 24 then .
  else error("Неполный набор парных доступов SIMD") end
