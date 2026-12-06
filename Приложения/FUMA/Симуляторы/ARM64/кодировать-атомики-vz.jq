include "кодировка-a64";

[
    encodeA64Word(["A64","ldst","ldstexclr","LDAXR_LR64_ldstexclr"];
        {Rn:"00000",Rt:"00001"}),
    encodeA64Word(["A64","ldst","ldstexclr","STLXR_SR64_ldstexclr"];
        {Rs:"00010",Rn:"00000",Rt:"00001"})
]
