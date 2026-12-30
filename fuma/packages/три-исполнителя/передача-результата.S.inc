// Второй вход состоит из префикса, окна ответа и суффикса.
// Необязательный третий вход целиком равен второму ответу.
// Длины окон задаются эталонами. Байт 0xff недопустим в UTF-8.
#if (FUMA_GUEST_COUNT != 2 && FUMA_GUEST_COUNT != 3) || defined(FUMA_CHAIN_SIZE)
#error "Expected two or three fixtures for direct result transfer"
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
#if FUMA_GUEST_COUNT == 3
    .quad .LthirdGraph
    .word .LthirdGraphEnd - .LthirdGraph, .LthirdOutput - .LthirdInput, 0, .LthirdEnd - .LthirdOutput
.LthirdInput:
    .space .LfinalEnd - .Lfinal, 0xff
.LthirdOutput:
    .incbin FUMA_THIRD_OUTPUT
.LthirdEnd:
    .balign 8
#endif
.LfirstGraph:
    .incbin FUMA_FIRST_GRAPH
.LfirstGraphEnd:
.LsecondGraph:
    .incbin FUMA_SECOND_GRAPH
.LsecondGraphEnd:
#if FUMA_GUEST_COUNT == 3
.LthirdGraph:
    .incbin FUMA_THIRD_GRAPH
.LthirdGraphEnd:
#endif
    .pushsection .rodata,"a"
.LsuffixDigest:
    .byte FUMA_SUFFIX_SHA256
.if (. - .LsuffixDigest) != 32
.error "Expected a 32-byte suffix digest"
.endif
    .popsection
