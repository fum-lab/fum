include "слово-системного-регистра-a64" {search:"./"};
def key: [.["регистр"],.["операция"]]|@json;
def direct: .["именаКодировок"]==[.["регистр"]] and .["условиеНаличия"]==true;
if ($actual|length)==0 then . else
$actual[0] as $receipt | . as $report
| [["DCZID_EL0",true,11],["DIT",true,12],["DIT",false,13],["DIT",true,14],["DIT",false,12],["DIT",true,15]]
| . as $shape
| [$shape[] as [$reg,$read,$rt] |
   (if $read then "A64.MRS" else "A64.MSRregister" end) as $op |
   [$registers[0]["регистры"][]|select(.["имя"]==$reg)|.["доступ"][]|select(.["операция"]==$op)|.["кодировка"][]|
     select(.asmvalue==$reg)|rawWord($read;$rt)|hexWord] as $words |
   if ($words|length)!=1 then error("Неоднозначная кодировка EL0 " + $reg)
   else {"регистр":$reg,"операция":$op,word:$words[0]} end] as $expected
| INDEX($expected|group_by(key)[]; .[0]|key) as $groups
| $report
| if ($actual|length)!=1 or ($receipt|del(.["образSHA256"],.["контролиSHA256"])) != {
      "сценарий":"--vz-dczid-dit-el0","уровень":0,"слова":($expected|map(.word)),"DZP":1,"DITВосстановлен":true}
    or ($receipt["контролиSHA256"]|length)!=2
    or ([$receipt["образSHA256"],$receipt["контролиSHA256"][]]|unique|length)!=3
    or any([$receipt["образSHA256"],$receipt["контролиSHA256"][]][]; type!="string" or (test("^[0-9a-f]{64}$")|not))
    or ([.["деталиСистемныхДоступов"][]|select(direct and $groups[key]!=null)|key]|sort)!=($groups|keys)
  then error("Неверная квитанция DCZID и DIT на EL0")
  else .["деталиСистемныхДоступов"] |= map(
    $groups[key] as $group
    | if (direct|not) or $group==null then .
      elif .["правилаПоEL"].EL0."ветвь"."тип"!="AST.Assignment" or
           .["гостевоеИсполнение"]["уровень"]==0 or .["гостевоеИсполнениеEL0"]!=null
      then error("Несовместимая ветвь DCZID или DIT на EL0 " + key)
      else .["гостевоеИсполнениеEL0"]=($receipt|.["слова"]=($group|map(.word))) end)
  end
end
