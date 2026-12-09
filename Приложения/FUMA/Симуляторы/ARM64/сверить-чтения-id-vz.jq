def binary:
  sub("^'";"") | sub("'$";"") | explode | reduce .[] as $bit (0; . * 2 + ($bit - 48));
def word($target):
  .encodings
  | 3575644160 + $target + (.op0.value|binary)*524288 + (.op1.value|binary)*65536
    + (.CRn.value|binary)*4096 + (.CRm.value|binary)*256 + (.op2.value|binary)*32;
def hex:
  [explode[] | if . >= 97 then .-87 else .-48 end] | reduce .[] as $digit (0; . * 16 + $digit);
def directEL1Read($name):
  .["регистр"]==$name and .["операция"]=="A64.MRS"
  and .["гостевоеИсполнение"]==null and .["именаКодировок"]==[$name]
  and .["условиеНаличия"]==true
  and .["правилаПоEL"].EL1."ветвь"=={"тип":"AST.Assignment","имя":null,"назначение":"X"};
def idReads:
.["деталиСистемныхДоступов"] as $access
| [$fixture[0][] | . as $entry | .["регистр"] as $name
| [$access[] | select(directEL1Read($name))] as $rows
  | (if $mode == "--дополнительные-id" and ($name | IN("ID_AA64ISAR0_EL1","ID_AA64MMFR0_EL1","MIDR_EL1")) then 12 else 11 end) as $target
  | [$inventory[0]["регистры"][] | select(.["имя"]==$name) | .["доступ"][]
     | select(.["операция"]=="A64.MRS") | .["кодировка"][] | select(.asmvalue==$name) | word($target)] as $words
  | if ($rows|length)!=1 or $words!=[($entry["слово"]|hex)] or ($snapshot[0]|has($name)|not)
    then error("Несовпадение чтения " + $name)
    else $entry + {"уровень":1,"значение":$snapshot[0][$name]} end]
| if length==$count and (map(.["слово"])|unique|length)==$count then . else error("Неполный перечень чтений") end;
if ($snapshot[0] | type != "object" or length != (if $mode == "--дополнительные-id" then 18 else 18 + $count end) or .CurrentEL != "0000000000000004"
    or any(.[]; type != "string" or (test("^[0-9a-f]{16}$") | not)))
   or any([$image,$disk][]; test("^[0-9a-f]{64}$") | not)
then error("Неверная квитанция снимка регистров EL1")
else . end
| idReads as $reads
| INDEX($reads[]; .["регистр"]) as $byRegister
| .["деталиСистемныхДоступов"] |= map(
    $byRegister[.["регистр"]] as $entry
    | if $entry != null and directEL1Read($entry["регистр"]) then
        .["гостевоеИсполнение"] = {
          "сценарий":("--vz-процессор-расширенный " + $mode),
          "уровень":1,"слово":$entry["слово"],"значение":$entry["значение"],
          "образSHA256":$image,"снимокSHA256":$disk}
      else . end)
| .["сверкаЧтенияРегистровEL1"][$mode] = {"доступов":($reads|length),"образSHA256":$image,"снимокSHA256":$disk}
