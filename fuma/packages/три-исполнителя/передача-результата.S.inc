// Два однократных вызова. Второй вход состоит из префикса, окна ответа и суффикса.
// Длина окна задаётся первым эталоном. Байт 0xff недопустим в UTF-8.
#if FUMA_GUEST_COUNT != 2 || defined(FUMA_CHAIN_SIZE)
#error "Expected two fixtures for direct result transfer"
#endif
    .quad .LfirstGraph
    .word .LfirstGraphEnd - .LfirstGraph, .Lmiddle - .LfirstInput, 0, .LmiddleEnd - .Lmiddle
.LfirstInput:
    .incbin FUMA_FIRST_INPUT
.Lmiddle:
    .incbin FUMA_FIRST_OUTPUT
.LmiddleEnd:
    .balign 8
    .quad .LsecondGraph
    .word .LsecondGraphEnd - .LsecondGraph, .Lfinal - .LsecondInput, 0, .LfinalEnd - .Lfinal
.LsecondInput:
    .incbin FUMA_INPUT_PREFIX
.Ltransfer:
    .space .LmiddleEnd - .Lmiddle, 0xff
.Lsuffix:
    .incbin FUMA_INPUT_SUFFIX
.Lfinal:
    .incbin FUMA_SECOND_OUTPUT
.LfinalEnd:
    .balign 8
.LfirstGraph:
    .incbin FUMA_FIRST_GRAPH
.LfirstGraphEnd:
.LsecondGraph:
    .incbin FUMA_SECOND_GRAPH
.LsecondGraphEnd:
    .pushsection .rodata,"a"
.LsuffixDigest:
    .byte FUMA_SUFFIX_SHA256
.if (. - .LsuffixDigest) != 32
.error "Expected a 32-byte suffix digest"
.endif
    .popsection
