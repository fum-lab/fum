include "слово-системного-регистра-a64" {search:"./"};
def key: [.["регистр"],.["операция"]] | @json;
def direct: .["именаКодировок"]==[.["регистр"]] and .["условиеНаличия"]==true;
if ($actual|length)==0 then . else
$actual[0] as $receipt
| [("DBGPRCR_EL1","OSDLR_EL1") as $reg
   | [[true,2],[false,2],[true,5]][] as [$read,$rt]
   | (if $read then "A64.MRS" else "A64.MSRregister" end) as $op
   | [$registers[0]["регистры"][]|select(.["имя"]==$reg)|.["доступ"][]|select(.["операция"]==$op)|
      .["кодировка"][]|select(.asmvalue==$reg)|rawWord($read;$rt)|hexWord] as $words
   | if ($words|length)!=1 then error("Неоднозначная кодировка записи отладки " + $reg)
     else {"регистр":$reg,"операция":$op,word:$words[0]} end] as $expected
| INDEX($expected[]|select(.["операция"]=="A64.MSRregister"); key) as $writes
| if ($actual|length)!=1 or ($receipt|del(.["образSHA256"],.["контролиSHA256"])) != {
       "сценарий":"--vz-записи-отладки-el1","уровень":1,"слова":($expected|map(.word)),"значениеСохранено":true}
     or ($receipt["контролиSHA256"]|length)!=2
     or ([$receipt["образSHA256"],$receipt["контролиSHA256"][]]|unique|length)!=3
     or any([$receipt["образSHA256"],$receipt["контролиSHA256"][]][]; type!="string" or (test("^[0-9a-f]{64}$")|not))
     or ([.["деталиСистемныхДоступов"][]|select(direct and $writes[key]!=null)|key]|sort)!=($writes|keys)
  then error("Неверная квитанция записей отладки на EL1")
  else .["деталиСистемныхДоступов"] |= map(
    $writes[key] as $write | .["регистр"] as $reg
    | if (direct|not) or $write==null then .
      elif .["гостевоеИсполнение"]!=null or .["гостевойОтказ"]!=null or
           .["правилаПоEL"].EL1."ветвь"!={"тип":"AST.Assignment","имя":null,"назначение":$reg}
      then error("Несовместимая ветвь записи отладки " + $reg)
      else .["гостевоеИсполнение"]=($receipt|.["слова"]=[$write.word]) end)
  end
end
