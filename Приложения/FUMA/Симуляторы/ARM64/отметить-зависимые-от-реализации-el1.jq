def key: [.["регистр"],.["операция"],.["именаКодировок"]]|@json;
INDEX($forms[0][];key) as $expected
| [.["деталиСистемныхДоступов"][] | select($expected[key]!=null) | key] as $seen
| if ($seen|sort)!=($expected|keys) or ($expected|length)!=4 then
    error("Неполный набор форм с поведением, зависящим от реализации")
  else .["деталиСистемныхДоступов"] |= map(
    $expected[key] as $expectedForm
    | if $expectedForm==null then .
      elif .["правилаПоEL"].EL1."ветвь"!=$expectedForm["ветвь"] or
           .["гостевоеИсполнение"]["уровень"]==1 or .["гостевойОтказ"]!=null
      then error("Изменился контракт формы, зависящей от реализации: " + key)
      else .["границаГостевогоПодтвержденияEL1"]={
        "основание":"поведение-зависит-от-реализации",
        "ветвь":$expectedForm["ветвь"],
        "охват":"отдельные-кодировки-проверяются-адресно"
      } end)
  end
