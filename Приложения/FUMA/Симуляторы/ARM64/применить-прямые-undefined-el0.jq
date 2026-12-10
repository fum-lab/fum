def key: [.["регистр"],.["операция"],.["именаКодировок"] // [.["регистр"]]]|@json;
def annotate($receipt;$cases;$ec;$branch):
  INDEX($cases[];key) as $mapping
  | if ($receipt|del(.["образSHA256"],.["контрольSHA256"])) != {
      "уровеньОтказа":0,"уровеньОбработчика":1,"классИсключения":$ec,
      "слова":($cases|map(.["слово"])),"подменаОтклонена":true}
    or ($receipt["образSHA256"]==$receipt["контрольSHA256"])
    or any([$receipt["образSHA256"],$receipt["контрольSHA256"]][];type!="string" or (test("^[0-9a-f]{64}$")|not))
    or ([.["деталиСистемныхДоступов"][]|select($mapping[key]!=null)|key]|sort)!=($mapping|keys)
  then error("Неверная пакетная квитанция Undefined на EL0")
  else .["деталиСистемныхДоступов"] |= map(
    $mapping[key] as $entry
    | if $entry==null then .
      elif .["правилаПоEL"].EL0."ветвь"."имя"!=$branch or ($ec==24 and .["правилаПоEL"].EL0."перехват"."классИсключения"!=24) or .["гостевойОтказEL0"]!=null
        or (((.["гостевойОтказ"]["уровниОтказа"] // [.["гостевойОтказ"]["уровеньОтказа"]])|index(0))!=null)
      then error("Конфликт отказов EL0 " + key)
      else .["гостевойОтказEL0"]=($receipt|.["слова"]=[$entry["слово"]]) end)
  end;
if ($reads|length)==0 and ($writes|length)==0 and ($system|length)==0 and ($trap|length)==0 then .
else annotate($reads[0];$readCases[0];0;"Undefined") | annotate($writes[0];$writeCases[0];0;"Undefined") | annotate($system[0];$systemCases[0];0;"Undefined") | annotate($trap[0];$trapCases[0];24;"AArch64_SystemAccessTraptoEL1orEL2") end
