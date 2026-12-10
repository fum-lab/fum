def key: [.["регистр"],.["операция"],.["именаКодировок"]]|@json;
($ARGS.named.level // "EL1") as $level | INDEX($forms[0][];key) as $expected
| [.["деталиСистемныхДоступов"][] | select($expected[key]!=null) | key] as $seen
| if ($seen|sort)!=($expected|keys) or ($expected|length)!=4 then
    error("Неполный набор форм с поведением, зависящим от реализации")
  else .["деталиСистемныхДоступов"] |= map(
    $expected[key] as $expectedForm
    | if $expectedForm==null then .
      elif .["правилаПоEL"][$level]."ветвь"!=$expectedForm["ветвь"] or
           .["гостевоеИсполнение"]["уровень"]==($level[2:]|tonumber) or (.["гостевойОтказ"]!=null or .["гостевойОтказEL0"]!=null or .["гостевоеИсполнениеEL0"]!=null)
      then error("Изменился контракт формы, зависящей от реализации: " + key)
      else .["границаГостевогоПодтверждения"+$level]={
        "основание":"поведение-зависит-от-реализации",
        "ветвь":$expectedForm["ветвь"],
        "охват":"отдельные-кодировки-проверяются-адресно"
      } end)
  end
