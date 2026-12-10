include "кодировка-a64" {search:"./"};
def binary:
  sub("^'";"") | sub("'$";"") | explode | reduce .[] as $bit (0; . * 2 + ($bit - 48));
def rawWord($read; $target):
  .encodings
  | (if $read then 3575644160 else 3573547008 end) + $target
    + (.op0.value|binary)*524288 + (.op1.value|binary)*65536
    + (.CRn.value|binary)*4096 + (.CRm.value|binary)*256 + (.op2.value|binary)*32;
def hexWord:
    . as $word | [range(7;-1;-1) as $i |
      (($word / pow(16;$i) | floor) % 16) as $n | "0123456789abcdef"[$n:$n+1]] | join("");
def accessKey: [."регистр",."операция"] | @json;
if ($actual|length)==0 then .
else
 $actual[0] as $receipt
 | [("APIA","APIB","APDA","APDB","APGA") as $prefix | ("Lo","Hi") | $prefix + "Key" + . + "_EL1"] as $names
 | [$names[] as $name | [[true,2],[false,3],[true,4],[false,2],[true,5]][] as [$read,$target] |
    (if $read then "A64.MRS" else "A64.MSRregister" end) as $op |
    [$registers[0]."регистры"[] | select(."имя"==$name) | ."доступ"[] |
      select(."операция"==$op) | ."кодировка"[]|select(.asmvalue==$name)| rawWord($read;$target)|hexWord] as $words |
    if ($words|length)!=1 then error("Неоднозначная кодировка PAuth " + $name)
    else {register:$name,operation:$op,word:$words[0],read:$read} end] as $accesses
 | ([$accesses[].word]) as $words
 | INDEX($accesses|group_by([.register,.operation])[]; .[0] | [.register,.operation]|@json) as $byKey
 | if ($actual|length)!=1 or ($receipt|del(."образSHA256",."контролиSHA256",."кодировки")) !=
      {"сценарий":"--vz-регистры-pauth-el1","уровень":1,"бит":0,"слова":$words,"регистры":($names|sort),"состояниеВосстановлено":true}
      or ($receipt."контролиSHA256"|length)!=2
      or ([$receipt."образSHA256",$receipt."контролиSHA256"[]]|unique|length)!=3
      or any([$receipt."образSHA256",$receipt."контролиSHA256"[]][]; type!="string" or (test("^[0-9a-f]{64}$")|not))
      or $receipt."кодировки" != [$accesses[] as $a | $catalog[0] |
         decodeA64Word(["A64","control","systemmove",(if $a.read then "MRS_RS_systemmove" else "MSR_SR_systemmove" end)];$a.word)]
      or ([."деталиСистемныхДоступов"[]|select(."именаКодировок"==[."регистр"] and ."условиеНаличия" and $byKey[accessKey]!=null)|accessKey]|sort)!=($byKey|keys)
    then error("Неверная квитанция регистров PAuth EL1")
    else ."деталиСистемныхДоступов" |= map(
      $byKey[accessKey] as $entries
      | if $entries==null or ."именаКодировок"!=[."регистр"] or ."условиеНаличия"!=true then .
        else ."регистр" as $name
        | if ."гостевоеИсполнение"!=null or ."правилаПоEL".EL1."ветвь" !=
           {"тип":"AST.Assignment","имя":null,"назначение":(if $entries[0].read then "X" else $name end)}
          then error("Несовместимая ветвь PAuth " + $name)
          else ."гостевоеИсполнение"=($receipt|{"сценарий","уровень","бит","образSHA256","контролиSHA256",
               "состояниеВосстановлено","слова":[$entries[].word]})
          end
        end)
    | ."проверкаРегистровPAuthEL1VZ"=$receipt
    end
end
