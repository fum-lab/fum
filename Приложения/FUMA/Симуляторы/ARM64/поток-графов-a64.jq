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
      results: (.results - (.results - $incoming.results))
    } end;

def verifyGraphFlow($graph; $words; $abi; $effects):
    ($words | length) as $length
    | [range($length) as $index
       | ($words[$index] | ascii_downcase) as $word
       | ($effects[[$graph, $word] | tojson] // []) as $matches
       | if ($matches | length) != 1
         then error("Нужна единственная доступная форма слова " + $word + " графа " + $graph)
         else $matches[0] | . + {successors: flowSuccessors($index; $length; $graph)}
         end] as $instructions
    | reduce range($length) as $index (
        {states: {"0": {known: ($abi."аргументы" + [$abi."возврат", "PC", "xzr"]), results: []}},
         returns: []};
        .states[$index | tostring] as $before
        | if $before == null then .
          else
            $instructions[$index] as $instruction
            | ($instruction.reads - $before.known) as $missing
            | if ($missing | length) > 0
              then error("Чтение до определения в графе " + $graph +
                         " у слова " + ($index | tostring) + ": " + ($missing | join(", ")))
              else . end
            | {known: (($before.known + $instruction.writes) | unique),
               results: (($before.results + $instruction.writes) | unique)} as $after
            | if $instruction."возврат" then
                if ($abi."результат" - $after.results) != []
                then error("Возврат без записи результата в графе " + $graph +
                           " у слова " + ($index | tostring))
                else .returns += [$index] end
              else
                reduce $instruction.successors[] as $target (.;
                  .states[$target | tostring] |= definiteMerge($after))
              end
          end)
    | if (.returns | length) == 0 then error("Нет достижимого возврата в графе " + $graph)
      else {"граф": $graph, "достижимыхСлов": (.states | length), "всегоСлов": $length,
            "возвраты": .returns}
      end;

def attachGraphFlows($translation):
    ."соглашениеГрафов" as $abi
    | ([."деталиФорм"[] | select(."условиеПрофиля" == true and has("ресурсыИнструкции"))
       | ."ресурсыИнструкции" as $resources | ."машинныеСловаГрафов"[]
       | . + {reads: (."регистрыЧтения" + $resources."состояниеЧтения"),
              writes: (."регистрыЗаписи" + $resources."состояниеЗаписи")}]
      | group_by([."граф", ."слово"]) | INDEX(.[]; [.[0]."граф", .[0]."слово"] | tojson)) as $effects
    | . + {"потокиГрафов": [$translation."машинныйКод"."графы"[]
         | verifyGraphFlow(."граф"; ."слова"; $abi; $effects)]};
