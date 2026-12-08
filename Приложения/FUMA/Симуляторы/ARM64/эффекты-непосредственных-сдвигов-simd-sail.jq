include "тела-sail";

def immediateShiftResources($source):
    . as $catalog
    | [
      [["right_simd","right_sisd"],["SSHR","SSRA","SRSHR","SRSRA","USHR","USRA","URSHR","URSRA"]],
      [["left_simd","left_sisd"],["SHL"]],
      [["left_sat_simd","left_sat_sisd"],["SQSHL","SQSHLU","UQSHL"]],
      [["right_narrow_logical","right_narrow_logical"],["SHRN","RSHRN"]],
      [["right_narrow_uniform_simd","right_narrow_uniform_sisd"],["SQSHRN","SQRSHRN","UQSHRN","UQRSHRN"]],
      [["left_long","left_long"],["SSHLL","USHLL"]],
      [["conv_int_simd","conv_int_sisd"],["SCVTF","UCVTF"]],
      [["conv_float_simd","conv_float_sisd"],["FCVTZS","FCVTZU"]],
      [["right_insert_simd","right_insert_sisd"],["SRI"]],
      [["left_insert_simd","left_insert_sisd"],["SLI"]],
      [["right_narrow_nonuniform_simd","right_narrow_nonuniform_sisd"],["SQSHRUN","SQRSHRUN"]]
      ] | INDEX(.[] | .[0] as $route | .[1][] | [.,$route]; .[0]) as $routeByName
    | ($source | [scan("(?m)^function clause __DecodeA64_DataProcFPSIMD \\(\\(pc, \\(\\[([^\\]]+)\\][^\\n]*\\n([\\s\\S]*?)\\n\\}")]) as $clauses
    | ["asimdshf","asisdshf"][] as $family
    | ($family=="asisdshf") as $scalar
    | [$catalog."формы"[] | select(."тип"=="Instruction.Instruction" and
          ."путь"[0:3]==["A64","simd_dp",$family])
      | ."путь"[-1] as $name
      | $routeByName[($name|split("_")[0])][1] as $route
      | select($route!=null)
      | "aarch64_instrs_vector_shift_" as $prefix
      | ("decode_"+(."операция"|ascii_downcase)+"_"+$prefix+$route[if $scalar then 1 else 0 end]) as $decoder
      | ("execute_"+$prefix+$route[1]) as $executor
      | ($source | functionBody($decoder)) as $decode
      | ($source | functionBody($executor)) as $body
      | ([$clauses[] | select(.[1]|contains($decoder+"(")) | .[0] | split(", ")
           | map({"bitzero":"0","bitone":"1","_":"x"}[.]) | join("")]) as $sailMasks
      | (."поляКодировки"|sort_by(-."смещение")|map(."шаблон")|join("")) as $mask
      | INDEX(."поляКодировки"[]|select(."имя"!=null); ."имя") as $bits
      | ($name|endswith("_C")) as $fp
      | ($body|contains("FPSR[QC] = 0b1")) as $qc
      | if ($decode|contains($executor+"(") and ($scalar or contains("if immh == 0b0000"))
            and contains("UInt(immh @ immb)"))
           and ($body|test("V(part)?_read\\(n,") and test("V(part)?_set\\(d,"))
           and (($sailMasks|index($mask))!=null
                or ($scalar and $bits.immh."шаблон"=="1xxx"
                    and ($decode|contains("if [immh[3]] != 0b1 then"))
                    and any($sailMasks[]; .[9:10]=="x" and (.[0:9]+"1"+.[10:])==$mask)))
           and $bits.immh."ширина"==4 and $bits.immh."смещение"==19
           and $bits.immb."ширина"==3 and $bits.immb."смещение"==16
           and (if $scalar and $fp then ($decode|contains("let 'elements = 1"))
                and ($body|contains("elements == 1 & IsMerging(fpcr)") and contains("if merge then V_read(d, 128)"))
                elif $fp then ($decode|contains("if ([immh[3]] @ Q) == 0b10") and
                  contains("let 'elements = DIV(datasize, esize)"))
                  and ($body|contains("elements == 1 & IsMerging(fpcr)"))
                else true end)
        then . else error("Не совпадают эффекты или маска сдвига Sail: "+$name) end
      | (if $fp then $scalar
         elif $body|contains("Vpart_set(d, part,") then
            if $scalar then
                if $decode|contains("let 'part = 0;") then false
                else error("Не сверена часть скалярного сужения "+$name) end
            else true end
         elif $decode|contains("let accumulate : bool = o0 == 0b1") then
            if ($body|contains("if accumulate then V_read(d,"))
            then $bits.o0."шаблон"=="1" else error("Не сверено накопление сдвига "+$name) end
         else $body|contains("V_read(d,") end) as $previous
      | {"формы":[$name],"поляЧтения":(if $previous then ["Rn","Rd"] else ["Rn"] end),
         "поляЗаписи":["Rd"],"состояниеЧтения":(if $fp then ["FPCR"] else [] end),
         "состояниеЗаписи":(if $qc then ["FPSR.QC"] elif $fp then ["FPSR"] else [] end)}]
    | if length==(if $scalar then 24 else 28 end) then . else error("Неполный набор форм "+$family) end;
