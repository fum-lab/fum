include "тела-sail";

def vectorWidthChangeResources($source; $base):
    "aarch64_instrs_vector_arithmetic_unary_" as $prefix
    | {
        XTN:["extract_nosat","","","0"],
        SQXTN:["extract_sat","_sisd","_simd","0"],
        UQXTN:["extract_sat","_sisd","_simd","1"],
        SQXTUN:["extract_sqxtun","_sisd","_simd","1"],
        SHLL:["shift","","","1"]
      } as $operations
    | ($base | functionBody("Vpart_set")) as $partSet
    | if ($partSet | contains("if part == 0 then {")
                      and contains("V_set(n, width) = value_name")
                      and contains("V_read(n, 64)")
                      and contains("V_set(n, 128) = value_name[63 .. 0] @ vreg"))
      then . else error("Не совпадает сохранение младшей половины SIMD в Sail") end
    | [."формы"[] | select(."тип"=="Instruction.Instruction" and
          ."путь"[0:3]==["A64","simd_dp","asimdmisc"] and (."путь"[-1]|test("_asimdmisc_[NS]$")))
      | (."путь"[-1]|split("_")[0]) as $name
      | select($operations|has($name))
      | $operations[$name] as [$family,$executeSuffix,$decodeSuffix,$u]
      | ($name=="SHLL") as $widen
      | ($name|IN("SQXTN","UQXTN","SQXTUN")) as $saturation
      | ($prefix + $family) as $execution
      | ($source | functionBody("execute_" + $execution + $executeSuffix)) as $body
      | ($source | functionBody("decode_" + ($name|ascii_downcase) + "_advsimd_" + $execution + $decodeSuffix)) as $decode
      | if ($decode | contains("size == 0b11") and contains("let 'esize = (8 << UInt(size));")
             and contains("let 'datasize = 64;") and contains("let 'part = UInt(Q);")
             and contains("execute_" + $execution + $executeSuffix + "(")
             and (if $widen then contains("let 'shift = esize;")
                  elif $family=="extract_sat" then contains("let is_unsigned : bool = U == 0b1")
                  else true end))
          and ($body | contains("CheckFPAdvSIMDEnabled64();")
             and (if $widen then contains("Vpart_read(n, part, datasize)") and contains("V_set(d, 2 * datasize)")
                  else contains("V_read(n, 2 * datasize)") and contains("Vpart_set(d, part, datasize)") end)
             and (if $saturation then contains("if sat then {\n            FPSR[QC] = 0b1")
                   and (if $name=="SQXTUN" then contains("UnsignedSatQ(SInt(element), esize)") else contains("SatQ(asl_Int(element, is_unsigned), esize, is_unsigned)") end)
                  else (contains("FPSR")|not) end))
          and ([."поляКодировки"[] | select(."имя"=="U") | ."шаблон"]==[$u])
        then . else error("Не совпадают эффекты преобразования ширины SIMD Sail: " + $name) end
      | {"формы":[."путь"[-1]],"поляЧтения":(if $widen then ["Rn"] else ["Rn","Rd"] end),
         "поляЗаписи":["Rd"],"состояниеЧтения":[],"состояниеЗаписи":(if $saturation then ["FPSR.QC"] else [] end)}]
    | if length==5 then . else error("Неполный набор преобразований ширины SIMD") end;
