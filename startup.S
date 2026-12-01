.syntax unified
.cpu cortex-m0plus
.thumb

.section .vectors, "a", %progbits
.balign 4
.word __stack_top
.word Reset_Handler
.word NMI_Handler
.word Default_Handler             /* HardFault */
.word 0, 0, 0, 0, 0, 0, 0
.word Default_Handler             /* SVCall */
.word 0, 0
.word Default_Handler             /* PendSV */
.word SysTick_Handler
.irp n,00,01,02,03,04,05,06,07,08,09,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31
.word IRQ\n\()_Handler
.endr

.section .options, "a", %progbits
.byte 0xEE, 0xFF, 0xE8, 0xFF      /* WDT off, LVD off, 64 MHz, SWD enabled */

.section .text.Reset_Handler, "ax", %progbits
.global Reset_Handler
.type Reset_Handler, %function
.thumb_func
Reset_Handler:
    /* Write every RAM word before using the stack or reading RAM. */
    ldr r0, =__ram_start
    ldr r1, =__stack_top
    movs r2, #0
.Lclear_ram:
    str r2, [r0]
    adds r0, #4
    cmp r0, r1
    blo .Lclear_ram

    ldr r0, =__data_load
    ldr r1, =__data_start
    ldr r2, =__data_end
.Lcopy_data:
    cmp r1, r2
    bhs .Lenter_main
    ldr r3, [r0]
    str r3, [r1]
    adds r0, #4
    adds r1, #4
    b .Lcopy_data
.Lenter_main:
    bl SystemInit
    bl main
    b Default_Handler
    .ltorg
.size Reset_Handler, . - Reset_Handler

.section .text.Default_Handler, "ax", %progbits
.type Default_Handler, %function
.thumb_func
Default_Handler:
    b Default_Handler
.size Default_Handler, . - Default_Handler

.weak NMI_Handler
.thumb_set NMI_Handler, Default_Handler
.irp n,00,01,02,03,04,05,06,07,08,09,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31
.weak IRQ\n\()_Handler
.thumb_set IRQ\n\()_Handler, Default_Handler
.endr
