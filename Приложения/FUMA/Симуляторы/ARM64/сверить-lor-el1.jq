include "слово-системного-регистра-a64" {search:"./"};
def accessKey: [.["регистр"],.["операция"]] | @json;
if ($actual|length)==0 then . else
$actual[0] as $receipt |
[("LORC_EL1","LOREA_EL1","LORN_EL1","LORSA_EL1") as $reg
 | [[true,11],[false,31],[true,11]][] as [$read,$rt]
 | (if $read then "A64.MRS" else "A64.MSRregister" end) as $op
 | [$registers[0]["регистры"][]|select(.["имя"]==$reg)|.["доступ"][]|
    select(.["операция"]==$op)|.["кодировка"][]|select(.asmvalue==$reg)|rawWord($read;$rt)|hexWord] as $words
 | if ($words|length)!=1 then error("Неоднозначная кодировка LOR " + $reg)
   else {reg:$reg,op:$op,word:$words[0],read:$read} end] as $expected
| INDEX($expected|group_by([.reg,.op])[]; .[0] | [.reg,.op]|@json) as $groups
| def matches: .["именаКодировок"]==[.["регистр"]] and .["условиеНаличия"]==true and $groups[accessKey]!=null;
  if ($actual|length)!=1 or ($receipt|del(.["образSHA256"],.["контролиSHA256"])) != {
     "сценарий":"--vz-lor-регистры-el1","уровень":1,"LORID_EL1":"0000000000000000",
     "проверенноеЗначение":"0000000000000000","слова":($expected|map(.word))}
   or ($receipt["контролиSHA256"]|length)!=4
   or ([$receipt["образSHA256"],$receipt["контролиSHA256"][]]|unique|length)!=5
   or any([$receipt["образSHA256"],$receipt["контролиSHA256"][]][]; type!="string" or (test("^[0-9a-f]{64}$")|not))
     or ([.["деталиСистемныхДоступов"][]|select(matches)|accessKey]|sort) != ($groups|keys)
     or ([.["деталиСистемныхДоступов"][]|select(.["регистр"]=="LORID_EL1" and .["операция"]=="A64.MRS")|.["гостевоеИсполнение"]["значение"]]) != ["0000000000000000"]
  then error("Несовместимые машинные слова или профиль LOR EL1")
  else .["деталиСистемныхДоступов"] |= map(
    if matches then $groups[accessKey] as $entries
    | if .["гостевоеИсполнение"]!=null or .["правилаПоEL"].EL1."ветвь" != {"тип":"AST.Assignment","имя":null,"назначение":(if $entries[0].read then "X" else $entries[0].reg end)}
      then error("Неожиданная ветвь LOR " + accessKey)
      else .["гостевоеИсполнение"]=($receipt | .["слова"]=($entries|map(.word))) end
    else . end)
  end
end
