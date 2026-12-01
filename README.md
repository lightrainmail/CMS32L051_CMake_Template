# CMS32L051-EVB CMake 工程

工程使用 STM32CubeCLT 提供的通用 ARM GCC 和 Ninja，适用 CMS32L051 系列。官方驱动源码已随工程放在 `Drivers/`。外设驱动和器件文件来自中微半导 Pack 1.4.3，编译器的 CMSIS 头文件来自 Arm CMSIS 6.3.0。

## 构建

在 CLion 中打开工程根目录，使用 `debug` preset。使用手动 Debug 配置时，在 CMake options 中填写 `-DCMAKE_TOOLCHAIN_FILE=arm-gcc.cmake`，生成器选 Ninja，并确保 ARM GCC 在 PATH 中。也可以在工程目录运行：

```powershell
cmake --preset debug
cmake --build --preset debug
```

使用预设时，ELF、HEX、BIN 和 MAP 位于 `build/debug`。使用 CLion 的 Debug 配置时，查看对应的构建目录，通常是 `cmake-build-debug`。HEX 带烧录地址，BIN 的程序 Flash 起始地址为 0x00000000。

## 使用官方驱动

- `Core/Src/main.c` 是应用入口。它调用官方 `PORT_Init()`、`PORT_SetBit()`、`PORT_ClrBit()` 和 `PORT_ToggleBit()`，让 P71、P72 每 250 ms 交换电平。可用 `-DCMS32L051_EVB_LED=OFF` 关闭板载 LED 示例。
- 应用中先包含 `CMS32L051.h`。根据所用外设再包含 `adc.h`、`sci.h`、`spi.h` 或 `iica.h`。驱动源码目录为 `Drivers/Peripheral/src`。
- `Drivers/Device/Source/userdefine.h` 配置串行通道模式和外设引脚。默认采用 Pack 的 SCI 模式（UART）。独立 SPI 与 SCI 的 UART1 TX、SPI10、IIC10 共用 IRQ13。独立 SPI 需要在 CMake options 加上 `-DCMS32L051_IRQ13_HW_SPI=ON`，并避免同时启用 SCI 对 IRQ13 的使用。驱动的 `*_user.c` 包含中断服务和传输完成处理。
- Pack 通用目录内的 PGA 驱动依赖这版 CMS32L051 器件头文件未定义的 PGA 寄存器和引脚宏，未加入构建。
- Pack 的 `retarget.c` 使用 Keil 专用接口。本工程的 GCC 配置暂未把 `printf` 重定向到 UART。
- 工程自己的选项字节位于 0xC0–0xC3，值为 EE FF E8 FF。上电后由官方 `SystemInit()` 初始化器件，SysTick 每 1 ms 更新 `tick_ms`。FLASH 擦写代码由链接器放到 RAM 执行。

[中微半导 CMS32L051 资料](https://mcu.com.cn/products/32bit-mcus/main-stream-mcus/CMS32L051)
