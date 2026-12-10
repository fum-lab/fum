include "слово-системного-регистра-a64";
def bits($width):
  . as $index | [range($width-1;-1;-1) | (($index/pow(2;.))|floor%2|tostring)]|join("");
def expected($case):
  $case."индекс" as $index
  | [$registers[0]."регистры"[]
    | select(."имя"==$case."регистр")
    | ."доступ"[] | select(."операция"==$case."операция")
    | ."кодировка"[]] as $words
  | if ($words|length)!=1 then error("Неоднозначная кодировка: "+($case|@json)) else $words[0] end
  | if $index==null then .
    elif $case."регистр"|startswith("ICC_AP") then
      .encodings.op2.value |=
        (capture("^\u0027(?<prefix>[01])\u0027:m\\[1:0\\]$").prefix + ($index|bits(2)))
    else
      if .encodings.CRm.value!="m" or .encodings.CRm.slice[0].width!=4 then error("Неожиданный CRm")
      else .encodings.CRm.value=($index|bits(4)) end
    end
  | ($case."операция"=="A64.MRS") as $read
  | rawWord($read; if $read then 11 else 31 end)|hexWord;
def operations($name):
  if $name=="DBGDTRTX_EL0" then "A64.MSRregister"
  elif ($name|IN("DBGDTRRX_EL0","MDCCSR_EL0")) then "A64.MRS"
  else "A64.MRS","A64.MSRregister" end;
def registerCases($names; $indices):
  [$names[] as $name | operations($name) as $op
   | $indices[] as $index
   | ({"регистр":$name,"операция":$op}
     + if $index==null then {} else {"индекс":$index} end)
   | ."слово"=expected(.)];
{
  "отказы-dlr-dspsr-el0": registerCases(["DLR_EL0","DSPSR_EL0"]; [null]),
  "перехваты-tdcc-el0": registerCases(["DBGDTR_EL0","DBGDTRRX_EL0","DBGDTRTX_EL0","MDCCSR_EL0"]; [null]),
  "отказы-слотов-отладки-el0": registerCases(["DBGBCR<n>_EL1","DBGBVR<n>_EL1","DBGWCR<n>_EL1","DBGWVR<n>_EL1"]; [range(0;16)]),
  "отказы-активных-приоритетов-el0": (registerCases(["ICC_AP0R<n>_EL1","ICC_AP1R<n>_EL1"]; [0,1])
    | sort_by([."индекс",."регистр",."операция"]))
}
