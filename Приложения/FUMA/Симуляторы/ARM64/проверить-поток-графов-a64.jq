include "поток-графов-a64";

def requireRejection($words; $abi; $effects; $expected):
    (try (verifyGraphFlow("ветви"; $words; $abi; $effects) | false)
     catch (type == "string" and startswith($expected)))
    | if . then true else error("Ожидался отказ: " + $expected) end;

{"аргументы":["x0","x1","x2"],"результат":["x0","x1"],"возврат":"x30"} as $abi
| [
    {word:"aa0003e8", reads:["x0"], writes:["x8"]},
    {word:"14000002", reads:["PC"], writes:["PC"], "смещениеПереходаСлов":2, "видПерехода":"безусловный"},
    {word:"d2800000", reads:[], writes:["x0"]},
    {word:"aa0103e8", reads:["x1"], writes:["x8"]},
    {word:"b4000040", reads:["x0","PC"], writes:["PC"], "смещениеПереходаСлов":2},
    {word:"54ffffe8", reads:["NZCV","PC"], writes:["PC"], "смещениеПереходаСлов":-1},
    {word:"aa0803e0", reads:["x8"], writes:["x0"]},
    {word:"d2800021", reads:[], writes:["x1"]},
    {word:"10000048", reads:["PC"], writes:["x8"], "смещениеАдресаБайт":8},
    {word:"10ffffe9", reads:["PC"], writes:["x9"], "смещениеАдресаБайт":-4},
    {word:"10000001", reads:["PC"], writes:["x1"], "смещениеАдресаБайт":0},
    {word:"10000008", reads:["PC"], writes:["x8"], "смещениеАдресаБайт":0},
    {word:"30000008", reads:["PC"], writes:["x8"], "смещениеАдресаБайт":1},
    {word:"b0000009", reads:["PC"], writes:["x9"], "смещениеАдресаСтраниц":1},
    {word:"f0ffffea", reads:["PC"], writes:["x10"], "смещениеАдресаСтраниц":-1},
    {word:"cb0a0120", reads:["x9","x10"], writes:["x0"], "разностьАдресов":true},
    {word:"cb090100", reads:["x8","x9"], writes:["x0"], "разностьАдресов":true},
    {word:"d65f03c0", reads:["x30"], writes:["PC"], "возврат":true}
  ] | INDEX(.[] | [.]; ["ветви", .[0].word] | tojson) as $effects
| ["b4000040","aa0103e8","aa0803e0","d2800021","d65f03c0"] as $merge
| (["aa0003e8"] + $merge) as $prepared
| verifyGraphFlow("ветви"; $prepared; $abi; $effects) as $good
| if $good."возвраты" == [5] and $good."достижимыхСлов" == 6 then true
  else error("Неверное объединение двух инициализированных путей") end
  and requireRejection($merge; $abi; $effects; "Чтение до определения")
  and requireRejection($prepared | .[1] = "54ffffe8"; $abi; $effects; "Переход за пределы")
  and requireRejection($prepared | .[4] = "d65f03c0"; $abi; $effects; "Возврат без записи результата")
  and requireRejection($prepared | .[:-1]; $abi; $effects; "Переход за пределы")
  and (verifyGraphFlow("ветви"; ["14000002","aa0803e0","d2800000","d2800021","d65f03c0"]; $abi; $effects)
       | ."достижимыхСлов" == 4 and ."возвраты" == [4])

  and (verifyGraphFlow("ветви"; ["10000048","10ffffe9","cb090100","d2800021","d65f03c0"]; $abi; $effects)
       | ."возвраты" == [4])
  and requireRejection(["10ffffe9","10000048","cb090100","d2800021","d65f03c0"]; $abi; $effects; "Адрес вне границ")
  and requireRejection(["30000008","d2800000","d2800021","d65f03c0"]; $abi; $effects; "Адрес вне границ")
  and requireRejection(["10000008","aa0803e0","d2800021","d65f03c0"]; $abi; $effects; "Недопустимое чтение адреса")
  and requireRejection(["d2800000","10000001","d65f03c0"]; $abi; $effects; "Возврат локального адреса")
  and requireRejection(["aa0003e8","10ffffe9","cb090100","d2800021","d65f03c0"]; $abi; $effects; "Недопустимое чтение адреса")
  and requireRejection(["10000008","b4000040","aa0103e8","10ffffe9","cb090100","d2800021","d65f03c0"];
       $abi; $effects; "Недопустимое чтение адреса")

  and (verifyGraphFlow("ветви"; ["d2800000","10000001","d2800021","d65f03c0"]; $abi; $effects)
       | ."возвраты" == [3])

  and (["b0000009","f0ffffea","cb0a0120","d2800021","d65f03c0"] as $paged
       | (verifyGraphFlow("ветви"; $paged; $abi; $effects; 4092)
          | ."возвраты" == [4] and ."смещениеВСтранице" == 4092)
       and (try (verifyGraphFlow("ветви"; $paged; $abi; $effects; 0) | false)
            catch startswith("Страница вне границ"))
       and (try (verifyGraphFlow("ветви"; $paged; $abi; $effects; 4092.5) | false)
            catch startswith("Неверное смещение функции"))
       and requireRejection($paged; $abi; $effects; "ADRP без размещения"))
