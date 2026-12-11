.section __TEXT,__fumapage,regular,pure_instructions
.p2align 12
.globl _fuma_machine_page
_fuma_machine_page:
    .incbin FUMA_GRAPH_MACHINE

.section __TEXT,__const
.p2align 3
.globl _fuma_cases
_fuma_cases:
#include FUMA_CASES
