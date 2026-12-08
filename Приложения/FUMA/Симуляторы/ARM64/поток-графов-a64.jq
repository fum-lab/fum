# Проверка прямого потока машинной функции. Индексы и смещения измеряются в словах.
def flowSuccessors($index; $length; $graph):
    if ."возврат" then []
    else
      ((if ."видПерехода" == "безусловный" then [] else [$index + 1] end)
        + (if has("смещениеПереходаСлов")
                     then [$index + ."смещениеПереходаСлов"] else [] end) | unique) as $targets
      | if any($targets[]; . <= $index or . >= $length)
        then error("Переход за пределы прямого потока графа " + $graph +
                   " из слова " + ($index | tostring) + " в " + ($targets | tojson))
        else $targets end
    end;

def definiteMerge($incoming):
    if . == null then $incoming
    else {
      known: (.known - (.known - $incoming.known)),
      results: (.results - (.results - $incoming.results)),
      mayAddress: ((.mayAddress + $incoming.mayAddress) | unique),
      mustAddress: (.mustAddress - (.mustAddress - $incoming.mustAddress))
    } end;

def checkLocalAddress($index; $wordCount; $graph; $pageOffset):
    if has("смещениеАдресаБайт") then
      ."смещениеАдресаБайт" as $offset
      | ($index * 4 + $offset) as $target
      | if $target < 0 or $target >= ($wordCount * 4) or ($target % 4) != 0
        then error("Адрес вне границ машинных слов графа " + $graph + " у слова " + ($index | tostring))
        else . end
    elif has("смещениеАдресаСтраниц") then
      if $pageOffset == null then error("ADRP без размещения машинного графа " + $graph) else . end
      | ((($pageOffset + $index * 4) / 4096 | floor) + ."смещениеАдресаСтраниц") as $targetPage
      | if $targetPage < 0 or $targetPage > (($pageOffset + ($wordCount - 1) * 4) / 4096 | floor)
        then error("Страница вне границ машинного графа " + $graph + " у слова " + ($index | tostring))
        else . end
    else . end;

def checkAddressReads($before; $graph; $index):
    . as $word
    | if ($word.reads - ($word.reads - $before.mayAddress)) != []
         and ($word."разностьАдресов" != true or ($word.reads - $before.mustAddress) != [])
      then error("Недопустимое чтение адреса в графе " + $graph + " у слова " + ($index | tostring))
      else . end;

def verifyGraphFlow($graph; $words; $abi; $effects; $pageOffset):
    if $pageOffset != null and ($pageOffset | type != "number" or . < 0 or . >= 4096 or . != floor or . % 4 != 0)
    then error("Неверное смещение функции внутри страницы образа") else . end
    | ($words | length) as $length
    | [range($length) as $index
       | ($words[$index] | ascii_downcase) as $word
       | ($effects[[$graph, $word] | tojson] // []) as $matches
       | if ($matches | length) != 1
         then error("Нужна единственная доступная форма слова " + $word + " графа " + $graph)
         else $matches[0] | checkLocalAddress($index; $length; $graph; $pageOffset) | . + {successors: flowSuccessors($index; $length; $graph)}
         end] as $instructions
    | reduce range($length) as $index (
        {states: {"0": {known: ($abi."аргументы" + [$abi."возврат", "PC", "xzr"]), results: [], mayAddress: [], mustAddress: []}},
         returns: []};
        .states[$index | tostring] as $before
        | if $before == null then .
          else
            ($instructions[$index] | checkAddressReads($before; $graph; $index)) as $instruction
            | ($instruction.reads - $before.known) as $missing
            | if ($missing | length) > 0
              then error("Чтение до определения в графе " + $graph +
                         " у слова " + ($index | tostring) + ": " + ($missing | join(", ")))
              else . end
            | (if $instruction | has("смещениеАдресаБайт") or has("смещениеАдресаСтраниц") then $instruction.writes else [] end) as $createdAddresses
            | {known: (($before.known + $instruction.writes) | unique),
               results: (($before.results + $instruction.writes) | unique),
               mayAddress: (($before.mayAddress - $instruction.writes + $createdAddresses) | unique),
               mustAddress: (($before.mustAddress - $instruction.writes + $createdAddresses) | unique)} as $after
            | if $instruction."возврат" then
                if ($abi."результат" - $after.results) != []
                then error("Возврат без записи результата в графе " + $graph +
                           " у слова " + ($index | tostring))
                elif ($abi."результат" - ($abi."результат" - $after.mayAddress)) != []
                then error("Возврат локального адреса из графа " + $graph + " у слова " + ($index | tostring))
                else .returns += [$index] end
              else
                reduce $instruction.successors[] as $target (.;
                  .states[$target | tostring] |= definiteMerge($after))
              end
          end)
    | if (.returns | length) == 0 then error("Нет достижимого возврата в графе " + $graph)
      else {"граф": $graph, "достижимыхСлов": (.states | length), "всегоСлов": $length,
            "возвраты": .returns}
           + (if $pageOffset == null then {} else {"смещениеВСтранице":$pageOffset} end)
      end;

def verifyGraphFlow($graph; $words; $abi; $effects):
    verifyGraphFlow($graph; $words; $abi; $effects; null);

def attachGraphFlows($translation):
    ."соглашениеГрафов" as $abi
    | ([."деталиФорм"[] | select(."условиеПрофиля" == true and has("ресурсыИнструкции"))
       | ."ресурсыИнструкции" as $resources | ."машинныеСловаГрафов"[]
       | . + {reads: (."регистрыЧтения" + $resources."состояниеЧтения"),
              writes: (."регистрыЗаписи" + $resources."состояниеЗаписи")}]
      | group_by([."граф", ."слово"]) | INDEX(.[]; [.[0]."граф", .[0]."слово"] | tojson)) as $effects
    | . + {"потокиГрафов": [$translation."машинныйКод"."графы"[]
         | verifyGraphFlow(."граф"; ."слова"; $abi; $effects; ."смещениеВСтранице")]};
