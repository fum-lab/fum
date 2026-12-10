def key: [.["регистр"],.["операция"],.["именаКодировок"]]|@json;
if ($actual|length)==0 then . else
$actual[0] as $receipt | INDEX($positions[0][];key) as $mapping
| if ($actual|length)!=1 or ($mapping|length)!=17 or
     ($receipt|del(.["образSHA256"],.["контролиSHA256"])) != {
       "сценарий":"--vz-таймерное-состояние-el1","уровень":1,
       "слова":([$positions[0][]["слова"][]]|unique),"таймерыВосстановлены":true}
     or ($receipt["контролиSHA256"]|length)!=4
     or ([$receipt["образSHA256"],$receipt["контролиSHA256"][]]|unique|length)!=5
     or any([$receipt["образSHA256"],$receipt["контролиSHA256"][]][]; type!="string" or (test("^[0-9a-f]{64}$")|not))
     or ([.["деталиСистемныхДоступов"][]|select(.["условиеНаличия"]==true and $mapping[key]!=null)|key]|sort)!=($mapping|keys)
  then error("Неверная квитанция таймерного состояния EL1")
  else .["деталиСистемныхДоступов"] |= map(
    $mapping[key] as $entry
    | if $entry==null or .["условиеНаличия"]!=true then .
      elif .["правилаПоEL"].EL1."ветвь"."тип"!="AST.Assignment" or .["гостевоеИсполнение"]["уровень"]==1 or
           (((.["гостевойОтказ"]["уровниОтказа"] // [.["гостевойОтказ"]["уровеньОтказа"]]) | index(0))==null)
      then error("Несовместимая ветвь таймерного состояния EL1 " + key)
      else .["гостевоеИсполнение"]=($receipt|.["слова"]=$entry["слова"]) end)
  end
end
