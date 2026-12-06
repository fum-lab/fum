def formKey: [."тип", ."путь"] | @json;
def wordKey($graph; $word): [$graph, $word] | @json;
def guestWords:
    [."исполнениеГрафовVZ"[]?
        | ."граф" as $graph
        | (."уровеньВычисления" // ."уровни"[-1]) as $level
        | ."слова"[]
        | {"ключ": wordKey($graph; .), "уровень": $level}]
    | group_by(."ключ")
    | map({key: .[0]."ключ", value: [.[]."уровень" | numbers] | unique})
    | from_entries;

def profileStatus:
    if ."условиеПрофиля" == true then "условие-подтверждено"
    elif ."условиеПрофиля" == false then "условие-исключено"
    else "условие-не-определено"
    end;

def formCoverage($guest):
    [."машинныеСловаГрафов"[]?
        | select(."кодировкаСверена" == true)
        | wordKey(."граф"; ."слово") as $key
        | select($guest | has($key))
        | $guest[$key]] as $executed
    | {
        "профиль": profileStatus,
        "исполнение": (
            if ($executed | length) > 0 then "слово-сверено-в-графе-гостя"
            elif (."свидетельства" | length) > 0 then "адресное-свидетельство"
            elif (."машинныеСловаГрафов" // [] | length) > 0 then "слово-получено-при-трансляции"
            else "нет-свидетельства-исполнения"
            end),
        "уровниИсполнения": ([$executed[][], (."свидетельства"[]."уровень" | numbers)] | unique),
        "уровниОтказа": ([."свидетельстваОтказа"[]."уровень" | numbers] | unique)
      };

."деталиФорм" as $forms
| if ($forms | type) != "array" or ($forms | length) != ."формы"."всего"
     or ($forms | map(formKey) | unique | length) != ($forms | length)
     or any($forms[]; (has("условиеПрофиля") | not)
         or (."условиеПрофиля" | IN(true, false, null) | not)
         or (."свидетельства" | type) != "array" or (."свидетельстваОтказа" | type) != "array")
  then error("Состав отчёта форм ARM64 не совпадает с инвентарём")
  else guestWords as $guest
     | ."деталиФорм" |= map(. + {"границаПодтверждения": formCoverage($guest)})
     | ."границыПодтвержденияФорм" = (
          [."деталиФорм"[]."границаПодтверждения"]
          | group_by([."профиль", ."исполнение"])
          | map({"профиль": .[0]."профиль", "исполнение": .[0]."исполнение", "форм": length}))
  end
