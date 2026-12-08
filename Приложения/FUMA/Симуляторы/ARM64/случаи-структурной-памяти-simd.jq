include "кодировка-a64" {search:"./"};

def wholeRegisterCases:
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
  else error("Неполный набор структурных доступов SIMD") end;

def singleElementCases:
    [."формы"[]
     | select(."тип" == "Instruction.Instruction" and ."путь"[0:2] == ["A64","ldst"])
     | ."путь"[-1] as $name
     | select($name | test("^(LD|ST)[1-4]R?_asisdlso(p)?_[BHSDR][1-4](_i([1-4][bhsd])?|_[1-4][bhsd])?$"))
     | ($name | capture("^(?<op>(LD|ST)(?<n>[1-4])R?)_asisdlso(?<post>p?)_(?<kind>[BHSDR])")) as $kind
     | ($kind.n | tonumber) as $count
     | ($kind.post == "p") as $post
     | {"B":{"S":"1","size":"11","bytes":1},"H":{"S":"1","size":"10","bytes":2},
        "S":{"S":"1","size":"00","bytes":4},"D":{"S":"0","size":"01","bytes":8},
        "R":{"S":"0","size":"01","bytes":2}}[$kind.kind] as $lane
     | $lane.bytes as $width
     | (encodedForm({"Q":"1","Rn":"00011","Rt":"11110"} + ($lane | del(.bytes))
           + if $post then {"Rm":"11111"} else {} end) | ."слово") as $word
     | [range($count) as $register | [range($width) | 16*$register+.]] as $elements
     | {name:$name,word:$word,read:($kind.op | startswith("LD")),
        registerNumbers:[range($count) | (.+30)%32],
        registers:($elements | map(if $kind.kind == "R" then . as $element | [range(16/$width) | $element[]]
                                   else [range(16-$width) | 255] + . end)),
        memory:[$elements[][]],baseDelta:(if $post then $count*$width else 0 end)}]
    | sort_by(.name)
    | if length == 72 and (map(.word)|unique|length) == 72 then .
      else error("Неполный набор поэлементных доступов SIMD") end;

if $ARGS.named.single == true then singleElementCases else wholeRegisterCases end
