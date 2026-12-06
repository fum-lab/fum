ENTRY(_start)
PHDRS {
  boot PT_LOAD FLAGS(5);
  guest PT_LOAD FLAGS(7);
}
SECTIONS {
  .boot 0x80000000 : { *(.boot) } :boot
  . = 0x40001000;
  .text : AT(ADDR(.text) + 0x40000000) { *(.text.start) *(.text .text.*) } :guest
  .rodata : AT(ADDR(.rodata) + 0x40000000) { *(.rodata .rodata.* .srodata .srodata.*) } :guest
  .data : AT(ADDR(.data) + 0x40000000) { *(.data .data.* .sdata .sdata.* .got .got.*) } :guest
  .bss : AT(ADDR(.bss) + 0x40000000) { *(.bss .bss.* .sbss .sbss.* COMMON) } :guest
}
ASSERT(SIZEOF(.boot) <= 0x1000, "RV64 bootstrap overlaps the guest")
ASSERT(LOADADDR(.bss) + SIZEOF(.bss) <= 0x87d00000, "RV64 guest overlaps workspace")
