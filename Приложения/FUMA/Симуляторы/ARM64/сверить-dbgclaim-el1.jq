include "слово-системного-регистра-a64" {search:"./"};
def attachClaimWrites:
  $claim[0] as $receipt
  | ["DBGCLAIMCLR_EL1","DBGCLAIMSET_EL1","DBGCLAIMCLR_EL1","DBGCLAIMSET_EL1"] as $names
  | [$names[] as $reg |
     [$registers[0]["регистры"][]|select(.["имя"]==$reg)|.["доступ"][]|
      select(.["операция"]=="A64.MSRregister")|.["кодировка"][]|select(.asmvalue==$reg)|rawWord(false;3)|hexWord] as $words
     | if ($words|length)!=1 then error("Неоднозначная кодировка записи " + $reg) else $words[0] end] as $words
  | def matches:
      .["регистр"] as $reg | ($names | index($reg)) != null and
      .["операция"]=="A64.MSRregister" and .["условиеНаличия"]==true and .["именаКодировок"]==[$reg];
    if ($claim|length)!=1 or ($receipt|del(.["образSHA256"],.["контрольSHA256"])) != {
        "сценарий":"--vz-dbgclaim-el1","уровень":1,"слова":$words,"состояниеВосстановлено":true,"подменаОтклонена":true}
       or $receipt["образSHA256"]==$receipt["контрольSHA256"]
       or any([$receipt["образSHA256"],$receipt["контрольSHA256"]][];type!="string" or (test("^[0-9a-f]{64}$")|not))
       or ([.["деталиСистемныхДоступов"][]|select(matches)|.["регистр"]]|sort) != ($names|unique)
    then error("Неверная квитанция DBGCLAIM EL1")
    else .["деталиСистемныхДоступов"] |= map(
      if matches then .["регистр"] as $reg
        | if .["гостевоеИсполнение"]!=null or .["правилаПоEL"].EL1."ветвь" != {"тип":"AST.Assignment","имя":null,"назначение":$reg}
          then error("Неверная ветвь DBGCLAIM EL1 " + $reg)
          else .["гостевоеИсполнение"]=($receipt|.["слова"]=[$names|to_entries[]|select(.value==$reg)|$words[.key]]) end
      else . end)
    end;
if ($claim|length)==0 then . else attachClaimWrites end
