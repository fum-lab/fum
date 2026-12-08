include "тела-sail";

def scalarConversionResources($source; $base):
    "aarch64_instrs_float_convert_int" as $family
    | ($source | functionBody("execute_"+$family)) as $execute
    | if ($execute | contains("FPToFixed(fltval, 0, is_unsigned, fpcr, rounding, intsize)")
          and contains("FixedToFP(intval, 0, is_unsigned, fpcr, rounding, fltsize)")
          and contains("if merge then V_read(d, fsize)")
          and contains("Vpart_read(n, part, fsize)") and contains("Vpart_set(d, part, fsize)")
          and contains("(intval, z) = FPToFixedJS(fltval, fpcr, true, intsize)")
          and contains("(PSTATE.N @ PSTATE.Z @ PSTATE.C @ PSTATE.V) = (0b0 @ z) @ 0b00"))
         and ($base | functionBody("Vpart_set") | contains("let vreg : bits(64) = V_read(n, 64)")
              and contains("value_name[63 .. 0] @ vreg"))
         and ($base | functionBody("FPToFixedJS") | contains("FPProcessException(FPExc_InvalidOp, fpcr)")
              and contains("FPProcessException(FPExc_Inexact, fpcr)"))
      then . else error("Не совпадают эффекты преобразований float2int Sail") end
    | {"H":"11","S":"00","D":"01","V":"10"} as $types
    | {"FCVTAS":["00","100"],"FCVTAU":["00","101"],
       "FCVTNS":["00","000"],"FCVTNU":["00","001"],
       "FCVTPS":["01","000"],"FCVTPU":["01","001"],
       "FCVTMS":["10","000"],"FCVTMU":["10","001"],
       "FCVTZS":["11","000"],"FCVTZU":["11","001"],
       "SCVTF":["00","010"],"UCVTF":["00","011"],"FJCVTZS":["11","110"]} as $selectors
    | [."формы"[] | select(."тип"=="Instruction.Instruction" and
          ."путь"[0:3]==["A64","simd_dp","float2int"] and (."путь"[-1]|endswith("_float2int")))
      | (."путь"[-1] | capture("^(?<name>[A-Z]+)_(?<sizes>[HSD](32|64)|(32|64)[HSD]|64VX|V64I)_float2int$")) as $form
      | ($form.name=="FMOV") as $move
      | ($form.name=="FJCVTZS") as $js
      | ($form.sizes|test("^[HSDV]")) as $toFP
      | ($form.sizes|IN("64VX","V64I")) as $upper
      | (if $upper then "V" else $form.sizes|gsub("[0-9]";"") end) as $kind
      | (if $move then [(if $upper then "01" else "00" end),(if $toFP then "111" else "110" end)]
         else $selectors[$form.name] end) as $selector
      | INDEX(."поляКодировки"[]|select(."имя"!=null); ."имя") as $bits
      | if $selector==null or [$bits.rmode."шаблон",$bits.opcode."шаблон"]!=$selector
           or $bits.ftype."шаблон"!=$types[$kind]
           or $bits.sf."шаблон"!=(if $form.sizes|contains("64") then "1" else "0" end)
        then error("Не совпадает кодировка float2int: "+."путь"[-1]) else . end
      | {"формы":[."путь"[-1]],
         "поляЧтения":(if $toFP and (($move|not) or $upper) then ["Rn","Rd"] else ["Rn"] end),
         "поляЗаписи":["Rd"],
         "состояниеЧтения":(if $move then [] else ["FPCR"] end),
         "состояниеЗаписи":(if $move then [] elif $js then ["NZCV","FPSR"] else ["FPSR"] end)}]
    | if length==83 then . else error("Неполный набор основных форм float2int") end;
