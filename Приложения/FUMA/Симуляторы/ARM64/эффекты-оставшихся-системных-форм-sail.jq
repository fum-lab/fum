include "тела-sail";

def controlResources($source):
    . as $catalog
    | {
       UDF_only_perm_undef:["udf","Error_Undefined()"],
       SVC_EX_exception:["system_exceptions_runtime_svc","AArch64_CallSupervisor(imm)"],
       HVC_EX_exception:["system_exceptions_runtime_hvc","AArch64_CallHypervisor(imm)"],
       SMC_EX_exception:["system_exceptions_runtime_smc","AArch64_CallSecureMonitor(imm)"],
       BRK_EX_exception:["system_exceptions_debug_breakpoint","AArch64_SoftwareBreakpoint(comment)"],
       HLT_EX_exception:["system_exceptions_debug_halt","Halt__1(DebugHalt_HaltInstruction, is_async)"],
       DCPS1_DC_exception:["system_exceptions_debug_exception","DCPSInstruction(target_level)"],
       DCPS2_DC_exception:["system_exceptions_debug_exception","DCPSInstruction(target_level)"],
       DCPS3_DC_exception:["system_exceptions_debug_exception","DCPSInstruction(target_level)"],
       DSB_BO_barriers:["system_barriers_dsb","DataSynchronizationBarrier(domain, types, nXS)"],
       DMB_BO_barriers:["system_barriers_dmb","DataMemoryBarrier(domain, types)"],
       ISB_BI_barriers:["system_barriers_isb","InstructionSynchronizationBarrier()"],
       SB_only_barriers:["system_barriers_sb","SpeculationBarrier()"],
       MSR_SI_pstate:["system_register_cpsr","PSTATE.SP = [operand[0]]"],
       CFINV_M_pstate:["integer_flags_cfinv","PSTATE.C = not_vec(PSTATE.C)"],
       XAFLAG_M_pstate:["integer_flags_xaflag","PSTATE.C"],
       AXFLAG_M_pstate:["integer_flags_axflag","PSTATE.C"],
       SYS_CR_systeminstrs:["system_sysops","AArch64_SysInstr(sys_op0, sys_op1, sys_crn, sys_crm, sys_op2, t)"],
       SYSL_RC_systeminstrs:["system_sysops","AArch64_SysInstrWithResult(sys_op0, sys_op1, sys_crn, sys_crm, sys_op2, t)"],
       MSR_SR_systemmove:["system_register_system","AArch64_SysRegWrite(sys_op0, sys_op1, sys_crn, sys_crm, sys_op2, t)"],
       MRS_RS_systemmove:["system_register_system","AArch64_SysRegRead(sys_op0, sys_op1, sys_crn, sys_crm, sys_op2, t)"]
      } as $operations
    | [$source | scan("(?m)^function clause __DecodeA64_(?:BranchExcSys|Reserved) \\(\\(pc, \\((\\[[^\\]\\n]+\\]|0b[01]{32}) as __opcode[^\\n]*\\n([\\s\\S]*?)\\n\\}")
        | {mask:(.[0]|if startswith("0b") then .[2:]
                 else .[1:-1]|split(", ")|map({"bitzero":"0","bitone":"1","_":"x"}[.])|join("") end),body:.[1]}] as $clauses
    | [$catalog."формы"[] | select(."тип"=="Instruction.Instruction")
       | ."путь"[-1] as $name
       | select($operations|has($name))
       | $operations[$name] as [$suffix,$expected]
       | ("decode_"+(."операция"|ascii_downcase)+"_aarch64_instrs_"+$suffix) as $decoder
       | ("execute_aarch64_instrs_"+$suffix) as $executor
       | (."поляКодировки"|sort_by(-."смещение")|map(."шаблон")|join("")) as $mask
       | if any($clauses[]; (.body|contains($decoder+"(")) and .mask==$mask)
         then . else error("Не совпадает маска системной формы: "+$name) end
       | ($source | sub("function "+$decoder+" (?<arg>[a-zA-Z0-9_]+) =";"function "+$decoder+" (\(.arg)) =")
                  | functionBody($decoder)) as $decode
       | ($source | sub("function "+$executor+" (?<arg>[a-zA-Z0-9_]+) =";"function "+$executor+" (\(.arg)) =")
                  | functionBody($executor)) as $execute
       | if ($decode|contains($executor+"(")) and
             (if $suffix=="udf" then ($decode|contains("throw(Error_Undefined())"))
              else ($execute|contains($expected)) end)
         then . else error("Не совпадают эффекты системной формы: "+$name) end
       | ."операция" as $operation
       | ."путь"[2] as $family
       | ($family=="pstate" and $operation!="MSR_imm") as $flags
       | ($operation|IN("MRS","SYSL")) as $result
       | ($operation|IN("MSR_reg","SYS")) as $operand
       | {"формы":[$name],"поляЧтения":(if $operand then ["Rt"] else [] end),
          "поляЗаписи":(if $result then ["Rt"] else [] end),
          "состояниеЧтения":(if $flags then ["NZCV"]
                elif ($family|IN("exception","systeminstrs","systemmove")) or $operation=="MSR_imm" or $operation=="DSB" then ["PSTATE"]
                else [] end),
          "состояниеЗаписи":(if $flags then ["NZCV"] elif $operation=="MSR_imm" then ["PSTATE"] else [] end),
          "эффектСистемнойОперации":$operation}]
    | if length==21 then . else error("Неполный набор оставшихся системных форм") end;
