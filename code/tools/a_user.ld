OUTPUT_ARCH(riscv)
ENTRY(_start)
SECTIONS {
    . = 0x800000;
    .text : { *(.text.entry) *(.text*) }
    .rodata : { *(.rodata*) }
    .data : { *(.data*) *(.sdata*) }
    .bss : { *(.bss*) *(.sbss*) }
    /DISCARD/ : { *(.eh_frame*) *(.comment*) }
}
