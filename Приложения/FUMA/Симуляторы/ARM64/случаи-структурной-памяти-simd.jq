include "кодировка-a64" {search:"./"};

[."формы"[]
 | select(."тип" == "Instruction.Instruction" and ."путь"[0:2] == ["A64","ldst"])
 | ."путь"[-1] as $name
 | select($name | test("^(LD|ST)[1-4]_asisdlse(_R|p_I)[1-4](_|$)"))
 | ($name | capture("^(?<op>[A-Z]+[0-9])_asisdlse(?<post>p?)_[RI](?<n>[1-4])")) as $kind
 | ($kind.n | tonumber) as $count
 | ($kind.post == "p") as $post
 | (encodedForm({"Q":"1","size":"00","Rn":"00011","Rt":"11110"}
                + if $post then {"Rm":"11111"} else {} end) | ."слово") as $word
 | [range(0;$count) as $register | [range(0;16) | $register*16 + .]] as $registers
 | {name:$name, word:$word,
    read:($kind.op | startswith("LD")),
    registerNumbers:[range(0;$count) | (.+30)%32],
    registers:$registers,
    memory:(if $kind.op | endswith("1") then [$registers[][]]
            else [range(0;16) as $lane | $registers[][$lane]] end),
    baseDelta:(if $post then 16*$count else 0 end)}]
| sort_by(.name)
| if length == 28 and (map(.word)|unique|length) == 28 then .
  else error("Неполный набор структурных доступов SIMD") end
