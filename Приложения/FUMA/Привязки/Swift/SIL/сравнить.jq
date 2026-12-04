# На входе два словаря результатов Swift и список исключённых объявлений.
def accepted:
  with_entries(select(.value."исход"."статус" == "проверено")
    | .value |= { "вызов", "граф", "специализация", "зависимости" });
def family:
  if contains("be equivalent") then "равенство типов"
  elif contains("requires that") and contains("conform to") then "соответствие протоколу"
  elif contains("integer vector types do not support checked arithmetic") then "арифметика целых векторов"
  elif contains("operator") and contains("cannot be applied") then "операнды"
  elif contains("is unavailable") then "недоступность"
  else "прочее" end;
def groups:
  [to_entries[] | select(.value."исход"."статус" == "отклонено")
    | {key, reason:(.value."исход"."причина" | family)}]
  | group_by(.reason) | map({"признак":.[0].reason,"число":length,"пример":(map(.key)|min)})
  | sort_by(-."число", ."признак");
if length != 3 then error("Нужны ровно три документа") else . end
| .[0] as $a | .[1] as $b | .[2] as $drops
| if (all($a[], $b[];
    (."вызов"|type=="string" and length>0) and
    (."исход" | (."статус"=="проверено" and ."причина"==null) or
                 (."статус"=="отклонено" and (."причина"|type=="string" and length>0)))) | not)
  then error("Неполный или неизвестный исход") else . end
| if ($a|accepted) != ($b|accepted) or ($a|accepted|length)==0
  then error("Изменились принятые ключи или выражения") else . end
| if ($drops|type) != "array" or (all($drops[];
    . as $item | ($a|has($item."ключ")) and
    ([."объявление",."слева",."справа"]|all(type=="string" and length>0)) and
    (if has("протокол") then
       if ."протокол" == "s:SF" and ."справа" == "FloatingPoint"
       then (."слева"|test("^U?Int(8|16|32|64|128)?$"))
       elif ."протокол" == "s:s17FixedWidthIntegerP" and ."справа" == "FixedWidthInteger"
       then (."слева"|IN("Float16","Float","Double"))
       elif ."протокол" == "s:Sy" and ."справа" == "StringProtocol"
       then (."слева"|IN("Bool","Double","Int","UInt8")) and
            (."объявление"|startswith("s:STsSy7ElementRpzrlE6joined9separatorS2S_tF::SYNTHESIZED::"))
       elif ."протокол" == "s:s20LazySequenceProtocolP" and ."справа" == "LazySequenceProtocol"
       then (."слева"|test("^(Array|ArraySlice|ContiguousArray)<")) and
            ."объявление" == "s:s20LazySequenceProtocolPs8ElementsQzRszrlE8elementsxvp::SYNTHESIZED::s:s5SliceV"
       elif ."протокол" == "s:SL" and ."справа" == "Comparable"
       then ."слева" == "Bool" and
            (."объявление"|test("^s:(s3(min|max)yxx_xtSLRzlF$|STsSL7ElementRpzrlE(3(min|max)ABSgyF|6sortedSayABGyF)::SYNTHESIZED::|SMsSkRzSL7ElementSTRpzrlE4sortyyF::SYNTHESIZED::)"))
       else false end
     else ."слева" != ."справа" end)) | not)
  then error("Нет основания для отсева") else . end
| (INDEX($drops[]; ."ключ")) as $index
| if any($b|keys[]; . as $k | ($a|has($k)|not)) or
     any($a|keys[]; . as $k | ($b|has($k)|not) and ($index|has($k)|not))
  then error("Разница ключей не объяснена отсевом") else . end
| { "было":($a|length), "стало":($b|length), "принято":($b|accepted|length),
    "снятоОбъявлений":($drops|length), "затронутоКлючей":($index|length),
    "снятоКлючей":(($a|length)-($b|length)),
    "осталисьСДругимОбъявлением":([$index|keys[] as $k | select($b|has($k)) | $k]|length),
    "отказыДо":($a|groups), "отказыПосле":($b|groups) }
