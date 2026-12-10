include "слово-системного-регистра-a64" {search:"./"};
def key: [.["регистр"],.["операция"]] | @json;
def evidenceWords:
  ([.["слова"][]?,.["слово"],.["словоЗаписи"],.["словоВосстановления"]] | map(select(.!=null)));
def direct: .["именаКодировок"]==[.["регистр"]] and .["условиеНаличия"]==true;
def verifyDisr:
  $actual[0] as $receipt
  | [$registers[0]["регистры"][]|select(.["имя"]=="DISR_EL1")|.["доступ"][]|. as $access|
     .["кодировка"][]|select(.asmvalue=="DISR_EL1")|{op:$access["операция"],encoding:.}] as $forms
  | [[true,2],[false,3],[true,4],[false,2],[true,5]] | map(
      . as [$read,$rt] | (if $read then "A64.MRS" else "A64.MSRregister" end) as $op |
      [$forms[]|select(.op==$op)|.encoding|rawWord($read;$rt)|hexWord] |
      if length==1 then .[0] else error("Неоднозначная кодировка DISR_EL1") end
    ) as $words
  | if ($actual|length)!=1 or ($receipt|del(.["образSHA256"],.["контрольSHA256"])) != {
       "сценарий":"--vz-запись-disr-el1","уровень":1,"слова":$words,"бит":0,
       "чтениеПослеЗаписи":"без-изменения","состояниеВосстановлено":true}
       or $receipt["образSHA256"]==$receipt["контрольSHA256"]
       or any([$receipt["образSHA256"],$receipt["контрольSHA256"]][];type!="string" or (test("^[0-9a-f]{64}$")|not))
    then error("Неверная квитанция DISR_EL1")
    else $receipt | .["слова"]=[$words[1],$words[3]] end;
def attachDisr($receipt):
  def disrWrite: direct and .["регистр"]=="DISR_EL1" and .["операция"]=="A64.MSRregister";
  if ([.["деталиСистемныхДоступов"][]|select(disrWrite)]|length)!=1 then error("Ожидалась одна запись DISR_EL1")
  else .["деталиСистемныхДоступов"] |= map(
    if disrWrite then
      if .["гостевоеИсполнение"]!=null or .["гостевойОтказ"]!=null or
         .["правилаПоEL"].EL1."ветвь"!={"тип":"AST.Assignment","имя":null,"назначение":"DISR_EL1"}
      then error("Неожиданная ветвь DISR_EL1")
      else .["гостевоеИсполнение"]=$receipt end
    else . end)
  end;
def attachAliases:
.["деталиСистемныхДоступов"] as $rows
| INDEX($rows[]|select(.["именаКодировок"]==[.["регистр"]] and .["условиеНаличия"]==true and
                         .["гостевоеИсполнение"]["уровень"]==1); key) as $directRows
| [$rows[] | . as $alias
   | select(.["правилаПоEL"].EL1."ветвь"."тип"=="AST.Assignment" and .["условиеНаличия"]==true)
   | select(.["регистр"]|test("^(ESR|MAIR|TTBR0|VMPIDR|VPIDR|VDISR)_EL2$"))
   | select(.["именаКодировок"]!=[.["регистр"]])
   | .["регистр"] as $reg | .["операция"] as $op | .["именаКодировок"][0] as $asm
   | $directRows[[$asm,$op]|@json] as $source
   | select($source!=null)
   | [$registers[0]["регистры"][]|select(.["имя"]==$reg)|.["доступ"][]|select(.["операция"]==$op)|
      .["кодировка"][]|select(.asmvalue==$asm)] as $encoding
   | ($source["гостевоеИсполнение"]|evidenceWords) as $words
   | if ($encoding|length)!=1 or ($words|length)==0
        or any($words[]; . as $word | all(range(32); . as $rt | ($encoding[0]|rawWord($op=="A64.MRS";$rt)|hexWord)!=$word))
     then error("Слово квитанции не совпадает с кодировкой " + ($alias|key))
     else {"регистр":$reg,"операция":$op,"кодировка":$asm,
           "квитанция":$source["гостевоеИсполнение"]} end]
| if length==10 then . else error("Ожидались десять свидетельств альтернативных кодировок EL1") end;
if ($actual|length)==0 then .
else attachDisr(verifyDisr)
  | INDEX(attachAliases[]; [.["регистр"],.["операция"],[.["кодировка"]]]|@json) as $byKey
  | .["деталиСистемныхДоступов"] |= map(
      $byKey[[.["регистр"],.["операция"],.["именаКодировок"]]|@json] as $entry
      | if $entry==null or .["условиеНаличия"]!=true then .
        elif .["гостевойОтказ"]!=null or .["гостевоеИсполнение"]!=null then error("Конфликт квитанций альтернативной кодировки")
        else .["гостевоеИсполнение"]=($entry["квитанция"] + {"имяКодировки":$entry["кодировка"]}) end)
end
