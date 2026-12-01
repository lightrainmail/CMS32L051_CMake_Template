ENTRY(Reset_Handler)

MEMORY
{
    FLASH (rx)  : ORIGIN = 0x00000000, LENGTH = 64K
    RAM   (rwx) : ORIGIN = 0x20000000, LENGTH = 8K
}

__ram_start = ORIGIN(RAM);
__stack_top = ORIGIN(RAM) + LENGTH(RAM);

SECTIONS
{
    .vectors ORIGIN(FLASH) : { KEEP(*(.vectors)) } > FLASH
    .options (ORIGIN(FLASH) + 0xC0) : { KEEP(*(.options)) } > FLASH

    .text :
    {
        *(EXCLUDE_FILE (*flash.c.obj *flash_user.c.obj) .text*)
        *(EXCLUDE_FILE (*flash.c.obj *flash_user.c.obj) .rodata*)
    } > FLASH

    .ARM.extab : { *(.ARM.extab*) } > FLASH
    .ARM.exidx : { *(.ARM.exidx*) } > FLASH

    .data : ALIGN(4)
    {
        __data_start = .;
        /* Run the Pack's Flash erase and write routines from SRAM. */
        *flash.c.obj(.text* .rodata*)
        *flash_user.c.obj(.text* .rodata*)
        *(.data*)
        . = ALIGN(4);
        __data_end = .;
    } > RAM AT > FLASH
    __data_load = LOADADDR(.data);

    .bss (NOLOAD) :
    {
        . = ALIGN(4);
        *(.bss*)
        *(COMMON)
        . = ALIGN(4);
        __bss_end = .;
        PROVIDE(end = .);
    } > RAM

    /* The startup supplies this board's option bytes. */
    /DISCARD/ : { *(.ARM.__AT_0x000000C0) }
}

ASSERT(SIZEOF(.vectors) == 0xC0, "Unexpected vector table size")
ASSERT(SIZEOF(.options) == 4, "Unexpected option byte count")
ASSERT(__bss_end <= __stack_top - 0x600, "Less than 1.5 KiB left for the stack")
