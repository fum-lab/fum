ENTRY(_start)
SECTIONS {
    . = 0;
    .text : { *(.text.boot) *(.text .text.*) }
    .rodata : { *(.rodata .rodata.*) }
    .data : { *(.data .data.*) *(.got .got.*) }
    .rela.dyn : { rela_begin = .; *(.rela.dyn) rela_end = .; }
    .bss : { *(.bss .bss.*) *(COMMON) }
    image_end = ALIGN(4096);
    .fuma_program image_end (NOLOAD) : { *(.fuma_program) }
}
