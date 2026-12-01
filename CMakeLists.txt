cmake_minimum_required(VERSION 3.21)
project(CMS32L051_Starter LANGUAGES C ASM)

set(cpu_flags -mcpu=cortex-m0plus -mthumb)
set(linker_script "${CMAKE_CURRENT_SOURCE_DIR}/cms32l051.ld")

add_subdirectory(Drivers)
add_executable(cms32l051 startup.S Core/Src/main.c)
target_include_directories(cms32l051 PRIVATE "${CMAKE_CURRENT_SOURCE_DIR}/Core/Inc")
set_target_properties(cms32l051 PROPERTIES SUFFIX ".elf" C_STANDARD 11 C_STANDARD_REQUIRED YES)
set_property(TARGET cms32l051 APPEND PROPERTY LINK_DEPENDS "${linker_script}")

option(CMS32L051_EVB_LED "Blink the EVB LEDs on P71 and P72" ON)
if(CMS32L051_EVB_LED)
    target_compile_definitions(cms32l051 PRIVATE CMS32L051_EVB_LED=1)
endif()

target_compile_options(cms32l051 PRIVATE ${cpu_flags}
    -ffreestanding -ffunction-sections -fdata-sections -Wall -Wextra)
target_link_options(cms32l051 PRIVATE ${cpu_flags}
    -nostartfiles --specs=nano.specs --specs=nosys.specs
    "-T${linker_script}" -Wl,--gc-sections
    "-Wl,-Map,$<TARGET_FILE_DIR:cms32l051>/cms32l051.map" -Wl,--print-memory-usage)
target_link_libraries(cms32l051 PRIVATE cms32l051_drivers m)

add_custom_command(TARGET cms32l051 POST_BUILD
    COMMAND "${ARM_OBJCOPY}" -O ihex "$<TARGET_FILE:cms32l051>" "$<TARGET_FILE_DIR:cms32l051>/cms32l051.hex"
    COMMAND "${ARM_OBJCOPY}" -O binary "$<TARGET_FILE:cms32l051>" "$<TARGET_FILE_DIR:cms32l051>/cms32l051.bin"
    VERBATIM)
