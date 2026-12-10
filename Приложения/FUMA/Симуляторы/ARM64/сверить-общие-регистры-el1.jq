include "слово-системного-регистра-a64" {search:"./"};
def expectedAccesses:
  $registers[0]["регистры"] as $entries
  | [("FPCR","FPSR","NZCV","TPIDR_EL0","TPIDRRO_EL0") as $reg
     | [[true,2],[false,3],[true,4],[false,2],[true,5]][] as [$read,$rt]
     | (if $read then "A64.MRS" else "A64.MSRregister" end) as $op
     | [$entries[]|select(.["имя"]==$reg)|.["доступ"][]|select(.["операция"]==$op)|.["кодировка"][]|select(.asmvalue==$reg)|rawWord($read;$rt)|hexWord] as $words
     | if ($words|length)!=1 then error("Неоднозначная кодировка общего регистра EL1 " + $reg)
       else {register:$reg,operation:$op,word:$words[0]} end];
def validateReceipt($expected):
. as $receipt
| [$receipt["образSHA256"], $receipt["контролиSHA256"][]] as $hashes
| if ($receipt | keys) != (["уровень","образSHA256","контролиSHA256","слова","состояниеВосстановлено"] | sort)
     or $receipt["уровень"] != 1
     or $receipt["состояниеВосстановлено"] != true
     or ($hashes | length) != 6
     or ($hashes | unique | length) != 6
     or any($hashes[]; type != "string" or (test("^[0-9a-f]{64}$") | not))
     or $receipt["слова"] != ($expected | map(.word))
  then error("Неверная квитанция общих регистров EL1")
  else $expected end;
def key($reg; $op): [$reg,$op] | @json;
def keyRow: key(.["регистр"];.["операция"]);
def expectedDestination($reg; $op):
  if $op=="A64.MRS" then "X"
  elif $reg=="NZCV" then null
  else $reg end;
if ($actual|length)==0 then .
elif ($actual|length)!=1 then error("Ожидалась одна квитанция общих регистров EL1")
else
$actual[0] as $receipt | INDEX(($receipt | validateReceipt(expectedAccesses)) | group_by([.register,.operation])[];
      .[0] | key(.register;.operation)) as $groups
| [ .["деталиСистемныхДоступов"][] |
    select(.["именаКодировок"]==[.["регистр"]] and .["условиеНаличия"]
           and $groups[keyRow]!=null
           and .["гостевоеИсполнение"]["уровень"]==0) | keyRow ] as $eligible
| if ($eligible | length)!=9 or ($eligible | unique | length)!=9
     then error("ожидались девять однозначных доступов с квитанцией EL0")
  else
    .["деталиСистемныхДоступов"] |= map(
      if .["именаКодировок"]!=[.["регистр"]] or (.["условиеНаличия"]|not)
         or $groups[keyRow]==null or .["гостевоеИсполнение"]["уровень"]!=0 then .
      else
        if has("гостевоеИсполнениеEL0") or
           .["правилаПоEL"].EL1."ветвь" != {
             "тип":"AST.Assignment","имя":null,
             "назначение":expectedDestination(.["регистр"];.["операция"])}
        then error("неожиданная ветвь или уже сохранённая квитанция EL0 " + keyRow)
        else ($groups[keyRow] | map(.word)) as $words | .["гостевоеИсполнениеEL0"] = .["гостевоеИсполнение"]
           | .["гостевоеИсполнение"] = ($receipt | {
                "сценарий":"--vz-общие-регистры-el1",
                "уровень","образSHA256","контролиSHA256","состояниеВосстановлено",
                "слова":$words
              })
        end
      end)
  end
end
