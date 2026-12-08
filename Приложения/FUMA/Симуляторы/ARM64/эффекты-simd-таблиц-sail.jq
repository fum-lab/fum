include "тела-sail";

def vectorTableResources($source):
    "aarch64_instrs_vector_transfer_vector_table" as $family
    | ($source | functionBody("execute_" + $family)) as $body
    | if ($body | contains("CheckFPAdvSIMDEnabled64();")
         and contains("V_read(m, datasize)") and contains("table[128 * i + 127 .. 128 * i] = V_read(n, 128)")
         and contains("MOD(n + 1, 32)") and contains("if is_tbl then Zeros(datasize) else\n      V_read(d, datasize)")
         and contains("if index < 16 * regs") and contains("V_set(d, datasize) = result"))
      then . else error("Не совпадают эффекты SIMD-таблиц Sail") end
    | [."формы"[] | select(."тип"=="Instruction.Instruction" and
          ."путь"[0:3]==["A64","simd_dp","asimdtbl"])
      | (."путь"[-1]|capture("^(?<name>TBL|TBX)_asimdtbl_L(?<length>[1-4])_[1-4]$")) as $form
      | ($form.name=="TBX") as $preserve
      | ($source | functionBody("decode_" + ($form.name|ascii_downcase) + "_advsimd_" + $family)) as $decode
      | ($form.length|tonumber) as $count
      | if ($decode | contains("if Q == 0b1 then 128 else 64") and contains("UInt(len) + 1")
                   and contains("let is_tbl : bool = op == 0b0") and contains("execute_" + $family + "("))
           and ([."поляКодировки"[] | select(."имя"=="op") | ."шаблон"]==[if $preserve then "1" else "0" end])
           and ([."поляКодировки"[] | select(."имя"=="len") | ."шаблон"]==[["00","01","10","11"][$count-1]])
        then . else error("Не совпадает декодирование SIMD-таблицы Sail: " + $form.name) end
      | {"формы":[."путь"[-1]],"поляЧтения":(["Rn","Rm"] + if $preserve then ["Rd"] else [] end),
         "поляЗаписи":["Rd"],"состояниеЧтения":[],"состояниеЗаписи":[]}]
    | if length==8 then . else error("Неполный набор SIMD-таблиц") end;
