option(CMS32L051_IRQ13_HW_SPI "Assign IRQ13 to the dedicated SPI peripheral instead of SCI" OFF)

# Link the interrupt handlers directly so the startup weak aliases cannot hide them.
add_library(cms32l051_drivers OBJECT
    Device/Source/system_CMS32L051.c
    Peripheral/src/adc.c
    Peripheral/src/adc_user.c
    Peripheral/src/clk.c
    Peripheral/src/dma.c
    Peripheral/src/elc.c
    Peripheral/src/flash.c
    Peripheral/src/flash_user.c
    Peripheral/src/gpio.c
    Peripheral/src/iica.c
    Peripheral/src/iica_user.c
    Peripheral/src/intp.c
    Peripheral/src/intp_user.c
    Peripheral/src/key.c
    Peripheral/src/key_user.c
    Peripheral/src/pcbz.c
    Peripheral/src/rst.c
    Peripheral/src/rtc.c
    Peripheral/src/rtc_user.c
    Peripheral/src/sci.c
    Peripheral/src/sci_user.c
    Peripheral/src/spi.c
    Peripheral/src/spi_user.c
    Peripheral/src/tim4.c
    Peripheral/src/tim4_user.c
    Peripheral/src/wdt.c
    Peripheral/src/wdt_user.c
)

if(CMS32L051_IRQ13_HW_SPI)
    set_source_files_properties(Peripheral/src/sci_user.c PROPERTIES
        COMPILE_DEFINITIONS "IRQ13_Handler=CMS32L051_SCI_IRQ13_Handler")
else()
    set_source_files_properties(Peripheral/src/spi_user.c PROPERTIES
        COMPILE_DEFINITIONS "IRQ13_Handler=CMS32L051_SPI_IRQ13_Handler")
endif()

target_include_directories(cms32l051_drivers PUBLIC
    "${CMAKE_CURRENT_SOURCE_DIR}/Device/Include"
    "${CMAKE_CURRENT_SOURCE_DIR}/Device/Source"
    "${CMAKE_CURRENT_SOURCE_DIR}/CMSIS/DeviceCore"
    "${CMAKE_CURRENT_SOURCE_DIR}/CMSIS/Include"
    "${CMAKE_CURRENT_SOURCE_DIR}/Peripheral/inc")
target_compile_features(cms32l051_drivers PUBLIC c_std_11)
target_compile_options(cms32l051_drivers PRIVATE ${cpu_flags}
    -ffreestanding -ffunction-sections -fdata-sections)
