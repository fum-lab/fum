include "тела-sail";

# Enumerate only cmode:op. Immediate data and register bits remain symbolic.
def immediateSelectors($pattern):
    reduce ($pattern|split("")[]) as $bit ([""];
      [.[] as $prefix | (if $bit=="x" then ("0","1") else $bit end) | $prefix+.]);

def vectorImmediateResources($source):
    . as $catalog
    | "aarch64_instrs_vector_" as $prefix
    | ($source | simdDecodeClauses($prefix)
       | map(select(.decoder|test("_(logical|fp16_movi)$")))) as $clauses
    | [$catalog."формы"[] | select(."тип"=="Instruction.Instruction" and
          ."путь"[0:3]==["A64","simd_dp","asimdimm"])
      | ."путь"[-1] as $name
      | ($name|split("_")[0]) as $mnemonic
      | ($name=="FMOV_asimdimm_H_h") as $half
      | (."поляКодировки"|sort_by(-."смещение")|map(."шаблон")|join("")) as $mask
      | ("decode_"+(."операция"|ascii_downcase)+"_"+$prefix+(if $half then "fp16_movi" else "logical" end)) as $decoder
      | [$clauses[] | select(.decoder==$decoder and
           (if $half then .mask==$mask
            else (.mask[0:1]+.mask[3:16]+.mask[20:])==($mask[0:1]+$mask[3:16]+$mask[20:])
            end))] as $matches
      | if ($matches|length)==1 then . else error("Не совпадает маска asimdimm: "+$name) end
      | $matches[0].mask as $sailMask
      | if all(range(32); . as $i | $sailMask[$i:$i+1]=="x" or $sailMask[$i:$i+1]==$mask[$i:$i+1])
        then . else error("Каталог выходит за маску Sail: "+$name) end
      | ($source|functionBody($decoder)) as $decode
      | ($decode|capture("(?<name>execute_"+$prefix+"[a-z0-9_]+)\\(").name) as $executor
      | ($source|functionBody($executor)) as $body
      | ($mnemonic|IN("BIC","ORR")) as $read
      | (if $mnemonic=="FMOV" then "MOVI" else $mnemonic end) as $op
      | if $half then
          if ($decode|contains("HaveFP16Ext()")) and ($body|contains("V_set(rd, datasize) = imm"))
          then . else error("Не сверены эффекты FMOV FP16") end
        else
          ($decode | [scan("(\\[[^\\]\\n]+\\]|0b[01]{5}) => \\{\\n([\\s\\S]*?)\\n      \\}")
              | {pattern:(.[0]|if startswith("0b") then .[2:]
                          else .[1:-1]|split(", ")|map({"bitzero":"0","bitone":"1","_":"x"}[.])|join("") end),
                 body:.[1]}]) as $rules
          | if all(immediateSelectors($mask[16:20]+$mask[2:3])[];
                 . as $selector | [$rules[] | select(.pattern as $pat
                      | all(range(5); . as $i | $pat[$i:$i+1]=="x" or $pat[$i:$i+1]==$selector[$i:$i+1]))]
                 | length==1 and (.[0].body|contains("operation = ImmediateOp_"+$op))
                   and (if $selector=="11111" then $mask[1:2]=="1" and (.[0].body|contains("if Q == 0b0")) else true end))
               and ($body|contains("V_set(rd, datasize)"))
               and (if $mnemonic=="FMOV" then ($body|contains("V_read(rd,")|not)
                    else ($body|capture("ImmediateOp_"+$op+" => \\{(?<branch>[^}]+)\\}").branch|contains("V_read(rd,")==$read) end)
            then . else error("Не совпадает эффект asimdimm: "+$name) end
        end
      | {"формы":[$name],"поляЧтения":(if $read then ["Rd"] else [] end),
         "поляЗаписи":["Rd"],"состояниеЧтения":[],"состояниеЗаписи":[]}]
    | if length==16 then . else error("Неполный набор asimdimm") end;
